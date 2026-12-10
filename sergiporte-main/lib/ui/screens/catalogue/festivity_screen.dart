import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/catalogue_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/catalogue_widgets.dart';
import '../../widgets/common.dart';

/// A festivity of the section Tradições e festividades: where and when it
/// happens according to the sources, and the dishes they associate with it.
class FestivityScreen extends StatelessWidget {
  const FestivityScreen({super.key, required this.festivityId});

  final String festivityId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<FestivityDetail?>>(
      create: (BuildContext context) => LoadViewModel<FestivityDetail?>(
        () => context.services.catalogue.festivity(festivityId),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<FestivityDetail?>>(
        builder: (BuildContext context, LoadViewModel<FestivityDetail?> model, Widget? child) {
          return Scaffold(
            appBar: AppBar(title: Text(model.data?.festivity.name ?? 'Festividade')),
            body: LoadStateView<FestivityDetail?>(
              model: model,
              missingMessage: 'Esta festividade não está publicada.',
              builder: (BuildContext context, FestivityDetail? data) {
                final FestivityDetail detail = data!;
                final Festivity f = detail.festivity;
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: <Widget>[
                    Container(
                      color: AppColours.darkRed,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(f.name, style: AppTypography.display(30, colour: AppColours.cream)),
                          if (f.period != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Text(f.period!, style: AppTypography.text(14, weight: 650, colour: AppColours.cream)),
                          ],
                        ],
                      ),
                    ),
                    if (f.description != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                        child: Text(f.description!, style: Theme.of(context).textTheme.bodyLarge),
                      ),
                    if (detail.municipalities.isNotEmpty) ...<Widget>[
                      const SectionHeader('Onde acontece'),
                      for (final Municipality m in detail.municipalities)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(m.name),
                          onTap: () => AppRoutes.municipality(context, m.ibgeCode),
                        ),
                    ],
                    if (detail.dishes.isNotEmpty) ...<Widget>[
                      const SectionHeader('Sabores associados'),
                      for (final DishListItem dish in detail.dishes)
                        DishCard(dish: dish, onTap: () => AppRoutes.dish(context, dish.id)),
                    ],
                    ReferenceList(
                      citations: detail.citations,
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
