import '../search/normalise.dart';
import 'achievement_criterion.dart';

/// What the published catalogue says, as far as rewards are concerned.
class CatalogueFacts {
  const CatalogueFacts({
    required this.publishedDishes,
    required this.dishesByCategory,
    required this.dishesByIngredient,
    required this.collections,
    required this.municipalityCount,
  });

  static const CatalogueFacts empty = CatalogueFacts(
    publishedDishes: <String>{},
    dishesByCategory: <String, Set<String>>{},
    dishesByIngredient: <String, Set<String>>{},
    collections: <String, Set<String>>{},
    municipalityCount: 0,
  );

  /// Identifiers of the published dishes.
  final Set<String> publishedDishes;

  /// Category identifier → published dishes of that category.
  final Map<String, Set<String>> dishesByCategory;

  /// Normalised ingredient name → published dishes made with it.
  final Map<String, Set<String>> dishesByIngredient;

  /// Frozen lists of dishes (for example, the initial collection).
  final Map<String, Set<String>> collections;

  /// Number of municipalities in the catalogue (the largest cities of
  /// Sergipe, not all 75).
  final int municipalityCount;

  /// Categories of [dishId].
  Iterable<String> categoriesOf(String dishId) sync* {
    for (final MapEntry<String, Set<String>> entry in dishesByCategory.entries) {
      if (entry.value.contains(dishId)) {
        yield entry.key;
      }
    }
  }
}

/// The explorer's discoveries: dishes and municipalities with at least one
/// experience, and dishes with at least one photographed experience.
class ProgressState {
  const ProgressState({
    this.dishes = const <String>{},
    this.municipalities = const <int>{},
    this.dishesWithPhoto = const <String>{},
  });

  final Set<String> dishes;
  final Set<int> municipalities;
  final Set<String> dishesWithPhoto;

  /// This state with [change] added.
  ProgressState including(ExperienceChange change) {
    final String? dish = change.dishId;
    final int? municipality = change.municipalityCode;
    return ProgressState(
      dishes: <String>{...dishes, if (dish != null) dish},
      municipalities: <int>{...municipalities, if (municipality != null) municipality},
      dishesWithPhoto: <String>{
        ...dishesWithPhoto,
        if (dish != null && change.hasPhoto) dish,
      },
    );
  }
}

/// The part of an experience that matters for rewards.
class ExperienceChange {
  const ExperienceChange({this.dishId, this.municipalityCode, this.hasPhoto = false});

  final String? dishId;
  final int? municipalityCode;
  final bool hasPhoto;
}

/// One XP grant. The pair ([rule], [subjectKey]) is unique in the ledger, so
/// the same reward can never be granted twice (business rule BR-23).
class RewardEvent {
  const RewardEvent({required this.rule, required this.subjectKey, required this.xp});

  final String rule;
  final String subjectKey;
  final int xp;

  String get key => grantKey(rule, subjectKey);

  static String grantKey(String rule, String subjectKey) => '$rule|$subjectKey';
}

/// A medal and its criterion.
class AchievementRule {
  const AchievementRule({required this.id, required this.criterion});

  final String id;
  final AchievementCriterion criterion;
}

/// Progress towards a criterion.
class CriterionProgress {
  const CriterionProgress(this.current, this.target);

  final int current;
  final int target;

  bool get done => target > 0 && current >= target;

  double get fraction {
    if (target <= 0) {
      return 0.0;
    }
    final double value = current / target;
    return value > 1.0 ? 1.0 : value;
  }
}

/// New rewards implied by an experience.
class RewardOutcome {
  const RewardOutcome({
    this.events = const <RewardEvent>[],
    this.stampIds = const <String>[],
    this.achievementIds = const <String>[],
  });

  final List<RewardEvent> events;
  final List<String> stampIds;
  final List<String> achievementIds;

  bool get isEmpty => events.isEmpty && stampIds.isEmpty && achievementIds.isEmpty;

  int get xp => events.fold<int>(0, (int sum, RewardEvent e) => sum + e.xp);
}

/// XP table of docs/gamification.md (master brief, section 7.3).
abstract final class RewardRules {
  static const String firstTaste = 'first_taste';
  static const String firstPhoto = 'first_photo';
  static const String firstInMunicipality = 'first_in_municipality';
  static const String categoryComplete = 'category_complete';

  static const int firstTasteXp = 10;
  static const int firstPhotoXp = 5;
  static const int firstInMunicipalityXp = 25;
  static const int categoryCompleteXp = 50;
}

/// The rewards engine: pure Dart, no Flutter and no I/O, so every rule is
/// tested with plain unit tests (docs/gamification.md, "Evaluation").
///
/// It only proposes rewards that are not granted yet; the database's unique
/// keys are the second safeguard.
class RewardEngine {
  const RewardEngine(this.facts);

  final CatalogueFacts facts;

  static String dishStampId(String dishId) => 'dish:$dishId';

  static String municipalityStampId(int ibgeCode) => 'municipality:$ibgeCode';

  /// Whether the catalogue allows [criterion] to be met at all. Medals that
  /// depend on missing data (a category without enough sourced dishes, more
  /// municipalities than the catalogue holds) are neither shown nor granted.
  bool isAvailable(AchievementCriterion criterion) {
    switch (criterion.type) {
      case AchievementCriterion.distinctDishes:
        return criterion.count > 0 && facts.publishedDishes.length >= criterion.count;
      case AchievementCriterion.distinctDishesInCategory:
        final Set<String> dishes = facts.dishesByCategory[criterion.category] ?? const <String>{};
        return criterion.count > 0 && dishes.length >= criterion.count;
      case AchievementCriterion.distinctMunicipalities:
        return criterion.count > 0 && criterion.count <= facts.municipalityCount;
      case AchievementCriterion.anyCategoryComplete:
        return facts.dishesByCategory.values.any((Set<String> d) => d.isNotEmpty);
      case AchievementCriterion.dishWithIngredient:
        return criterion.count > 0 && _ingredientDishes(criterion).length >= criterion.count;
      case AchievementCriterion.collectionComplete:
        final Set<String> collection = facts.collections[criterion.collection] ?? const <String>{};
        return collection.isNotEmpty && facts.publishedDishes.containsAll(collection);
      default:
        // Unknown types.
        return false;
    }
  }

  /// How far [state] is from meeting [criterion].
  CriterionProgress progress(AchievementCriterion criterion, ProgressState state) {
    switch (criterion.type) {
      case AchievementCriterion.distinctDishes:
        return CriterionProgress(
          state.dishes.intersection(facts.publishedDishes).length,
          criterion.count,
        );
      case AchievementCriterion.distinctDishesInCategory:
        final Set<String> dishes = facts.dishesByCategory[criterion.category] ?? const <String>{};
        return CriterionProgress(state.dishes.intersection(dishes).length, criterion.count);
      case AchievementCriterion.distinctMunicipalities:
        return CriterionProgress(state.municipalities.length, criterion.count);
      case AchievementCriterion.anyCategoryComplete:
        return CriterionProgress(_hasCompleteCategory(state) ? 1 : 0, 1);
      case AchievementCriterion.dishWithIngredient:
        return CriterionProgress(
          state.dishes.intersection(_ingredientDishes(criterion)).length,
          criterion.count,
        );
      case AchievementCriterion.collectionComplete:
        final Set<String> collection = facts.collections[criterion.collection] ?? const <String>{};
        return CriterionProgress(state.dishes.intersection(collection).length, collection.length);
      default:
        return const CriterionProgress(0, 0);
    }
  }

  /// Rewards earned by adding [change] to [before], leaving out everything
  /// already granted.
  RewardOutcome evaluate({
    required ProgressState before,
    required ExperienceChange change,
    required Set<String> grantedKeys,
    required Set<String> unlockedStamps,
    required Set<String> unlockedAchievements,
    required List<AchievementRule> achievements,
  }) {
    final ProgressState after = before.including(change);
    final List<RewardEvent> events = <RewardEvent>[];
    final List<String> stamps = <String>[];

    void grant(String rule, String subject, int xp) {
      if (!grantedKeys.contains(RewardEvent.grantKey(rule, subject))) {
        events.add(RewardEvent(rule: rule, subjectKey: subject, xp: xp));
      }
    }

    final String? dish = change.dishId;
    if (dish != null && facts.publishedDishes.contains(dish)) {
      grant(RewardRules.firstTaste, 'dish:$dish', RewardRules.firstTasteXp);
      if (change.hasPhoto) {
        grant(RewardRules.firstPhoto, 'dish:$dish', RewardRules.firstPhotoXp);
      }
      final String stamp = dishStampId(dish);
      if (!unlockedStamps.contains(stamp)) {
        stamps.add(stamp);
      }
      for (final String category in facts.categoriesOf(dish)) {
        final Set<String> members = facts.dishesByCategory[category] ?? const <String>{};
        if (members.isNotEmpty && after.dishes.containsAll(members)) {
          grant(RewardRules.categoryComplete, 'category:$category', RewardRules.categoryCompleteXp);
        }
      }
    }

    final int? municipality = change.municipalityCode;
    if (municipality != null) {
      grant(
        RewardRules.firstInMunicipality,
        'municipality:$municipality',
        RewardRules.firstInMunicipalityXp,
      );
      final String stamp = municipalityStampId(municipality);
      if (!unlockedStamps.contains(stamp)) {
        stamps.add(stamp);
      }
    }

    final List<String> medals = <String>[];
    for (final AchievementRule rule in achievements) {
      if (unlockedAchievements.contains(rule.id) || !isAvailable(rule.criterion)) {
        continue;
      }
      if (progress(rule.criterion, after).done) {
        medals.add(rule.id);
      }
    }

    return RewardOutcome(events: events, stampIds: stamps, achievementIds: medals);
  }

  bool _hasCompleteCategory(ProgressState state) {
    for (final Set<String> members in facts.dishesByCategory.values) {
      if (members.isNotEmpty && state.dishes.containsAll(members)) {
        return true;
      }
    }
    return false;
  }

  Set<String> _ingredientDishes(AchievementCriterion criterion) {
    final String? ingredient = criterion.ingredient;
    if (ingredient == null) {
      return const <String>{};
    }
    return facts.dishesByIngredient[normaliseForSearch(ingredient)] ?? const <String>{};
  }
}
