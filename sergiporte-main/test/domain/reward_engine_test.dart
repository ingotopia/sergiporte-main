import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/domain/gamification/achievement_criterion.dart';
import 'package:sergiporte/domain/gamification/level_table.dart';
import 'package:sergiporte/domain/gamification/reward_engine.dart';

const CatalogueFacts _facts = CatalogueFacts(
  publishedDishes: <String>{'queijada', 'bolo-de-macaxeira', 'caranguejo', 'cuscuz'},
  dishesByCategory: <String, Set<String>>{
    'doces': <String>{'queijada', 'bolo-de-macaxeira'},
    'mangue': <String>{'caranguejo'},
  },
  dishesByIngredient: <String, Set<String>>{
    'coco': <String>{'queijada'},
    'mandioca': <String>{'bolo-de-macaxeira', 'cuscuz'},
  },
  collections: <String, Set<String>>{
    'colecao-inicial': <String>{'queijada', 'bolo-de-macaxeira', 'caranguejo', 'cuscuz'},
  },
  municipalityCount: 11,
);

const List<AchievementRule> _medals = <AchievementRule>[
  AchievementRule(
    id: 'primeira-garfada',
    criterion: AchievementCriterion(type: AchievementCriterion.distinctDishes, count: 1),
  ),
  AchievementRule(
    id: 'doce-sergipe',
    criterion: AchievementCriterion(type: AchievementCriterion.distinctDishesInCategory, category: 'doces', count: 2),
  ),
  AchievementRule(
    id: 'sabores-do-mangue',
    criterion: AchievementCriterion(type: AchievementCriterion.distinctDishesInCategory, category: 'mangue', count: 3),
  ),
  AchievementRule(
    id: 'pe-na-estrada',
    criterion: AchievementCriterion(type: AchievementCriterion.distinctMunicipalities, count: 2),
  ),
  AchievementRule(
    id: 'guardiao',
    criterion: AchievementCriterion(type: AchievementCriterion.anyCategoryComplete),
  ),
  AchievementRule(
    id: 'mandioca',
    criterion: AchievementCriterion(type: AchievementCriterion.dishWithIngredient, ingredient: 'Mandioca', count: 2),
  ),
  AchievementRule(
    id: 'carteirinha',
    criterion: AchievementCriterion(type: AchievementCriterion.collectionComplete, collection: 'colecao-inicial'),
  ),
  AchievementRule(
    id: 'vinte-municipios',
    criterion: AchievementCriterion(type: AchievementCriterion.distinctMunicipalities, count: 20),
  ),
];

RewardOutcome _evaluate(
  ProgressState before,
  ExperienceChange change, {
  Set<String> granted = const <String>{},
  Set<String> stamps = const <String>{},
  Set<String> medals = const <String>{},
}) {
  return const RewardEngine(_facts).evaluate(
    before: before,
    change: change,
    grantedKeys: granted,
    unlockedStamps: stamps,
    unlockedAchievements: medals,
    achievements: _medals,
  );
}

void main() {
  group('first experience', () {
    final RewardOutcome outcome = _evaluate(
      const ProgressState(),
      const ExperienceChange(dishId: 'queijada', municipalityCode: 2806701, hasPhoto: true),
    );

    test('grants first taste, first photo and first municipality XP', () {
      expect(
        outcome.events.map((RewardEvent e) => e.key),
        unorderedEquals(<String>[
          'first_taste|dish:queijada',
          'first_photo|dish:queijada',
          'first_in_municipality|municipality:2806701',
        ]),
      );
      expect(outcome.xp, 10 + 5 + 25);
    });

    test('unlocks the dish stamp and the municipality stamp', () {
      expect(outcome.stampIds, unorderedEquals(<String>['dish:queijada', 'municipality:2806701']));
    });

    test('unlocks the first-dish medal only', () {
      expect(outcome.achievementIds, <String>['primeira-garfada']);
    });
  });

  test('repeating an experience grants nothing (BR-22, BR-23)', () {
    final RewardOutcome first = _evaluate(
      const ProgressState(),
      const ExperienceChange(dishId: 'queijada', municipalityCode: 2806701),
    );
    final RewardOutcome again = _evaluate(
      const ProgressState(dishes: <String>{'queijada'}, municipalities: <int>{2806701}),
      const ExperienceChange(dishId: 'queijada', municipalityCode: 2806701),
      granted: first.events.map((RewardEvent e) => e.key).toSet(),
      stamps: first.stampIds.toSet(),
      medals: first.achievementIds.toSet(),
    );
    expect(again.isEmpty, isTrue);
  });

  test('deleting and re-adding grants nothing, because the ledger keeps the keys', () {
    // After deleting the only queijada record the progress is empty again,
    // but the ledger, stamps and medals still hold what was earned.
    final RewardOutcome readded = _evaluate(
      const ProgressState(),
      const ExperienceChange(dishId: 'queijada'),
      granted: <String>{'first_taste|dish:queijada'},
      stamps: <String>{'dish:queijada'},
      medals: <String>{'primeira-garfada'},
    );
    expect(readded.isEmpty, isTrue);
  });

  test('a photo on a later record grants only the photo bonus', () {
    final RewardOutcome outcome = _evaluate(
      const ProgressState(dishes: <String>{'cuscuz'}),
      const ExperienceChange(dishId: 'cuscuz', hasPhoto: true),
      granted: <String>{'first_taste|dish:cuscuz'},
      stamps: <String>{'dish:cuscuz'},
      medals: <String>{'primeira-garfada'},
    );
    expect(outcome.events.map((RewardEvent e) => e.key), <String>['first_photo|dish:cuscuz']);
    expect(outcome.xp, 5);
  });

  test('completing a category grants its reward and the related medals', () {
    final RewardOutcome outcome = _evaluate(
      const ProgressState(dishes: <String>{'queijada'}),
      const ExperienceChange(dishId: 'bolo-de-macaxeira'),
      granted: <String>{'first_taste|dish:queijada'},
      stamps: <String>{'dish:queijada'},
      medals: <String>{'primeira-garfada'},
    );
    expect(outcome.events.map((RewardEvent e) => e.key), contains('category_complete|category:doces'));
    expect(outcome.achievementIds, containsAll(<String>['doce-sergipe', 'guardiao']));
  });

  test('ingredient criteria compare normalised names', () {
    final RewardOutcome outcome = _evaluate(
      const ProgressState(dishes: <String>{'bolo-de-macaxeira'}),
      const ExperienceChange(dishId: 'cuscuz'),
      granted: <String>{'first_taste|dish:bolo-de-macaxeira'},
      medals: <String>{'primeira-garfada'},
    );
    expect(outcome.achievementIds, contains('mandioca'));
  });

  test('a municipality-only record grants the municipality stamp and XP', () {
    final RewardOutcome outcome = _evaluate(
      const ProgressState(municipalities: <int>{2803500}),
      const ExperienceChange(municipalityCode: 2800308),
    );
    expect(outcome.stampIds, <String>['municipality:2800308']);
    expect(outcome.xp, 25);
    expect(outcome.achievementIds, contains('pe-na-estrada'));
  });

  test('unpublished dishes give no dish rewards', () {
    final RewardOutcome outcome = _evaluate(const ProgressState(), const ExperienceChange(dishId: 'inexistente'));
    expect(outcome.isEmpty, isTrue);
  });

  group('availability', () {
    const RewardEngine engine = RewardEngine(_facts);

    test('hides medals that the catalogue cannot support', () {
      // Only one dish in "mangue", three needed; 20 municipalities asked, the
      // catalogue holds 11.
      expect(engine.isAvailable(_medals[2].criterion), isFalse);
      expect(engine.isAvailable(_medals[7].criterion), isFalse);
    });

    test('offers medals the catalogue can support', () {
      expect(engine.isAvailable(_medals[0].criterion), isTrue);
      expect(engine.isAvailable(_medals[1].criterion), isTrue);
      expect(engine.isAvailable(_medals[6].criterion), isTrue);
    });

    test('unavailable medals are never granted', () {
      final RewardOutcome outcome = _evaluate(
        const ProgressState(dishes: <String>{'queijada', 'bolo-de-macaxeira', 'cuscuz'}),
        const ExperienceChange(dishId: 'caranguejo'),
      );
      expect(outcome.achievementIds, isNot(contains('sabores-do-mangue')));
      expect(outcome.achievementIds, contains('carteirinha'));
    });

    test('reports progress towards a criterion', () {
      final CriterionProgress progress = engine.progress(
        _medals[6].criterion,
        const ProgressState(dishes: <String>{'queijada', 'cuscuz'}),
      );
      expect(progress.current, 2);
      expect(progress.target, 4);
      expect(progress.fraction, 0.5);
      expect(progress.done, isFalse);
    });
  });

  group('levels (BR-24)', () {
    test('change exactly at 100, 250, 500 and 1000 XP', () {
      expect(LevelTable.forXp(0).number, 1);
      expect(LevelTable.forXp(99).number, 1);
      expect(LevelTable.forXp(100).number, 2);
      expect(LevelTable.forXp(249).number, 2);
      expect(LevelTable.forXp(250).number, 3);
      expect(LevelTable.forXp(499).number, 3);
      expect(LevelTable.forXp(500).number, 4);
      expect(LevelTable.forXp(999).number, 4);
      expect(LevelTable.forXp(1000).number, 5);
      expect(LevelTable.forXp(5000).number, 5);
    });

    test('progress inside a level', () {
      expect(LevelTable.forXp(175).progressFor(175), closeTo(0.5, 1e-9));
      expect(LevelTable.forXp(1200).progressFor(1200), 1.0);
      expect(LevelTable.forXp(1200).isLast, isTrue);
    });
  });
}
