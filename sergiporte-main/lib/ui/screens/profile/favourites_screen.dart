import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../data/models/user_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/common.dart';

/// Favourite dishes and municipalities.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<List<FavouriteItem>>>(
      create: (BuildContext context) => LoadViewModel<List<FavouriteItem>>(
        () => context.services.favourites.list(),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<List<FavouriteItem>>>(
        builder: (BuildContext context, LoadViewModel<List<FavouriteItem>> model, Widget? child) {
          return Scaffold(
            appBar: AppBar(title: const Text('Favoritos')),
            body: LoadStateView<List<FavouriteItem>>(
              model: model,
              builder: (BuildContext context, List<FavouriteItem> items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.favorite_border,
                    title: 'Nenhum favorito ainda',
                    message: 'Toque no coração na página de um prato ou de um município para guardá-lo aqui.',
                  );
                }
                final List<FavouriteItem> dishes = items.where((FavouriteItem i) => i.type == 'dish').toList();
                final List<FavouriteItem> places =
                    items.where((FavouriteItem i) => i.type == 'municipality').toList();
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: <Widget>[
                    if (dishes.isNotEmpty) ...<Widget>[
                      const SectionHeader('Sabores'),
                      for (final FavouriteItem item in dishes)
                        ListTile(
                          leading: const Icon(Icons.restaurant),
                          title: Text(item.name),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => AppRoutes.dish(context, item.id),
                        ),
                    ],
                    if (places.isNotEmpty) ...<Widget>[
                      const SectionHeader('Municípios'),
                      for (final FavouriteItem item in places)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(item.name),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => AppRoutes.municipality(context, int.parse(item.id)),
                        ),
                    ],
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
