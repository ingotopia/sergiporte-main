import 'package:flutter/foundation.dart';

import '../../app/app_services.dart';
import '../../data/models/catalogue_models.dart';
import '../../data/models/user_models.dart';
import '../../data/services/device_services.dart';

/// State and commands of the experience form (master brief, section 6.9).
///
/// A picked photo is copied into the app's folder at once (business rule
/// BR-13); copies that end up unused, because the user cancels or picks
/// another photo, are deleted when the form closes.
class ExperienceFormViewModel extends ChangeNotifier {
  ExperienceFormViewModel(
    this._services, {
    int? experienceId,
    this.dishId,
    this.municipalityCode,
  }) : _experienceId = experienceId {
    _load();
  }

  final AppServices _services;
  final int? _experienceId;
  final Set<String> _copiedPhotos = <String>{};
  String? _savedPhoto;
  bool _disposed = false;

  bool loading = true;
  bool saving = false;
  String? message;

  String? dishId;
  int? municipalityCode;
  DateTime occurredAt = DateTime.now();
  String? photoPath;
  int? rating;
  String note = '';

  List<DishListItem> dishes = const <DishListItem>[];
  List<MunicipalityListItem> municipalities = const <MunicipalityListItem>[];

  bool get isEditing => _experienceId != null;

  String? get dishName {
    for (final DishListItem d in dishes) {
      if (d.id == dishId) {
        return d.name;
      }
    }
    return null;
  }

  String? get municipalityName {
    for (final MunicipalityListItem m in municipalities) {
      if (m.municipality.ibgeCode == municipalityCode) {
        return m.municipality.name;
      }
    }
    return null;
  }

  Future<void> _load() async {
    dishes = await _services.catalogue.dishes();
    municipalities = await _services.catalogue.municipalities();
    final int? id = _experienceId;
    if (id != null) {
      final Experience? experience = await _services.experiences.find(id);
      if (experience != null) {
        dishId = experience.dishId;
        municipalityCode = experience.municipalityCode;
        occurredAt = experience.occurredAt;
        photoPath = experience.photoPath;
        _savedPhoto = experience.photoPath;
        rating = experience.rating;
        note = experience.note ?? '';
      } else {
        message = 'Esta experiência não existe mais.';
      }
    }
    loading = false;
    _notify();
  }

  void setDish(String? id) {
    dishId = id;
    message = null;
    _notify();
  }

  void setMunicipality(int? code) {
    municipalityCode = code;
    message = null;
    _notify();
  }

  void setDate(DateTime date) {
    occurredAt = DateTime(date.year, date.month, date.day, occurredAt.hour, occurredAt.minute);
    _notify();
  }

  void setTime(int hour, int minute) {
    occurredAt = DateTime(occurredAt.year, occurredAt.month, occurredAt.day, hour, minute);
    _notify();
  }

  /// Tapping the current rating again clears it (the rating is optional).
  void setRating(int value) {
    rating = rating == value ? null : value;
    _notify();
  }

  void setNote(String value) {
    note = value;
  }

  /// Opens the camera or the gallery; cancelling leaves the form unchanged.
  Future<void> pickPhoto(PhotoSource source) async {
    try {
      final String? picked = await _services.picker.pick(source);
      if (picked == null) {
        return;
      }
      final String copy = await _services.photos.importPhoto(picked);
      _copiedPhotos.add(copy);
      photoPath = copy;
      message = null;
    } on Exception {
      message = source == PhotoSource.camera
          ? 'Não foi possível abrir a câmera. Verifique a permissão nas configurações do aparelho.'
          : 'Não foi possível abrir a galeria.';
    }
    _notify();
  }

  void removePhoto() {
    photoPath = null;
    _notify();
  }

  /// Saves the experience; returns null and sets [message] when it cannot.
  Future<SaveResult?> save() async {
    final ExperienceDraft draft = ExperienceDraft(
      id: _experienceId,
      occurredAt: occurredAt,
      dishId: dishId,
      municipalityCode: municipalityCode,
      photoPath: photoPath,
      rating: rating,
      note: note,
    );
    final List<String> problems = draft.problems;
    if (problems.isNotEmpty) {
      message = problems.join(' ');
      _notify();
      return null;
    }
    saving = true;
    _notify();
    try {
      final SaveResult result = await _services.experiences.save(draft);
      _savedPhoto = photoPath;
      return result;
    } catch (_) {
      message = 'Não foi possível salvar. Tente de novo.';
      return null;
    } finally {
      saving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    // Photos copied in this session and not kept by a saved record.
    for (final String copy in _copiedPhotos) {
      if (copy != _savedPhoto) {
        _services.photos.delete(copy);
      }
    }
    super.dispose();
  }
}
