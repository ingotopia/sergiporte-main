import 'package:flutter/foundation.dart';

import '../../data/services/device_services.dart';

/// View model for a screen that shows one piece of data loaded from a
/// repository: it exposes loading, data and error states and reloads when
/// user data changes elsewhere (an experience saved, a favourite toggled).
class LoadViewModel<T> extends ChangeNotifier {
  LoadViewModel(this._loader, {UserDataChanges? changes}) : _changes = changes {
    _changes?.addListener(reload);
    reload();
  }

  final Future<T> Function() _loader;
  final UserDataChanges? _changes;

  T? _data;
  Object? _error;
  bool _loading = true;
  bool _disposed = false;

  T? get data => _data;
  Object? get error => _error;

  /// True only for the first load; later reloads keep showing the old data.
  bool get loading => _loading && _data == null;

  Future<void> reload() async {
    _loading = true;
    try {
      final T value = await _loader();
      _data = value;
      _error = null;
    } catch (error) {
      _error = error;
    } finally {
      _loading = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _changes?.removeListener(reload);
    super.dispose();
  }
}
