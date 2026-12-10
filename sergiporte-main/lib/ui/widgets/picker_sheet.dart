import 'package:flutter/material.dart';

import '../../core/theme/app_colours.dart';
import '../../domain/search/normalise.dart';

/// One choice of a [showPickerSheet] list.
class PickerOption<T> {
  const PickerOption({required this.value, required this.label, this.subtitle});

  final T value;
  final String label;
  final String? subtitle;
}

/// Opens a searchable list in a bottom sheet and returns the chosen value,
/// or null when the sheet is dismissed. The search ignores accents, like the
/// rest of the app.
Future<T?> showPickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<PickerOption<T>> options,
  String searchHint = 'Buscar',
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColours.warmWhite,
    builder: (BuildContext context) => _PickerSheet<T>(title: title, options: options, searchHint: searchHint),
  );
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({required this.title, required this.options, required this.searchHint});

  final String title;
  final List<PickerOption<T>> options;
  final String searchHint;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String query = normaliseForSearch(_query);
    final List<PickerOption<T>> visible = query.isEmpty
        ? widget.options
        : widget.options
            .where((PickerOption<T> o) => normaliseForSearch(o.label).contains(query))
            .toList();
    final double height = MediaQuery.sizeOf(context).height * 0.75;
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: false,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (String value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? const Center(child: Text('Nada encontrado.'))
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (BuildContext context, int index) {
                        final PickerOption<T> option = visible[index];
                        return ListTile(
                          title: Text(option.label),
                          subtitle: option.subtitle == null ? null : Text(option.subtitle!),
                          onTap: () => Navigator.of(context).pop(option.value),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
