import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/utils/date_format.dart';
import '../../../data/models/user_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/common.dart';
import '../../widgets/picker_sheet.dart';

/// The food diary: experiences by date, newest first, with a municipality
/// filter (docs/navigation.md).
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  int? _municipalityCode;
  String? _municipalityName;

  Future<void> _pickMunicipality(List<Experience> all) async {
    final Map<int, String> places = <int, String>{
      for (final Experience e in all)
        if (e.municipalityCode != null) e.municipalityCode!: e.municipalityName ?? '',
    };
    final int? code = await showPickerSheet<int>(
      context: context,
      title: 'Filtrar por município',
      options: <PickerOption<int>>[
        for (final MapEntry<int, String> place in places.entries)
          PickerOption<int>(value: place.key, label: place.value),
      ],
    );
    if (code != null && mounted) {
      setState(() {
        _municipalityCode = code;
        _municipalityName = places[code];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<List<Experience>>>(
      create: (BuildContext context) => LoadViewModel<List<Experience>>(
        () => context.services.experiences.list(),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<List<Experience>>>(
        builder: (BuildContext context, LoadViewModel<List<Experience>> model, Widget? child) {
          return Scaffold(
            appBar: AppBar(title: const Text('Diário de experiências')),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => AppRoutes.newExperience(context),
              backgroundColor: AppColours.red,
              foregroundColor: AppColours.warmWhite,
              icon: const Icon(Icons.add),
              label: const Text('Registrar'),
            ),
            body: LoadStateView<List<Experience>>(
              model: model,
              builder: (BuildContext context, List<Experience> all) {
                if (all.isEmpty) {
                  return const EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'Seu diário está vazio',
                    message: 'Registre um prato que você provou ou um município que visitou. '
                        'Cada descoberta vira um carimbo no passaporte.',
                  );
                }
                final int? code = _municipalityCode;
                final List<Experience> shown =
                    code == null ? all : all.where((Experience e) => e.municipalityCode == code).toList();
                return ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Wrap(
                        spacing: 8,
                        children: <Widget>[
                          InputChip(
                            avatar: const Icon(Icons.place_outlined, size: 18),
                            label: Text(_municipalityName ?? 'Todos os municípios'),
                            selected: code != null,
                            onPressed: () => _pickMunicipality(all),
                            onDeleted: code == null
                                ? null
                                : () => setState(() {
                                      _municipalityCode = null;
                                      _municipalityName = null;
                                    }),
                            deleteButtonTooltipMessage: 'Mostrar todos',
                          ),
                        ],
                      ),
                    ),
                    ..._grouped(context, shown),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  List<Widget> _grouped(BuildContext context, List<Experience> experiences) {
    final List<Widget> children = <Widget>[];
    String? currentMonth;
    for (final Experience e in experiences) {
      final String month = DateFormatBr.monthYear(e.occurredAt);
      if (month != currentMonth) {
        children.add(SectionHeader(month));
        currentMonth = month;
      }
      children.add(ListTile(
        leading: Icon(e.photoPath == null ? Icons.restaurant_menu : Icons.photo_outlined),
        title: Text(e.title),
        subtitle: Text(<String>[
          DateFormatBr.short(e.occurredAt),
          if (e.rating != null) '${e.rating} de 5 estrelas',
        ].join(' · ')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => AppRoutes.experience(context, e.id),
      ));
    }
    return children;
  }
}
