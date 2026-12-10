import 'package:sqflite/sqflite.dart';

import '../../domain/gamification/reward_engine.dart';
import '../../domain/search/normalise.dart';
import '../models/catalogue_models.dart';

/// Filters of the Sabores list (business rule BR-32: AND across kinds, OR
/// within a kind).
class DishFilter {
  const DishFilter({
    this.query = '',
    this.categoryIds = const <String>{},
    this.municipalityCode,
    this.onlyTried = false,
    this.onlyFavourites = false,
  });

  final String query;
  final Set<String> categoryIds;
  final int? municipalityCode;
  final bool onlyTried;
  final bool onlyFavourites;

  bool get isEmpty =>
      query.trim().isEmpty &&
      categoryIds.isEmpty &&
      municipalityCode == null &&
      !onlyTried &&
      !onlyFavourites;
}

/// Read access to the published catalogue: dishes, municipalities,
/// festivities, establishments and references.
class CatalogueRepository {
  CatalogueRepository(this._db);

  final Database _db;

  static const String _triedSql = 'EXISTS (SELECT 1 FROM experience e WHERE e.dish_id = d.id)';
  static const String _favouriteSql =
      "EXISTS (SELECT 1 FROM favourite f WHERE f.entity_type = 'dish' AND f.entity_id = d.id)";

  Future<List<FoodCategory>> categories() async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      'SELECT c.* FROM category c WHERE EXISTS ('
      'SELECT 1 FROM dish_category dc JOIN dish d ON d.id = dc.dish_id '
      "WHERE dc.category_id = c.id AND d.content_status = 'published') "
      'ORDER BY c.sort_order, c.name',
    );
    return rows.map(FoodCategory.fromMap).toList();
  }

  Future<List<DishListItem>> dishes([DishFilter filter = const DishFilter()]) async {
    final List<String> where = <String>["d.content_status = 'published'"];
    final List<Object?> args = <Object?>[];
    final String query = normaliseForSearch(filter.query);
    if (query.isNotEmpty) {
      where.add('(d.name_search LIKE ? OR EXISTS (SELECT 1 FROM dish_ingredient i '
          'WHERE i.dish_id = d.id AND i.ingredient_search LIKE ?))');
      args
        ..add('%$query%')
        ..add('%$query%');
    }
    if (filter.categoryIds.isNotEmpty) {
      final String marks = List<String>.filled(filter.categoryIds.length, '?').join(', ');
      where.add('EXISTS (SELECT 1 FROM dish_category c WHERE c.dish_id = d.id '
          'AND c.category_id IN ($marks))');
      args.addAll(filter.categoryIds);
    }
    final int? code = filter.municipalityCode;
    if (code != null) {
      where.add('EXISTS (SELECT 1 FROM dish_municipality m WHERE m.dish_id = d.id '
          'AND m.municipality_code = ?)');
      args.add(code);
    }
    if (filter.onlyTried) {
      where.add(_triedSql);
    }
    if (filter.onlyFavourites) {
      where.add(_favouriteSql);
    }
    return _dishItems('WHERE ${where.join(' AND ')}', args);
  }

  Future<List<DishListItem>> _dishItems(String whereClause, List<Object?> args) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      'SELECT d.id, d.name, d.summary, d.regional_scope, '
      '$_triedSql AS tried, $_favouriteSql AS favourite, '
      '(SELECT group_concat(c.name, \', \') FROM dish_category dc '
      'JOIN category c ON c.id = dc.category_id WHERE dc.dish_id = d.id) AS category_names '
      'FROM dish d $whereClause ORDER BY d.name_search',
      args,
    );
    return rows.map(_dishItem).toList();
  }

  static DishListItem _dishItem(Map<String, Object?> row) {
    final String? names = row['category_names'] as String?;
    return DishListItem(
      id: row['id']! as String,
      name: row['name']! as String,
      summary: row['summary']! as String,
      regionalScope: row['regional_scope']! as String,
      tried: (row['tried'] as int? ?? 0) == 1,
      favourite: (row['favourite'] as int? ?? 0) == 1,
      categoryNames: names == null || names.isEmpty ? const <String>[] : names.split(', '),
    );
  }

  Future<DishDetail?> dish(String id) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'dish',
      where: "id = ? AND content_status = 'published'",
      whereArgs: <Object?>[id],
    );
    if (rows.isEmpty) {
      return null;
    }
    final List<Map<String, Object?>> categories = await _db.rawQuery(
      'SELECT c.* FROM category c JOIN dish_category dc ON dc.category_id = c.id '
      'WHERE dc.dish_id = ? ORDER BY c.sort_order',
      <Object?>[id],
    );
    final List<Map<String, Object?>> ingredients = await _db.query(
      'dish_ingredient',
      columns: <String>['ingredient'],
      where: 'dish_id = ?',
      whereArgs: <Object?>[id],
      orderBy: 'ingredient_search',
    );
    final List<Map<String, Object?>> municipalities = await _db.rawQuery(
      'SELECT m.ibge_code, m.name, dm.relation_note, r.* FROM dish_municipality dm '
      'JOIN municipality m ON m.ibge_code = dm.municipality_code '
      'JOIN bibliographic_reference r ON r.id = dm.reference_id '
      'WHERE dm.dish_id = ? ORDER BY m.name_search',
      <Object?>[id],
    );
    final List<Map<String, Object?>> festivities = await _db.rawQuery(
      'SELECT f.id AS festivity_id, f.name AS festivity_name, r.* FROM dish_festivity df '
      'JOIN festivity f ON f.id = df.festivity_id '
      'JOIN bibliographic_reference r ON r.id = df.reference_id '
      "WHERE df.dish_id = ? AND f.content_status = 'published' ORDER BY f.name_search",
      <Object?>[id],
    );
    final List<Map<String, Object?>> establishments = await _db.rawQuery(
      'SELECT e.*, m.name AS municipality_name FROM establishment_dish ed '
      'JOIN establishment e ON e.id = ed.establishment_id '
      'JOIN municipality m ON m.ibge_code = e.municipality_code '
      'WHERE ed.dish_id = ? AND e.is_demo = 0 ORDER BY e.name_search',
      <Object?>[id],
    );
    final List<Map<String, Object?>> citations = await _db.rawQuery(
      'SELECT r.*, dr.locator FROM dish_reference dr '
      'JOIN bibliographic_reference r ON r.id = dr.reference_id '
      'WHERE dr.dish_id = ? ORDER BY r.authors',
      <Object?>[id],
    );
    final int experiences = Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COUNT(*) FROM experience WHERE dish_id = ?',
          <Object?>[id],
        )) ??
        0;
    final bool favourite = await _isFavourite('dish', id);

    return DishDetail(
      dish: Dish.fromMap(rows.first),
      categories: categories.map(FoodCategory.fromMap).toList(),
      ingredients: ingredients.map((Map<String, Object?> r) => r['ingredient']! as String).toList(),
      municipalities: municipalities
          .map((Map<String, Object?> r) => DishMunicipalityLink(
                ibgeCode: r['ibge_code']! as int,
                name: r['name']! as String,
                note: r['relation_note'] as String?,
                reference: BibliographicReference.fromMap(r),
              ))
          .toList(),
      festivities: festivities
          .map((Map<String, Object?> r) => FestivityLink(
                id: r['festivity_id']! as String,
                name: r['festivity_name']! as String,
                reference: BibliographicReference.fromMap(r),
              ))
          .toList(),
      establishments: establishments.map(Establishment.fromMap).toList(),
      citations: citations.map(_citation).toList(),
      experienceCount: experiences,
      favourite: favourite,
    );
  }

  Future<List<MunicipalityListItem>> municipalities({String query = '', bool onlyWithContent = false}) async {
    final List<String> where = <String>[];
    final List<Object?> args = <Object?>[];
    final String normalised = normaliseForSearch(query);
    if (normalised.isNotEmpty) {
      where.add('m.name_search LIKE ?');
      args.add('%$normalised%');
    }
    if (onlyWithContent) {
      where.add("m.content_status = 'published'");
    }
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      'SELECT m.*, '
      "(SELECT COUNT(*) FROM dish_municipality dm JOIN dish d ON d.id = dm.dish_id "
      "WHERE dm.municipality_code = m.ibge_code AND d.content_status = 'published') AS dish_count, "
      'EXISTS (SELECT 1 FROM experience e WHERE e.municipality_code = m.ibge_code) AS visited '
      'FROM municipality m ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
      'ORDER BY m.name_search',
      args,
    );
    return rows
        .map((Map<String, Object?> r) => MunicipalityListItem(
              municipality: Municipality.fromMap(r),
              dishCount: r['dish_count'] as int? ?? 0,
              visited: (r['visited'] as int? ?? 0) == 1,
            ))
        .toList();
  }

  Future<MunicipalityDetail?> municipality(int ibgeCode) async {
    final List<Map<String, Object?>> rows =
        await _db.query('municipality', where: 'ibge_code = ?', whereArgs: <Object?>[ibgeCode]);
    if (rows.isEmpty) {
      return null;
    }
    final List<DishListItem> dishes = await _dishItems(
      "WHERE d.content_status = 'published' AND EXISTS (SELECT 1 FROM dish_municipality dm "
      'WHERE dm.dish_id = d.id AND dm.municipality_code = ?)',
      <Object?>[ibgeCode],
    );
    final List<Map<String, Object?>> festivities = await _db.rawQuery(
      'SELECT f.* FROM festivity f JOIN festivity_municipality fm ON fm.festivity_id = f.id '
      "WHERE fm.municipality_code = ? AND f.content_status = 'published' ORDER BY f.name_search",
      <Object?>[ibgeCode],
    );
    final List<Map<String, Object?>> establishments = await _db.rawQuery(
      'SELECT e.*, m.name AS municipality_name FROM establishment e '
      'JOIN municipality m ON m.ibge_code = e.municipality_code '
      'WHERE e.municipality_code = ? AND e.is_demo = 0 ORDER BY e.name_search',
      <Object?>[ibgeCode],
    );
    final List<Map<String, Object?>> citations = await _db.rawQuery(
      'SELECT r.*, mr.locator FROM municipality_reference mr '
      'JOIN bibliographic_reference r ON r.id = mr.reference_id '
      'WHERE mr.municipality_code = ? ORDER BY r.authors',
      <Object?>[ibgeCode],
    );
    final int experiences = Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COUNT(*) FROM experience WHERE municipality_code = ?',
          <Object?>[ibgeCode],
        )) ??
        0;
    final int stamp = Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COUNT(*) FROM unlocked_stamp WHERE stamp_id = ?',
          <Object?>[RewardEngine.municipalityStampId(ibgeCode)],
        )) ??
        0;
    return MunicipalityDetail(
      municipality: Municipality.fromMap(rows.first),
      dishes: dishes,
      festivities: festivities.map(Festivity.fromMap).toList(),
      establishments: establishments.map(Establishment.fromMap).toList(),
      citations: citations.map(_citation).toList(),
      experienceCount: experiences,
      stampUnlocked: stamp > 0,
      favourite: await _isFavourite('municipality', '$ibgeCode'),
    );
  }

  Future<List<Festivity>> festivities({String query = ''}) async {
    final String normalised = normaliseForSearch(query);
    final List<Map<String, Object?>> rows = await _db.query(
      'festivity',
      where: normalised.isEmpty
          ? "content_status = 'published'"
          : "content_status = 'published' AND name_search LIKE ?",
      whereArgs: normalised.isEmpty ? null : <Object?>['%$normalised%'],
      orderBy: 'name_search',
    );
    return rows.map(Festivity.fromMap).toList();
  }

  Future<FestivityDetail?> festivity(String id) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'festivity',
      where: "id = ? AND content_status = 'published'",
      whereArgs: <Object?>[id],
    );
    if (rows.isEmpty) {
      return null;
    }
    final List<Map<String, Object?>> municipalities = await _db.rawQuery(
      'SELECT m.* FROM municipality m JOIN festivity_municipality fm ON fm.municipality_code = m.ibge_code '
      'WHERE fm.festivity_id = ? ORDER BY m.name_search',
      <Object?>[id],
    );
    final List<DishListItem> dishes = await _dishItems(
      "WHERE d.content_status = 'published' AND EXISTS (SELECT 1 FROM dish_festivity df "
      'WHERE df.dish_id = d.id AND df.festivity_id = ?)',
      <Object?>[id],
    );
    final List<Map<String, Object?>> citations = await _db.rawQuery(
      'SELECT r.*, fr.locator FROM festivity_reference fr '
      'JOIN bibliographic_reference r ON r.id = fr.reference_id '
      'WHERE fr.festivity_id = ? ORDER BY r.authors',
      <Object?>[id],
    );
    return FestivityDetail(
      festivity: Festivity.fromMap(rows.first),
      municipalities: municipalities.map(Municipality.fromMap).toList(),
      dishes: dishes,
      citations: citations.map(_citation).toList(),
    );
  }

  Future<List<Establishment>> establishments({String query = ''}) async {
    final String normalised = normaliseForSearch(query);
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      'SELECT e.*, m.name AS municipality_name FROM establishment e '
      'JOIN municipality m ON m.ibge_code = e.municipality_code '
      'WHERE e.is_demo = 0 ${normalised.isEmpty ? '' : 'AND e.name_search LIKE ?'} '
      'ORDER BY e.name_search',
      normalised.isEmpty ? <Object?>[] : <Object?>['%$normalised%'],
    );
    return rows.map(Establishment.fromMap).toList();
  }

  Future<List<BibliographicReference>> references() async {
    final List<Map<String, Object?>> rows =
        await _db.query('bibliographic_reference', orderBy: 'authors, year');
    return rows.map(BibliographicReference.fromMap).toList();
  }

  /// Dish of the day and municipality of the day for the home screen,
  /// chosen by the date so that they change daily without randomness.
  Future<(DishListItem?, Municipality?)> featured(DateTime day) async {
    final int seed = DateTime(day.year, day.month, day.day).difference(DateTime(2026)).inDays.abs();
    final List<DishListItem> all = await dishes();
    final List<Map<String, Object?>> withContent = await _db.query(
      'municipality',
      where: "content_status = 'published'",
      orderBy: 'name_search',
    );
    return (
      all.isEmpty ? null : all[seed % all.length],
      withContent.isEmpty ? null : Municipality.fromMap(withContent[seed % withContent.length]),
    );
  }

  /// Facts the rewards engine needs about the published catalogue.
  Future<CatalogueFacts> facts() async {
    return loadFacts(_db);
  }

  static Future<CatalogueFacts> loadFacts(DatabaseExecutor db) async {
    final List<Map<String, Object?>> dishes =
        await db.query('dish', columns: <String>['id'], where: "content_status = 'published'");
    final Set<String> published = dishes.map((Map<String, Object?> r) => r['id']! as String).toSet();

    final Map<String, Set<String>> byCategory = <String, Set<String>>{};
    for (final Map<String, Object?> r in await db.query('dish_category')) {
      final String dish = r['dish_id']! as String;
      if (published.contains(dish)) {
        byCategory.putIfAbsent(r['category_id']! as String, () => <String>{}).add(dish);
      }
    }
    final Map<String, Set<String>> byIngredient = <String, Set<String>>{};
    for (final Map<String, Object?> r in await db.query('dish_ingredient')) {
      final String dish = r['dish_id']! as String;
      if (published.contains(dish)) {
        byIngredient.putIfAbsent(r['ingredient_search']! as String, () => <String>{}).add(dish);
      }
    }
    final List<Map<String, Object?>> meta = await db.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: <Object?>['collection:colecao-inicial'],
    );
    final Set<String> initial = meta.isEmpty
        ? published
        : (meta.first['value']! as String).split(',').where((String s) => s.isNotEmpty).toSet();
    return CatalogueFacts(
      publishedDishes: published,
      dishesByCategory: byCategory,
      dishesByIngredient: byIngredient,
      collections: <String, Set<String>>{'colecao-inicial': initial},
    );
  }

  Future<bool> _isFavourite(String type, String id) async {
    final int count = Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COUNT(*) FROM favourite WHERE entity_type = ? AND entity_id = ?',
          <Object?>[type, id],
        )) ??
        0;
    return count > 0;
  }

  static Citation _citation(Map<String, Object?> row) {
    return Citation(
      reference: BibliographicReference.fromMap(row),
      locator: row['locator'] as String?,
    );
  }
}
