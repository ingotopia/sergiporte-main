import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/gamification/achievement_criterion.dart';
import '../../domain/gamification/reward_engine.dart';
import '../models/user_models.dart';
import '../services/device_services.dart';
import 'catalogue_repository.dart';

/// The food diary. Saving, editing and deleting an experience, and the
/// rewards a save implies, happen in one transaction (business rule BR-15).
///
/// Earned stamps, medals and XP are kept when the experience that earned
/// them is deleted: a stamp is a memory, and revoking it would invite
/// delete-and-re-add loops (docs/gamification.md, open question 2). The
/// unique keys of the ledger make re-adding a record grant nothing new.
class ExperienceRepository {
  ExperienceRepository(this._db, this._photos, this._changes);

  final Database _db;
  final PhotoStorageService _photos;
  final UserDataChanges _changes;

  static const String _select = 'SELECT e.*, d.name AS dish_name, m.name AS municipality_name '
      'FROM experience e LEFT JOIN dish d ON d.id = e.dish_id '
      'LEFT JOIN municipality m ON m.ibge_code = e.municipality_code';

  /// Experiences, newest first, optionally in one municipality.
  Future<List<Experience>> list({int? municipalityCode, String? dishId}) async {
    final List<String> where = <String>[];
    final List<Object?> args = <Object?>[];
    if (municipalityCode != null) {
      where.add('e.municipality_code = ?');
      args.add(municipalityCode);
    }
    if (dishId != null) {
      where.add('e.dish_id = ?');
      args.add(dishId);
    }
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '$_select ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
      'ORDER BY e.occurred_at DESC, e.id DESC',
      args,
    );
    return rows.map(Experience.fromMap).toList();
  }

  Future<Experience?> find(int id) async {
    final List<Map<String, Object?>> rows =
        await _db.rawQuery('$_select WHERE e.id = ?', <Object?>[id]);
    return rows.isEmpty ? null : Experience.fromMap(rows.first);
  }

  /// Saves [draft] and grants the rewards it implies. Throws an
  /// [ArgumentError] with the problems in Portuguese when the draft is
  /// invalid.
  Future<SaveResult> save(ExperienceDraft draft) async {
    final List<String> problems = draft.problems;
    if (problems.isNotEmpty) {
      throw ArgumentError(problems.join(' '));
    }
    String? replacedPhoto;
    final SaveResult result = await _db.transaction((Transaction txn) async {
      final String now = DateTime.now().toIso8601String();
      final Map<String, Object?> values = <String, Object?>{
        'dish_id': draft.dishId,
        'municipality_code': draft.municipalityCode,
        'occurred_at': draft.occurredAt.toIso8601String(),
        'photo_path': draft.photoPath,
        'rating': draft.rating,
        'note': _blankToNull(draft.note),
        'kind': 'free',
        'updated_at': now,
      };
      int id;
      final int? existing = draft.id;
      if (existing == null) {
        id = await txn.insert('experience', <String, Object?>{...values, 'created_at': now});
      } else {
        final List<Map<String, Object?>> old = await txn.query(
          'experience',
          columns: <String>['photo_path'],
          where: 'id = ?',
          whereArgs: <Object?>[existing],
        );
        if (old.isEmpty) {
          throw ArgumentError('Esta experiência não existe mais.');
        }
        final String? oldPhoto = old.first['photo_path'] as String?;
        if (oldPhoto != null && oldPhoto != draft.photoPath) {
          replacedPhoto = oldPhoto;
        }
        await txn.update('experience', values, where: 'id = ?', whereArgs: <Object?>[existing]);
        id = existing;
      }
      return _grantRewards(txn, id, draft, now);
    });
    final String? photo = replacedPhoto;
    if (photo != null) {
      await _deletePhotoIfUnused(photo);
    }
    _changes.markChanged();
    return result;
  }

  /// Deletes an experience and its photo when no other record uses it
  /// (business rule BR-16). Rewards stay.
  Future<void> delete(int id) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'experience',
      columns: <String>['photo_path'],
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    if (rows.isEmpty) {
      return;
    }
    final String? photo = rows.first['photo_path'] as String?;
    await _db.transaction((Transaction txn) async {
      await txn.delete('experience', where: 'id = ?', whereArgs: <Object?>[id]);
    });
    if (photo != null) {
      await _deletePhotoIfUnused(photo);
    }
    _changes.markChanged();
  }

  Future<void> _deletePhotoIfUnused(String photo) async {
    final int users = Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COUNT(*) FROM experience WHERE photo_path = ?',
          <Object?>[photo],
        )) ??
        0;
    if (users == 0) {
      await _photos.delete(photo);
    }
  }

  /// Evaluates the rewards for experience [id] against every other record,
  /// then stores the new ones. Runs inside the save transaction.
  static Future<SaveResult> _grantRewards(
    Transaction txn,
    int id,
    ExperienceDraft draft,
    String now,
  ) async {
    final CatalogueFacts facts = await CatalogueRepository.loadFacts(txn);
    final RewardEngine engine = RewardEngine(facts);
    final ProgressState before = await loadProgress(txn, excludingExperience: id);
    final Set<String> granted = (await txn.query('reward_event', columns: <String>['rule', 'subject_key']))
        .map((Map<String, Object?> r) => RewardEvent.grantKey(r['rule']! as String, r['subject_key']! as String))
        .toSet();
    final Set<String> stamps = (await txn.query('unlocked_stamp', columns: <String>['stamp_id']))
        .map((Map<String, Object?> r) => r['stamp_id']! as String)
        .toSet();
    final Set<String> medals = (await txn.query('unlocked_achievement', columns: <String>['achievement_id']))
        .map((Map<String, Object?> r) => r['achievement_id']! as String)
        .toSet();
    final List<Map<String, Object?>> achievementRows = await txn.query('achievement', orderBy: 'sort_order');
    final List<AchievementRule> rules = achievementRows
        .map((Map<String, Object?> r) => AchievementRule(
              id: r['id']! as String,
              criterion: AchievementCriterion.fromJson(
                jsonDecode(r['criterion']! as String) as Map<String, dynamic>,
              ),
            ))
        .toList();

    final RewardOutcome outcome = engine.evaluate(
      before: before,
      change: ExperienceChange(
        dishId: draft.dishId,
        municipalityCode: draft.municipalityCode,
        hasPhoto: draft.photoPath != null,
      ),
      grantedKeys: granted,
      unlockedStamps: stamps,
      unlockedAchievements: medals,
      achievements: rules,
    );

    for (final RewardEvent event in outcome.events) {
      await txn.insert(
        'reward_event',
        <String, Object?>{
          'rule': event.rule,
          'subject_key': event.subjectKey,
          'xp': event.xp,
          'experience_id': id,
          'created_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    final List<UnlockedReward> rewards = <UnlockedReward>[];
    for (final String stamp in outcome.stampIds) {
      final List<Map<String, Object?>> stampRows =
          await txn.query('stamp', where: 'id = ?', whereArgs: <Object?>[stamp]);
      if (stampRows.isEmpty) {
        continue;
      }
      await txn.insert(
        'unlocked_stamp',
        <String, Object?>{'stamp_id': stamp, 'unlocked_at': now, 'experience_id': id},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      rewards.add(UnlockedReward(
        kind: stampRows.first['kind'] == 'dish' ? 'dish_stamp' : 'municipality_stamp',
        title: stampRows.first['title']! as String,
      ));
    }
    for (final String medal in outcome.achievementIds) {
      await txn.insert(
        'unlocked_achievement',
        <String, Object?>{'achievement_id': medal, 'unlocked_at': now},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      final Map<String, Object?> row =
          achievementRows.firstWhere((Map<String, Object?> r) => r['id'] == medal);
      rewards.add(UnlockedReward(kind: 'achievement', title: row['name']! as String));
    }
    return SaveResult(experienceId: id, rewards: rewards, xp: outcome.xp);
  }

  /// The explorer's discoveries from the stored experiences.
  static Future<ProgressState> loadProgress(DatabaseExecutor db, {int? excludingExperience}) async {
    final List<Map<String, Object?>> rows = await db.query(
      'experience',
      columns: <String>['dish_id', 'municipality_code', 'photo_path'],
      where: excludingExperience == null ? null : 'id != ?',
      whereArgs: excludingExperience == null ? null : <Object?>[excludingExperience],
    );
    final Set<String> dishes = <String>{};
    final Set<int> municipalities = <int>{};
    final Set<String> withPhoto = <String>{};
    for (final Map<String, Object?> row in rows) {
      final String? dish = row['dish_id'] as String?;
      final int? municipality = row['municipality_code'] as int?;
      if (dish != null) {
        dishes.add(dish);
        if (row['photo_path'] != null) {
          withPhoto.add(dish);
        }
      }
      if (municipality != null) {
        municipalities.add(municipality);
      }
    }
    return ProgressState(dishes: dishes, municipalities: municipalities, dishesWithPhoto: withPhoto);
  }

  static String? _blankToNull(String? text) {
    if (text == null) {
      return null;
    }
    final String trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
