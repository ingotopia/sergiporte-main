import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/gamification/achievement_criterion.dart';
import '../../domain/gamification/level_table.dart';
import '../../domain/gamification/reward_engine.dart';
import '../models/user_models.dart';
import '../services/database_schema.dart';
import '../services/device_services.dart';
import 'catalogue_repository.dart';
import 'experience_repository.dart';

/// The passport: XP from the ledger, level, stamps and medals.
class PassportRepository {
  PassportRepository(this._db);

  final Database _db;

  Future<PassportView> load() async {
    final CatalogueFacts facts = await CatalogueRepository.loadFacts(_db);
    final RewardEngine engine = RewardEngine(facts);
    final ProgressState progress = await ExperienceRepository.loadProgress(_db);

    // Total XP is the sum of the ledger, never a stored counter.
    final int xp = Sqflite.firstIntValue(
          await _db.rawQuery('SELECT COALESCE(SUM(xp), 0) FROM reward_event'),
        ) ??
        0;
    final int experiences =
        Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM experience')) ?? 0;

    final List<Map<String, Object?>> dishStamps = await _db.rawQuery(
      'SELECT s.id, s.kind, s.subject_id, s.title, u.stamp_id IS NOT NULL AS unlocked '
      'FROM stamp s JOIN dish d ON d.id = s.subject_id '
      'LEFT JOIN unlocked_stamp u ON u.stamp_id = s.id '
      "WHERE s.kind = 'dish' AND (d.content_status = 'published' OR u.stamp_id IS NOT NULL) "
      'ORDER BY d.name_search',
    );
    final List<Map<String, Object?>> municipalityStamps = await _db.rawQuery(
      'SELECT s.id, s.kind, s.subject_id, s.title, u.stamp_id IS NOT NULL AS unlocked '
      'FROM stamp s JOIN municipality m ON m.ibge_code = CAST(s.subject_id AS INTEGER) '
      'LEFT JOIN unlocked_stamp u ON u.stamp_id = s.id '
      "WHERE s.kind = 'municipality' ORDER BY m.name_search",
    );

    final Set<String> unlockedMedals = (await _db.query('unlocked_achievement'))
        .map((Map<String, Object?> r) => r['achievement_id']! as String)
        .toSet();
    final List<AchievementView> achievements = <AchievementView>[];
    for (final Map<String, Object?> row in await _db.query('achievement', orderBy: 'sort_order')) {
      final String id = row['id']! as String;
      final AchievementCriterion criterion = AchievementCriterion.fromJson(
        jsonDecode(row['criterion']! as String) as Map<String, dynamic>,
      );
      final bool unlocked = unlockedMedals.contains(id);
      // A medal already earned stays visible even if the catalogue changed.
      if (!unlocked && !engine.isAvailable(criterion)) {
        continue;
      }
      achievements.add(AchievementView(
        id: id,
        name: row['name']! as String,
        description: row['description']! as String,
        criterion: criterion,
        progress: engine.progress(criterion, progress),
        unlocked: unlocked,
      ));
    }

    final List<Map<String, Object?>> profile = await _db.query('user_profile', where: 'id = 1');
    return PassportView(
      nickname: profile.isEmpty ? ProfileRepository.defaultNickname : profile.first['nickname']! as String,
      xp: xp,
      level: LevelTable.forXp(xp),
      dishesTried: progress.dishes.intersection(facts.publishedDishes).length,
      publishedDishes: facts.publishedDishes.length,
      municipalitiesVisited: progress.municipalities.length,
      dishStamps: dishStamps.map(_stamp).toList(),
      municipalityStamps: municipalityStamps.map(_stamp).toList(),
      achievements: achievements,
      experienceCount: experiences,
    );
  }

  static StampView _stamp(Map<String, Object?> row) {
    return StampView(
      id: row['id']! as String,
      kind: row['kind']! as String,
      title: row['title']! as String,
      subjectId: row['subject_id'] as String?,
      unlocked: (row['unlocked'] as int? ?? 0) == 1,
    );
  }
}

/// Favourite dishes and municipalities (master brief, section 6.7).
class FavouritesRepository {
  FavouritesRepository(this._db, this._changes);

  final Database _db;
  final UserDataChanges _changes;

  /// Adds or removes a favourite; returns whether it is now a favourite.
  Future<bool> toggle(String type, String id) async {
    final int removed = await _db.delete(
      'favourite',
      where: 'entity_type = ? AND entity_id = ?',
      whereArgs: <Object?>[type, id],
    );
    if (removed == 0) {
      await _db.insert('favourite', <String, Object?>{
        'entity_type': type,
        'entity_id': id,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    _changes.markChanged();
    return removed == 0;
  }

  Future<List<FavouriteItem>> list() async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      "SELECT f.entity_type, f.entity_id, COALESCE(d.name, m.name) AS name FROM favourite f "
      "LEFT JOIN dish d ON f.entity_type = 'dish' AND d.id = f.entity_id "
      "LEFT JOIN municipality m ON f.entity_type = 'municipality' "
      'AND m.ibge_code = CAST(f.entity_id AS INTEGER) '
      'ORDER BY f.entity_type, name',
    );
    return rows
        .where((Map<String, Object?> r) => r['name'] != null)
        .map((Map<String, Object?> r) => FavouriteItem(
              type: r['entity_type']! as String,
              id: r['entity_id']! as String,
              name: r['name']! as String,
            ))
        .toList();
  }
}

/// The local profile and small settings kept in `app_meta`.
class ProfileRepository {
  ProfileRepository(this._db, this._changes);

  static const String defaultNickname = 'Viajante';
  static const int maxNicknameLength = 30;

  final Database _db;
  final UserDataChanges _changes;

  Future<Profile> load() async {
    final List<Map<String, Object?>> rows = await _db.query('user_profile', where: 'id = 1');
    if (rows.isEmpty) {
      return const Profile(nickname: defaultNickname);
    }
    return Profile(
      nickname: rows.first['nickname']! as String,
      photoPath: rows.first['photo_path'] as String?,
    );
  }

  Future<void> saveNickname(String nickname) async {
    String value = nickname.trim();
    if (value.isEmpty) {
      value = defaultNickname;
    }
    if (value.length > maxNicknameLength) {
      value = value.substring(0, maxNicknameLength);
    }
    final String now = DateTime.now().toIso8601String();
    final int updated = await _db.update(
      'user_profile',
      <String, Object?>{'nickname': value, 'updated_at': now},
      where: 'id = 1',
    );
    if (updated == 0) {
      await _db.insert('user_profile', <String, Object?>{
        'id': 1,
        'nickname': value,
        'created_at': now,
        'updated_at': now,
      });
    }
    _changes.markChanged();
  }

  Future<bool> onboardingDone() async {
    final List<Map<String, Object?>> rows =
        await _db.query('app_meta', where: 'key = ?', whereArgs: <Object?>['onboarding_done']);
    return rows.isNotEmpty && rows.first['value'] == '1';
  }

  Future<void> setOnboardingDone() async {
    final int updated = await _db.update(
      'app_meta',
      <String, Object?>{'value': '1'},
      where: 'key = ?',
      whereArgs: <Object?>['onboarding_done'],
    );
    if (updated == 0) {
      await _db.insert('app_meta', <String, Object?>{'key': 'onboarding_done', 'value': '1'});
    }
  }
}

/// "Apagar meus dados" (business rule BR-30): the profile, the diary, the
/// photos, the favourites and the passport are deleted; the catalogue stays.
class UserDataRepository {
  UserDataRepository(this._db, this._photos, this._changes);

  final Database _db;
  final PhotoStorageService _photos;
  final UserDataChanges _changes;

  Future<void> deleteAll() async {
    await _db.transaction((Transaction txn) async {
      for (final String table in DatabaseSchema.userTables) {
        await txn.delete(table);
      }
    });
    await _photos.deleteAll();
    _changes.markChanged();
  }
}
