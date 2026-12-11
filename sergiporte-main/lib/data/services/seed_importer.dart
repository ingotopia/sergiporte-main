import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../domain/search/normalise.dart';

/// Reads a text asset; `rootBundle.loadString` in the app, a file reader in
/// tests.
typedef AssetTextLoader = Future<String> Function(String key);

/// The catalogue as bundled in assets/data/.
class CatalogueSeed {
  const CatalogueSeed({
    required this.version,
    required this.references,
    required this.municipalities,
    required this.categories,
    required this.dishes,
    required this.festivities,
    required this.establishments,
    required this.achievements,
  });

  final int version;
  final List<Map<String, dynamic>> references;
  final List<Map<String, dynamic>> municipalities;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> dishes;
  final List<Map<String, dynamic>> festivities;
  final List<Map<String, dynamic>> establishments;
  final List<Map<String, dynamic>> achievements;
}

/// Imports the bundled catalogue into SQLite when its version changes
/// (docs/database_design.md, "Versioned seed").
///
/// The import runs in one transaction and never touches user data:
/// catalogue rows are updated in place or inserted (no `INSERT OR REPLACE`,
/// which would delete rows that the diary refers to), association tables are
/// rebuilt, and dishes or festivities missing from the new seed are marked
/// `withdrawn` instead of deleted. Municipalities and medals missing from the
/// seed are deleted only when no user data points to them.
class SeedImporter {
  SeedImporter({required this.load});

  static const String folder = 'assets/data/';

  final AssetTextLoader load;

  Future<CatalogueSeed> read() async {
    final Map<String, dynamic> meta =
        jsonDecode(await load('${folder}catalogue.json')) as Map<String, dynamic>;
    return CatalogueSeed(
      version: (meta['version'] as num).toInt(),
      references: await _list('references.json'),
      municipalities: await _list('municipalities.json'),
      categories: await _list('categories.json'),
      dishes: await _list('dishes.json'),
      festivities: await _list('festivities.json'),
      establishments: await _list('establishments.json'),
      achievements: await _list('achievements.json'),
    );
  }

  /// Imports the catalogue if the database holds another version. Returns
  /// whether an import took place.
  Future<bool> importIfNeeded(Database db) async {
    final CatalogueSeed seed = await read();
    final List<Map<String, Object?>> rows = await db.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: <Object?>['catalogue_version'],
    );
    final String? current = rows.isEmpty ? null : rows.first['value'] as String?;
    if (current == '${seed.version}') {
      return false;
    }
    await db.transaction((Transaction txn) => importSeed(txn, seed));
    return true;
  }

  /// Writes [seed] through [db]; call it inside a transaction.
  static Future<void> importSeed(DatabaseExecutor db, CatalogueSeed seed) async {
    final String now = DateTime.now().toIso8601String();

    for (final Map<String, dynamic> r in seed.references) {
      await _upsert(db, 'bibliographic_reference', <String, Object?>{
        'id': r['id'],
        'authors': r['authors'],
        'title': r['title'],
        'year': r['year'],
        'venue': r['venue'],
        'doi': r['doi'],
        'url': r['url'],
        'source_type': r['source_type'],
        'accessed_on': r['accessed_on'],
        'note': r['note'],
      }, 'id = ?', <Object?>[r['id']]);
    }

    await db.delete('municipality_reference');
    for (final Map<String, dynamic> m in seed.municipalities) {
      final int code = (m['ibge_code'] as num).toInt();
      await _upsert(db, 'municipality', <String, Object?>{
        'ibge_code': code,
        'name': m['name'],
        'name_search': normaliseForSearch(m['name'] as String),
        'microregion': m['microregion'],
        'mesoregion': m['mesoregion'],
        'latitude': m['latitude'],
        'longitude': m['longitude'],
        'summary': m['summary'],
        'history': m['history'],
        'culture': m['culture'],
        'gastronomy': m['gastronomy'],
        'content_status': m['content_status'] ?? 'pending',
      }, 'ibge_code = ?', <Object?>[code]);
      for (final Map<String, dynamic> c in _maps(m['references'])) {
        await db.insert('municipality_reference', <String, Object?>{
          'municipality_code': code,
          'reference_id': c['id'],
          'locator': c['locator'],
        });
      }
      await _upsert(db, 'stamp', <String, Object?>{
        'id': 'municipality:$code',
        'kind': 'municipality',
        'subject_id': '$code',
        'title': m['name'],
      }, 'id = ?', <Object?>['municipality:$code']);
    }

    for (final Map<String, dynamic> c in seed.categories) {
      await _upsert(db, 'category', <String, Object?>{
        'id': c['id'],
        'name': c['name'],
        'description': c['description'],
        'sort_order': c['sort_order'] ?? 0,
      }, 'id = ?', <Object?>[c['id']]);
    }

    // Association tables are catalogue-only: rebuild them from the seed.
    for (final String table in <String>[
      'dish_category',
      'dish_ingredient',
      'dish_municipality',
      'dish_reference',
      'dish_festivity',
      'festivity_municipality',
      'festivity_reference',
      'establishment_dish',
    ]) {
      await db.delete(table);
    }

    await db.update('dish', <String, Object?>{'content_status': 'withdrawn'});
    for (final Map<String, dynamic> d in seed.dishes) {
      final String id = d['id'] as String;
      final String status = d['content_status'] as String? ?? 'pending';
      await _upsert(db, 'dish', <String, Object?>{
        'id': id,
        'name': d['name'],
        'name_search': normaliseForSearch(d['name'] as String),
        'summary': d['summary'],
        'history': d['history'],
        'preparation': d['preparation'],
        'allergen_note': d['allergen_note'],
        'regional_scope': d['regional_scope'] ?? 'unknown',
        'image_path': d['image_path'],
        'image_credit': d['image_credit'],
        'image_licence': d['image_licence'],
        'content_status': status,
      }, 'id = ?', <Object?>[id]);
      for (final String category in _strings(d['categories'])) {
        await db.insert('dish_category', <String, Object?>{'dish_id': id, 'category_id': category});
      }
      for (final String ingredient in _strings(d['ingredients'])) {
        await db.insert(
          'dish_ingredient',
          <String, Object?>{
            'dish_id': id,
            'ingredient': ingredient,
            'ingredient_search': normaliseForSearch(ingredient),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      for (final Map<String, dynamic> link in _maps(d['municipalities'])) {
        await db.insert('dish_municipality', <String, Object?>{
          'dish_id': id,
          'municipality_code': (link['code'] as num).toInt(),
          'relation_note': link['note'],
          'reference_id': link['reference'],
        });
      }
      for (final Map<String, dynamic> c in _maps(d['references'])) {
        await db.insert('dish_reference', <String, Object?>{
          'dish_id': id,
          'reference_id': c['id'],
          'locator': c['locator'],
        });
      }
      if (status == 'published') {
        await _upsert(db, 'stamp', <String, Object?>{
          'id': 'dish:$id',
          'kind': 'dish',
          'subject_id': id,
          'title': d['name'],
        }, 'id = ?', <Object?>['dish:$id']);
      }
    }

    await db.update('festivity', <String, Object?>{'content_status': 'withdrawn'});
    for (final Map<String, dynamic> f in seed.festivities) {
      final String id = f['id'] as String;
      await _upsert(db, 'festivity', <String, Object?>{
        'id': id,
        'name': f['name'],
        'name_search': normaliseForSearch(f['name'] as String),
        'description': f['description'],
        'period': f['period'],
        'content_status': f['content_status'] ?? 'pending',
      }, 'id = ?', <Object?>[id]);
      for (final Object code in _items<Object>(f['municipalities'])) {
        await db.insert('festivity_municipality', <String, Object?>{
          'festivity_id': id,
          'municipality_code': (code as num).toInt(),
        });
      }
      for (final Map<String, dynamic> c in _maps(f['references'])) {
        await db.insert('festivity_reference', <String, Object?>{
          'festivity_id': id,
          'reference_id': c['id'],
          'locator': c['locator'],
        });
      }
    }
    // Dish–festivity links are declared on the dishes, after both exist.
    for (final Map<String, dynamic> d in seed.dishes) {
      for (final Map<String, dynamic> link in _maps(d['festivities'])) {
        await db.insert('dish_festivity', <String, Object?>{
          'dish_id': d['id'],
          'festivity_id': link['id'],
          'reference_id': link['reference'],
        });
      }
    }

    for (final Map<String, dynamic> e in seed.establishments) {
      final String id = e['id'] as String;
      await _upsert(db, 'establishment', <String, Object?>{
        'id': id,
        'name': e['name'],
        'name_search': normaliseForSearch(e['name'] as String),
        'municipality_code': (e['municipality_code'] as num).toInt(),
        'kind': e['kind'],
        'address': e['address'],
        'latitude': e['latitude'],
        'longitude': e['longitude'],
        'verified_on': e['verified_on'],
        'verification_note': e['verification_note'],
        'reference_id': e['reference_id'],
        'is_demo': 0,
      }, 'id = ?', <Object?>[id]);
      for (final Map<String, dynamic> link in _maps(e['dishes'])) {
        await db.insert('establishment_dish', <String, Object?>{
          'establishment_id': id,
          'dish_id': link['id'],
          'verified_on': link['verified_on'],
        });
      }
    }

    for (final Map<String, dynamic> a in seed.achievements) {
      await _upsert(db, 'achievement', <String, Object?>{
        'id': a['id'],
        'name': a['name'],
        'description': a['description'],
        'criterion': jsonEncode(a['criterion']),
        'sort_order': a['sort_order'],
      }, 'id = ?', <Object?>[a['id']]);
    }

    await _pruneMunicipalities(db, seed);
    await _pruneAchievements(db, seed);

    await _upsert(db, 'app_meta', <String, Object?>{'key': 'catalogue_version', 'value': '${seed.version}'},
        'key = ?', <Object?>['catalogue_version']);
    await _upsert(db, 'app_meta', <String, Object?>{'key': 'catalogue_imported_at', 'value': now},
        'key = ?', <Object?>['catalogue_imported_at']);
  }

  /// Removes the municipalities that left the seed (the catalogue keeps only
  /// the largest cities), with their locked stamps. A municipality that the
  /// diary or an unlocked stamp still points to is kept.
  static Future<void> _pruneMunicipalities(DatabaseExecutor db, CatalogueSeed seed) async {
    final List<Object?> codes =
        seed.municipalities.map((Map<String, dynamic> m) => '${(m['ibge_code'] as num).toInt()}').toList();
    await db.delete(
      'stamp',
      where: "kind = 'municipality' AND ${_notIn('subject_id', codes)} "
          'AND id NOT IN (SELECT stamp_id FROM unlocked_stamp)',
      whereArgs: codes,
    );
    await db.delete(
      'municipality',
      where: "${_notIn('CAST(ibge_code AS TEXT)', codes)} "
          'AND ibge_code NOT IN (SELECT municipality_code FROM experience WHERE municipality_code IS NOT NULL) '
          "AND NOT EXISTS (SELECT 1 FROM stamp s WHERE s.kind = 'municipality' "
          'AND s.subject_id = CAST(ibge_code AS TEXT))',
      whereArgs: codes,
    );
  }

  /// Removes the medals that left the seed, unless one was already earned.
  static Future<void> _pruneAchievements(DatabaseExecutor db, CatalogueSeed seed) async {
    final List<Object?> ids = seed.achievements.map((Map<String, dynamic> a) => a['id']).toList();
    await db.delete(
      'achievement',
      where: "${_notIn('id', ids)} AND id NOT IN (SELECT achievement_id FROM unlocked_achievement)",
      whereArgs: ids,
    );
  }

  /// SQL condition "[column] is not one of [values]", with one placeholder per
  /// value; always true for an empty list (`NOT IN ()` is not valid SQL).
  static String _notIn(String column, List<Object?> values) {
    if (values.isEmpty) {
      return '1 = 1';
    }
    return '$column NOT IN (${List<String>.filled(values.length, '?').join(', ')})';
  }

  Future<List<Map<String, dynamic>>> _list(String file) async {
    final Object? decoded = jsonDecode(await load('$folder$file'));
    return _maps(decoded);
  }

  /// Updates the row matched by [where], or inserts it when there is none.
  /// Works on every SQLite version shipped with Android (no UPSERT syntax).
  static Future<void> _upsert(
    DatabaseExecutor db,
    String table,
    Map<String, Object?> values,
    String where,
    List<Object?> whereArgs,
  ) async {
    final int updated = await db.update(table, values, where: where, whereArgs: whereArgs);
    if (updated == 0) {
      await db.insert(table, values);
    }
  }

  static List<Map<String, dynamic>> _maps(Object? value) {
    if (value is! List) {
      return const <Map<String, dynamic>>[];
    }
    return value.whereType<Map<String, dynamic>>().toList();
  }

  static List<String> _strings(Object? value) {
    if (value is! List) {
      return const <String>[];
    }
    return value.whereType<String>().toList();
  }

  static List<T> _items<T>(Object? value) {
    if (value is! List) {
      return <T>[];
    }
    return value.whereType<T>().toList();
  }
}
