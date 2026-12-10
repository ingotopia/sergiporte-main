import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../data/models/catalogue_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/catalogue_widgets.dart';
import '../../widgets/common.dart';

/// Every source used by the guide, classified (master brief, section 16).
class ReferencesScreen extends StatelessWidget {
  const ReferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<List<BibliographicReference>>>(
      create: (BuildContext context) =>
          LoadViewModel<List<BibliographicReference>>(() => context.services.catalogue.references()),
      child: Consumer<LoadViewModel<List<BibliographicReference>>>(
        builder: (BuildContext context, LoadViewModel<List<BibliographicReference>> model, Widget? child) {
          return Scaffold(
            appBar: AppBar(title: const Text('Referências')),
            body: LoadStateView<List<BibliographicReference>>(
              model: model,
              builder: (BuildContext context, List<BibliographicReference> references) {
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text(
                        'Cada prato, município e festividade do guia indica as fontes que sustentam '
                        'o que é dito. Toque em uma referência para abri-la no navegador.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColours.muted),
                      ),
                    ),
                    const SectionHeader('Fontes'),
                    for (final BibliographicReference reference in references)
                      ReferenceTile(
                        reference: reference,
                        onOpen: (String address) => AppRoutes.openLink(context, address),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
