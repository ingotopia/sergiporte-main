import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/catalogue_models.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../data/services/device_services.dart';

/// State of the Explorar section: one search box for the four lists, the
/// filters of the Sabores list and the results.
class ExploreViewModel extends ChangeNotifier {
  ExploreViewModel(this._catalogue, this._changes) {
    _changes.addListener(_reload);
    _reload();
  }

  final CatalogueRepository _catalogue;
  final UserDataChanges _changes;
  Timer? _debounce;
  bool _disposed = false;
  int _generation = 0;

  String _query = '';
  final Set<String> _categoryIds = <String>{};
  int? _municipalityCode;
  String? _municipalityName;
  bool _onlyTried = false;
  bool _onlyFavourites = false;

  bool loading = true;
  List<FoodCategory> categories = const <FoodCategory>[];
  List<DishListItem> dishes = const <DishListItem>[];
  List<MunicipalityListItem> municipalities = const <MunicipalityListItem>[];
  List<Festivity> festivities = const <Festivity>[];
  List<Establishment> establishments = const <Establishment>[];

  String get query => _query;
  Set<String> get categoryIds => Set<String>.unmodifiable(_categoryIds);
  int? get municipalityCode => _municipalityCode;
  String? get municipalityName => _municipalityName;
  bool get onlyTried => _onlyTried;
  bool get onlyFavourites => _onlyFavourites;

  bool get hasDishFilters =>
      _categoryIds.isNotEmpty || _municipalityCode != null || _onlyTried || _onlyFavourites;

  /// Searches after a short pause in typing.
  void setQuery(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _reload);
  }

  void toggleCategory(String id) {
    if (!_categoryIds.remove(id)) {
      _categoryIds.add(id);
    }
    _reload();
  }

  void setMunicipality(int? code, String? name) {
    _municipalityCode = code;
    _municipalityName = code == null ? null : name;
    _reload();
  }

  void toggleTried() {
    _onlyTried = !_onlyTried;
    _reload();
  }

  void toggleFavourites() {
    _onlyFavourites = !_onlyFavourites;
    _reload();
  }

  void clearFilters() {
    _categoryIds.clear();
    _municipalityCode = null;
    _municipalityName = null;
    _onlyTried = false;
    _onlyFavourites = false;
    _reload();
  }

  Future<void> _reload() async {
    final int generation = ++_generation;
    final DishFilter filter = DishFilter(
      query: _query,
      categoryIds: Set<String>.of(_categoryIds),
      municipalityCode: _municipalityCode,
      onlyTried: _onlyTried,
      onlyFavourites: _onlyFavourites,
    );
    final List<FoodCategory> newCategories = await _catalogue.categories();
    final List<DishListItem> newDishes = await _catalogue.dishes(filter);
    final List<MunicipalityListItem> newMunicipalities = await _catalogue.municipalities(query: _query);
    final List<Festivity> newFestivities = await _catalogue.festivities(query: _query);
    final List<Establishment> newEstablishments = await _catalogue.establishments(query: _query);
    // A newer search started meanwhile: drop these results.
    if (_disposed || generation != _generation) {
      return;
    }
    categories = newCategories;
    dishes = newDishes;
    municipalities = newMunicipalities;
    festivities = newFestivities;
    establishments = newEstablishments;
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _changes.removeListener(_reload);
    super.dispose();
  }
}
