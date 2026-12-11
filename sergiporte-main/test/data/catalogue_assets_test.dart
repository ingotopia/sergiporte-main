import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/domain/gamification/achievement_criterion.dart';

/// Checks the real catalogue in assets/data against the content rules of
/// docs/business_rules.md before it reaches the app.
List<Map<String, dynamic>> _read(String file) {
  final Object? decoded = jsonDecode(File('assets/data/$file').readAsStringSync());
  return (decoded! as List<dynamic>).cast<Map<String, dynamic>>();
}

void main() {
  final List<Map<String, dynamic>> references = _read('references.json');
  final List<Map<String, dynamic>> municipalities = _read('municipalities.json');
  final List<Map<String, dynamic>> categories = _read('categories.json');
  final List<Map<String, dynamic>> dishes = _read('dishes.json');
  final List<Map<String, dynamic>> festivities = _read('festivities.json');
  final List<Map<String, dynamic>> establishments = _read('establishments.json');
  final List<Map<String, dynamic>> achievements = _read('achievements.json');

  final Set<String> referenceIds = references.map((Map<String, dynamic> r) => r['id'] as String).toSet();
  final Set<int> codes = municipalities.map((Map<String, dynamic> m) => m['ibge_code'] as int).toSet();
  final Set<String> categoryIds = categories.map((Map<String, dynamic> c) => c['id'] as String).toSet();
  final Set<String> festivityIds = festivities.map((Map<String, dynamic> f) => f['id'] as String).toSet();
  final Set<String> dishIds = dishes.map((Map<String, dynamic> d) => d['id'] as String).toSet();

  void expectCitations(Object? citations, String owner) {
    final List<dynamic> list = citations as List<dynamic>? ?? <dynamic>[];
    expect(list, isNotEmpty, reason: '$owner has no reference (BR-01)');
    for (final dynamic c in list) {
      expect(referenceIds, contains((c as Map<String, dynamic>)['id']), reason: '$owner cites an unknown reference');
    }
  }

  test('the catalogue version is a positive integer', () {
    final Map<String, dynamic> meta =
        jsonDecode(File('assets/data/catalogue.json').readAsStringSync()) as Map<String, dynamic>;
    expect(meta['version'], isA<int>());
    expect(meta['version'] as int, greaterThan(0));
  });

  test('references are unique and classified (BR-08)', () {
    expect(referenceIds.length, references.length);
    const Set<String> types = <String>{
      'peer_reviewed_article',
      'institutional_document',
      'book',
      'academic_work',
      'other',
    };
    for (final Map<String, dynamic> r in references) {
      expect(types, contains(r['source_type']), reason: '${r['id']}');
      expect(r['authors'], isNotEmpty);
      expect(r['title'], isNotEmpty);
      expect(r['doi'] != null || r['url'] != null, isTrue, reason: '${r['id']} cannot be opened');
    }
  });

  test('the largest cities of Sergipe, plus Indiaroba, with unique IBGE codes', () {
    // The ten most populous municipalities (IBGE, Censo 2022, SIDRA table
    // 4709) and Indiaroba, which the mangaba content depends on.
    const Set<int> expected = <int>{
      2800308, // Aracaju
      2804805, // Nossa Senhora do Socorro
      2802908, // Itabaiana
      2803500, // Lagarto
      2806701, // São Cristóvão
      2802106, // Estância
      2807402, // Tobias Barreto
      2807105, // Simão Dias
      2800605, // Barra dos Coqueiros
      2804508, // Nossa Senhora da Glória
      2802809, // Indiaroba
    };
    expect(codes, expected);
    expect(municipalities.length, expected.length);
    expect(municipalities.map((Map<String, dynamic> m) => m['name']).toSet().length, expected.length);
    for (final Map<String, dynamic> m in municipalities) {
      final int code = m['ibge_code'] as int;
      expect(code, inInclusiveRange(2800000, 2899999));
      expectCitations(m['references'], m['name'] as String);
      if (m['content_status'] == 'published') {
        expect(
          m['summary'] != null || m['history'] != null || m['culture'] != null || m['gastronomy'] != null,
          isTrue,
          reason: '${m['name']} is published without text',
        );
      } else {
        expect(m['content_status'], 'pending');
      }
    }
  });

  test('every dish is sourced and consistent (BR-01, BR-02, BR-03)', () {
    expect(dishIds.length, dishes.length, reason: 'duplicate dish ids');
    for (final Map<String, dynamic> d in dishes) {
      final String id = d['id'] as String;
      expect(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(id), isTrue, reason: 'id $id is not a slug');
      expect(<String>['characteristic', 'shared', 'unknown'], contains(d['regional_scope']), reason: id);
      expect((d['summary'] as String).trim(), isNotEmpty, reason: id);
      expectCitations(d['references'], id);
      for (final dynamic c in d['categories'] as List<dynamic>? ?? <dynamic>[]) {
        expect(categoryIds, contains(c), reason: '$id has an unknown category');
      }
      for (final dynamic link in d['municipalities'] as List<dynamic>? ?? <dynamic>[]) {
        final Map<String, dynamic> m = link as Map<String, dynamic>;
        expect(codes, contains(m['code']), reason: '$id links an unknown municipality');
        expect(referenceIds, contains(m['reference']), reason: '$id links a municipality without source');
      }
      for (final dynamic link in d['festivities'] as List<dynamic>? ?? <dynamic>[]) {
        final Map<String, dynamic> f = link as Map<String, dynamic>;
        expect(festivityIds, contains(f['id']), reason: '$id links an unknown festivity');
        expect(referenceIds, contains(f['reference']), reason: '$id links a festivity without source');
      }
    }
  });

  test('every festivity is sourced', () {
    for (final Map<String, dynamic> f in festivities) {
      expectCitations(f['references'], f['id'] as String);
      for (final dynamic code in f['municipalities'] as List<dynamic>? ?? <dynamic>[]) {
        expect(codes, contains(code));
      }
    }
  });

  test('establishments are verified and never demonstration data (BR-04, BR-05)', () {
    for (final Map<String, dynamic> e in establishments) {
      expect(e['verified_on'], isNotNull, reason: '${e['id']}');
      expect(e['verification_note'], isNotNull, reason: '${e['id']}');
      expect(codes, contains(e['municipality_code']));
      expect(e['is_demo'] == null || e['is_demo'] == 0, isTrue);
    }
  });

  test('medal criteria are known types (BR-25)', () {
    const Set<String> known = <String>{
      AchievementCriterion.distinctDishes,
      AchievementCriterion.distinctDishesInCategory,
      AchievementCriterion.distinctMunicipalities,
      AchievementCriterion.anyCategoryComplete,
      AchievementCriterion.dishWithIngredient,
      AchievementCriterion.collectionComplete,
    };
    for (final Map<String, dynamic> a in achievements) {
      final AchievementCriterion c = AchievementCriterion.fromJson(a['criterion'] as Map<String, dynamic>);
      expect(known, contains(c.type), reason: '${a['id']}');
    }
  });
}
