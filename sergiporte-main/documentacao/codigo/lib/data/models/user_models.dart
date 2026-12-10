/// User data: the diary, the profile and the passport. Stored only on the
/// device (business rule BR-14).
library;

import '../../domain/gamification/achievement_criterion.dart';
import '../../domain/gamification/level_table.dart';
import '../../domain/gamification/reward_engine.dart';

/// A recorded experience (master brief, section 6.9).
class Experience {
  const Experience({
    required this.id,
    required this.occurredAt,
    required this.createdAt,
    this.dishId,
    this.dishName,
    this.municipalityCode,
    this.municipalityName,
    this.photoPath,
    this.rating,
    this.note,
  });

  factory Experience.fromMap(Map<String, Object?> map) {
    return Experience(
      id: map['id']! as int,
      occurredAt: DateTime.parse(map['occurred_at']! as String),
      createdAt: DateTime.parse(map['created_at']! as String),
      dishId: map['dish_id'] as String?,
      dishName: map['dish_name'] as String?,
      municipalityCode: map['municipality_code'] as int?,
      municipalityName: map['municipality_name'] as String?,
      photoPath: map['photo_path'] as String?,
      rating: map['rating'] as int?,
      note: map['note'] as String?,
    );
  }

  final int id;
  final DateTime occurredAt;
  final DateTime createdAt;
  final String? dishId;
  final String? dishName;
  final int? municipalityCode;
  final String? municipalityName;

  /// Path relative to the app's documents folder (business rule BR-13).
  final String? photoPath;
  final int? rating;
  final String? note;

  /// "Queijada em São Cristóvão", "Queijada" or "São Cristóvão".
  String get title {
    final String? dish = dishName;
    final String? place = municipalityName;
    if (dish != null && place != null) {
      return '$dish em $place';
    }
    return dish ?? place ?? 'Experiência';
  }
}

/// What the experience form edits. [id] is null for a new experience.
class ExperienceDraft {
  const ExperienceDraft({
    required this.occurredAt,
    this.id,
    this.dishId,
    this.municipalityCode,
    this.photoPath,
    this.rating,
    this.note,
  });

  final int? id;
  final DateTime occurredAt;
  final String? dishId;
  final int? municipalityCode;
  final String? photoPath;
  final int? rating;
  final String? note;

  /// Problems that prevent saving (business rules BR-11 and BR-12), in
  /// Portuguese; empty when the draft is valid.
  List<String> get problems {
    return <String>[
      if (dishId == null && municipalityCode == null)
        'Escolha um prato, um município ou os dois.',
      if (rating != null && (rating! < 1 || rating! > 5))
        'A avaliação vai de 1 a 5 estrelas.',
    ];
  }
}

/// The local profile (business rule BR-28).
class Profile {
  const Profile({required this.nickname, this.photoPath});

  final String nickname;
  final String? photoPath;
}

/// A stamp in the passport.
class StampView {
  const StampView({
    required this.id,
    required this.kind,
    required this.title,
    required this.unlocked,
    this.subjectId,
  });

  final String id;

  /// `dish`, `municipality` or `geo`.
  final String kind;
  final String title;
  final bool unlocked;
  final String? subjectId;
}

/// A medal in the passport.
class AchievementView {
  const AchievementView({
    required this.id,
    required this.name,
    required this.description,
    required this.criterion,
    required this.progress,
    required this.unlocked,
  });

  final String id;
  final String name;
  final String description;
  final AchievementCriterion criterion;
  final CriterionProgress progress;
  final bool unlocked;
}

/// Everything the passport and the home screen show.
class PassportView {
  const PassportView({
    required this.nickname,
    required this.xp,
    required this.level,
    required this.dishesTried,
    required this.publishedDishes,
    required this.municipalitiesVisited,
    required this.dishStamps,
    required this.municipalityStamps,
    required this.achievements,
    required this.experienceCount,
  });

  final String nickname;
  final int xp;
  final Level level;
  final int dishesTried;
  final int publishedDishes;
  final int municipalitiesVisited;
  final List<StampView> dishStamps;
  final List<StampView> municipalityStamps;
  final List<AchievementView> achievements;
  final int experienceCount;

  int get stampsUnlocked =>
      dishStamps.where((StampView s) => s.unlocked).length +
      municipalityStamps.where((StampView s) => s.unlocked).length;

  int get achievementsUnlocked =>
      achievements.where((AchievementView a) => a.unlocked).length;
}

/// A reward unlocked by saving an experience, ready to be shown.
class UnlockedReward {
  const UnlockedReward({required this.kind, required this.title});

  /// `dish_stamp`, `municipality_stamp` or `achievement`.
  final String kind;
  final String title;
}

/// The result of saving an experience.
class SaveResult {
  const SaveResult({required this.experienceId, required this.rewards, required this.xp});

  final int experienceId;
  final List<UnlockedReward> rewards;
  final int xp;

  bool get hasRewards => rewards.isNotEmpty || xp > 0;
}

/// A favourite dish or municipality.
class FavouriteItem {
  const FavouriteItem({required this.type, required this.id, required this.name});

  /// `dish` or `municipality`.
  final String type;
  final String id;
  final String name;
}
