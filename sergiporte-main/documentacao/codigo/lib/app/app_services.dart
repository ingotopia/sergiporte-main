import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../data/repositories/catalogue_repository.dart';
import '../data/repositories/experience_repository.dart';
import '../data/repositories/user_repositories.dart';
import '../data/services/database_service.dart';
import '../data/services/device_services.dart';
import '../data/services/seed_importer.dart';

/// The object graph, built once at start-up by [AppServices.open] and handed
/// to the screens through `Provider` (docs/architecture.md).
class AppServices {
  AppServices({
    required this.database,
    required this.catalogue,
    required this.experiences,
    required this.passport,
    required this.favourites,
    required this.profile,
    required this.userData,
    required this.photos,
    required this.picker,
    required this.links,
    required this.changes,
  });

  final Database database;
  final CatalogueRepository catalogue;
  final ExperienceRepository experiences;
  final PassportRepository passport;
  final FavouritesRepository favourites;
  final ProfileRepository profile;
  final UserDataRepository userData;
  final PhotoStorageService photos;
  final PhotoPicker picker;
  final ExternalLinks links;
  final UserDataChanges changes;

  /// Opens the database, runs migrations and imports the catalogue when its
  /// version changed. The parameters exist for tests.
  static Future<AppServices> open({
    DatabaseFactory? databaseFactory,
    String? databasePath,
    AssetTextLoader? loadAsset,
    Future<Directory> Function()? documentsDirectory,
    PhotoPicker? picker,
  }) async {
    final Database db =
        await DatabaseService(factory: databaseFactory, path: databasePath).open();
    await SeedImporter(load: loadAsset ?? rootBundle.loadString).importIfNeeded(db);
    final PhotoStorageService photos =
        PhotoStorageService(documentsDirectory: documentsDirectory);
    await photos.initialise();
    final UserDataChanges changes = UserDataChanges();
    return AppServices(
      database: db,
      catalogue: CatalogueRepository(db),
      experiences: ExperienceRepository(db, photos, changes),
      passport: PassportRepository(db),
      favourites: FavouritesRepository(db, changes),
      profile: ProfileRepository(db, changes),
      userData: UserDataRepository(db, photos, changes),
      photos: photos,
      picker: picker ?? PhotoPicker(),
      links: const ExternalLinks(),
      changes: changes,
    );
  }
}

/// Holds the services once start-up has finished. It exists before them so
/// that the splash can be shown while they are being opened.
class AppServicesHolder {
  AppServices? _services;

  bool get isReady => _services != null;

  AppServices get services {
    final AppServices? value = _services;
    if (value == null) {
      throw StateError('The app services are not ready yet.');
    }
    return value;
  }

  set services(AppServices value) => _services = value;
}
