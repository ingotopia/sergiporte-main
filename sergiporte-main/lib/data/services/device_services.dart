import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Notifies view models when user data changes (an experience saved, a
/// favourite toggled, data deleted), so every screen shows the same state
/// without a global mutable store.
class UserDataChanges extends ChangeNotifier {
  void markChanged() => notifyListeners();
}

/// Copies picked photos into the app's documents folder and resolves the
/// relative paths stored in the database (business rules BR-13 and BR-16).
class PhotoStorageService {
  PhotoStorageService({Future<Directory> Function()? documentsDirectory})
      : _documentsDirectory = documentsDirectory ?? getApplicationDocumentsDirectory;

  static const String folder = 'photos';

  final Future<Directory> Function() _documentsDirectory;
  String? _root;

  /// Finds the documents folder once, at start-up.
  Future<void> initialise() async {
    _root = (await _documentsDirectory()).path;
  }

  String get _rootPath {
    final String? root = _root;
    if (root == null) {
      throw StateError('PhotoStorageService.initialise() was not called.');
    }
    return root;
  }

  /// Copies the picked file and returns its path relative to the documents
  /// folder.
  Future<String> importPhoto(String sourcePath) async {
    final Directory directory = Directory(p.join(_rootPath, folder));
    await directory.create(recursive: true);
    final String extension = p.extension(sourcePath).toLowerCase();
    final String name =
        'experiencia_${DateTime.now().microsecondsSinceEpoch}${extension.isEmpty ? '.jpg' : extension}';
    await File(sourcePath).copy(p.join(directory.path, name));
    return p.join(folder, name);
  }

  /// The file behind a stored relative path.
  File fileFor(String relativePath) => File(p.join(_rootPath, relativePath));

  Future<void> delete(String relativePath) async {
    final File file = fileFor(relativePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Deletes every stored photo ("Apagar meus dados").
  Future<void> deleteAll() async {
    final Directory directory = Directory(p.join(_rootPath, folder));
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }
}

/// Where a photo comes from.
enum PhotoSource { camera, gallery }

/// Picks a photo with the system camera or gallery. Permissions are asked by
/// the system only at this moment (business rule BR-29).
class PhotoPicker {
  PhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Path of the picked image, or null when the user cancels.
  Future<String?> pick(PhotoSource source) async {
    final XFile? file = await _picker.pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    return file?.path;
  }
}

/// Opens a reference's DOI or address in the browser.
class ExternalLinks {
  const ExternalLinks();

  Future<bool> open(String address) async {
    final Uri? uri = Uri.tryParse(address);
    if (uri == null) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  }
}
