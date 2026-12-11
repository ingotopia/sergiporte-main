import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/app/app_services.dart';
import 'package:sergiporte/data/models/catalogue_models.dart';
import 'package:sergiporte/data/models/user_models.dart';
import 'package:sergiporte/data/repositories/catalogue_repository.dart';
import 'package:sergiporte/data/services/seed_importer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A small catalogue, independent of the real content in assets/data.
Map<String, Object?> _fixture({int version = 1, bool withdrawCocada = false}) {
  return <String, Object?>{
    'catalogue.json': <String, Object?>{'version': version},
    'references.json': <Object?>[
      <String, Object?>{
        'id': 'ref-a',
        'authors': 'SILVA, A.',
        'title': 'Doces de São Cristóvão',
        'year': 2020,
        'venue': 'Revista X',
        'doi': '10.0000/x',
        'source_type': 'peer_reviewed_article',
      },
      <String, Object?>{
        'id': 'ibge',
        'authors': 'IBGE',
        'title': 'Localidades',
        'url': 'https://example.org/ibge',
        'source_type': 'institutional_document',
      },
    ],
    'municipalities.json': <Object?>[
      <String, Object?>{
        'ibge_code': 2806701,
        'name': 'São Cristóvão',
        'microregion': 'Aracaju',
        'mesoregion': 'Leste Sergipano',
        'summary': 'Texto com fonte.',
        'references': <Object?>[
          <String, Object?>{'id': 'ibge', 'locator': 'nome e código'},
        ],
        'content_status': 'published',
      },
      <String, Object?>{
        'ibge_code': 2803500,
        'name': 'Lagarto',
        'references': <Object?>[
          <String, Object?>{'id': 'ibge'},
        ],
        'content_status': 'pending',
      },
    ],
    'categories.json': <Object?>[
      <String, Object?>{'id': 'doces', 'name': 'Doces', 'sort_order': 1},
    ],
    'dishes.json': <Object?>[
      <String, Object?>{
        'id': 'queijada',
        'name': 'Queijada',
        'summary': 'Doce documentado em São Cristóvão.',
        'regional_scope': 'unknown',
        'categories': <Object?>['doces'],
        'ingredients': <Object?>['Coco', 'ovos'],
        'municipalities': <Object?>[
          <String, Object?>{'code': 2806701, 'note': 'Feita por doceiras.', 'reference': 'ref-a'},
        ],
        'festivities': <Object?>[
          <String, Object?>{'id': 'passos', 'reference': 'ref-a'},
        ],
        'references': <Object?>[
          <String, Object?>{'id': 'ref-a', 'locator': 'p. 5'},
        ],
        'content_status': 'published',
      },
      <String, Object?>{
        'id': 'cocada',
        'name': 'Cocada',
        'summary': 'Doce de coco.',
        'regional_scope': 'shared',
        'categories': <Object?>['doces'],
        'ingredients': <Object?>['coco'],
        'references': <Object?>[
          <String, Object?>{'id': 'ref-a'},
        ],
        'content_status': withdrawCocada ? 'withdrawn' : 'published',
      },
    ],
    'festivities.json': <Object?>[
      <String, Object?>{
        'id': 'passos',
        'name': 'Festa de Nosso Senhor dos Passos',
        'municipalities': <Object?>[2806701],
        'references': <Object?>[
          <String, Object?>{'id': 'ref-a'},
        ],
        'content_status': 'published',
      },
    ],
    'establishments.json': <Object?>[],
    'achievements.json': <Object?>[
      <String, Object?>{
        'id': 'primeira-garfada',
        'name': 'Primeira garfada',
        'description': 'Registre o primeiro prato.',
        'criterion': <String, Object?>{'type': 'distinct_dishes', 'count': 1},
        'sort_order': 1,
      },
      <String, Object?>{
        'id': 'doce-sergipe',
        'name': 'Doce Sergipe',
        'description': 'Prove dois doces.',
        'criterion': <String, Object?>{'type': 'distinct_dishes_in_category', 'category': 'doces', 'count': 2},
        'sort_order': 2,
      },
      <String, Object?>{
        'id': 'cinco-estrelas',
        'name': 'Cinco estrelas',
        'description': 'Check-in em cinco municípios.',
        'criterion': <String, Object?>{'type': 'distinct_checkin_municipalities', 'count': 5},
        'sort_order': 3,
      },
    ],
  };
}

AssetTextLoader _loader(Map<String, Object?> files) {
  return (String key) async => jsonEncode(files[key.replaceFirst(SeedImporter.folder, '')]);
}

Future<AppServices> _open(Directory photos, {Map<String, Object?>? files}) {
  return AppServices.open(
    databaseFactory: databaseFactoryFfiNoIsolate,
    databasePath: inMemoryDatabasePath,
    loadAsset: _loader(files ?? _fixture()),
    documentsDirectory: () async => photos,
  );
}

void main() {
  sqfliteFfiInit();
  late Directory photos;
  late AppServices services;

  setUp(() async {
    photos = await Directory.systemTemp.createTemp('sergiporte_test');
    services = await _open(photos);
  });

  tearDown(() async {
    await services.database.close();
    await photos.delete(recursive: true);
  });

  group('catalogue import', () {
    test('imports municipalities, dishes, festivities and stamps', () async {
      final List<MunicipalityListItem> places = await services.catalogue.municipalities();
      expect(places.map((MunicipalityListItem m) => m.municipality.name), <String>['Lagarto', 'São Cristóvão']);
      expect((await services.catalogue.dishes()).length, 2);
      expect((await services.catalogue.festivities()).single.name, 'Festa de Nosso Senhor dos Passos');
      final int stamps = (await services.database.query('stamp')).length;
      expect(stamps, 2 + 2, reason: 'one per published dish and one per municipality');
    });

    test('does not import the same version twice', () async {
      final bool imported = await SeedImporter(load: _loader(_fixture())).importIfNeeded(services.database);
      expect(imported, isFalse);
    });

    test('a new version updates in place and withdraws missing content', () async {
      final bool imported = await SeedImporter(
        load: _loader(_fixture(version: 2, withdrawCocada: true)),
      ).importIfNeeded(services.database);
      expect(imported, isTrue);
      expect((await services.catalogue.dishes()).map((DishListItem d) => d.id), <String>['queijada']);
    });

    /// Version 2 of the fixture with only São Cristóvão and the first medal.
    Map<String, Object?> shrunkFixture() {
      final Map<String, Object?> files = _fixture(version: 2);
      files['municipalities.json'] = (files['municipalities.json']! as List<Object?>).take(1).toList();
      files['achievements.json'] = (files['achievements.json']! as List<Object?>).take(1).toList();
      return files;
    }

    test('a new version removes municipalities and medals that left the seed', () async {
      await SeedImporter(load: _loader(shrunkFixture())).importIfNeeded(services.database);
      expect((await services.catalogue.municipalities()).single.municipality.name, 'São Cristóvão');
      expect(await services.database.query('stamp', where: "kind = 'municipality'"), hasLength(1));
      expect(
        (await services.database.query('achievement')).map((Map<String, Object?> r) => r['id']),
        <String>['primeira-garfada'],
      );
      expect((await services.passport.load()).municipalityStamps, hasLength(1));
    });

    test('a municipality in the diary is kept when it leaves the seed', () async {
      await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 9, 12), municipalityCode: 2803500),
      );
      await SeedImporter(load: _loader(shrunkFixture())).importIfNeeded(services.database);
      expect(
        (await services.catalogue.municipalities()).map((MunicipalityListItem m) => m.municipality.name),
        <String>['Lagarto', 'São Cristóvão'],
      );
    });
  });

  group('search (BR-31, BR-32)', () {
    test('ignores accents and case in names and ingredients', () async {
      expect((await services.catalogue.dishes(const DishFilter(query: 'QUEIJADA'))).single.id, 'queijada');
      expect((await services.catalogue.municipalities(query: 'sao cristovao')).single.municipality.ibgeCode, 2806701);
      expect((await services.catalogue.dishes(const DishFilter(query: 'côco'))).length, 2);
    });

    test('filters by category, municipality, tried and favourites', () async {
      expect(
        (await services.catalogue.dishes(const DishFilter(municipalityCode: 2806701))).single.id,
        'queijada',
      );
      expect((await services.catalogue.dishes(const DishFilter(categoryIds: <String>{'doces'}))).length, 2);
      expect(await services.catalogue.dishes(const DishFilter(onlyTried: true)), isEmpty);
      await services.favourites.toggle('dish', 'cocada');
      expect((await services.catalogue.dishes(const DishFilter(onlyFavourites: true))).single.id, 'cocada');
    });
  });

  group('dish and municipality pages', () {
    test('a dish page brings its sources and links', () async {
      final DishDetail detail = (await services.catalogue.dish('queijada'))!;
      expect(detail.categories.single.name, 'Doces');
      expect(detail.ingredients, <String>['Coco', 'ovos']);
      expect(detail.municipalities.single.reference.id, 'ref-a');
      expect(detail.festivities.single.id, 'passos');
      expect(detail.citations.single.locator, 'p. 5');
      expect(detail.citations.single.reference.link, 'https://doi.org/10.0000/x');
      expect(detail.tried, isFalse);
    });

    test('a municipality without verified content is marked pending (BR-06)', () async {
      final MunicipalityDetail lagarto = (await services.catalogue.municipality(2803500))!;
      expect(lagarto.municipality.hasContent, isFalse);
      final MunicipalityDetail sc = (await services.catalogue.municipality(2806701))!;
      expect(sc.municipality.hasContent, isTrue);
      expect(sc.dishes.single.id, 'queijada');
    });
  });

  group('diary and rewards (BR-15, BR-22, BR-23)', () {
    test('the first record grants stamps, XP and the first medal once', () async {
      final SaveResult first = await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 9, 12), dishId: 'queijada', municipalityCode: 2806701),
      );
      expect(first.xp, 10 + 25);
      expect(first.rewards.map((UnlockedReward r) => r.kind),
          unorderedEquals(<String>['dish_stamp', 'municipality_stamp', 'achievement']));

      final SaveResult again = await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 10, 12), dishId: 'queijada', municipalityCode: 2806701),
      );
      expect(again.hasRewards, isFalse);

      final PassportView passport = await services.passport.load();
      expect(passport.xp, 35);
      expect(passport.level.number, 1);
      expect(passport.dishesTried, 1);
      expect(passport.experienceCount, 2);
      expect(passport.achievements.map((AchievementView a) => a.id), isNot(contains('cinco-estrelas')));
    });

    test('deleting and re-adding a record grants nothing new', () async {
      final SaveResult first = await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 9), dishId: 'cocada'),
      );
      await services.experiences.delete(first.experienceId);
      final SaveResult readded = await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 9), dishId: 'cocada'),
      );
      expect(readded.hasRewards, isFalse);
      expect((await services.passport.load()).xp, 10);
    });

    test('an invalid record is refused (BR-11, BR-12)', () async {
      await expectLater(
        services.experiences.save(ExperienceDraft(occurredAt: DateTime(2026))),
        throwsArgumentError,
      );
      await expectLater(
        services.experiences.save(ExperienceDraft(occurredAt: DateTime(2026), dishId: 'queijada', rating: 6)),
        throwsArgumentError,
      );
      expect(await services.experiences.list(), isEmpty);
    });

    test('a photo is deleted with its record (BR-16)', () async {
      final File picked = File('${photos.path}/picked.jpg')..writeAsBytesSync(<int>[1, 2, 3]);
      final String stored = await services.photos.importPhoto(picked.path);
      final SaveResult saved = await services.experiences.save(
        ExperienceDraft(occurredAt: DateTime(2026, 12, 9), dishId: 'queijada', photoPath: stored),
      );
      expect(saved.xp, 10 + 5, reason: 'first taste and first photo');
      expect(services.photos.fileFor(stored).existsSync(), isTrue);
      await services.experiences.delete(saved.experienceId);
      expect(services.photos.fileFor(stored).existsSync(), isFalse);
    });

    test('"Apagar meus dados" clears user data and keeps the catalogue (BR-30)', () async {
      await services.profile.saveNickname('Indigo');
      await services.favourites.toggle('municipality', '2806701');
      await services.experiences.save(ExperienceDraft(occurredAt: DateTime(2026, 12, 9), dishId: 'queijada'));
      await services.userData.deleteAll();
      final PassportView passport = await services.passport.load();
      expect(passport.xp, 0);
      expect(passport.experienceCount, 0);
      expect(passport.nickname, 'Viajante');
      expect(await services.favourites.list(), isEmpty);
      expect((await services.catalogue.dishes()).length, 2);
    });
  });

  test('onboarding is remembered', () async {
    expect(await services.profile.onboardingDone(), isFalse);
    await services.profile.setOnboardingDone();
    expect(await services.profile.onboardingDone(), isTrue);
  });
}
