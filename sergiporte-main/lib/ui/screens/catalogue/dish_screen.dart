import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/catalogue_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/catalogue_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/mosaic_pattern.dart';

/// Dish page (master brief, section 6.5): what the sources say about the
/// dish, where it is found, its festivities and references, the explorer's
/// discovery state and the actions favourite and record an experience.
class DishScreen extends StatelessWidget {
  const DishScreen({super.key, required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<DishDetail?>>(
      create: (BuildContext context) => LoadViewModel<DishDetail?>(
        () => context.services.catalogue.dish(dishId),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<DishDetail?>>(
        builder: (BuildContext context, LoadViewModel<DishDetail?> model, Widget? child) {
          final DishDetail? detail = model.data;
          return Scaffold(
            appBar: AppBar(
              title: Text(detail?.dish.name ?? 'Prato'),
              actions: <Widget>[
                if (detail != null)
                  IconButton(
                    tooltip: detail.favourite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                    icon: Icon(detail.favourite ? Icons.favorite : Icons.favorite_border),
                    color: AppColours.red,
                    onPressed: () => context.services.favourites.toggle('dish', dishId),
                  ),
              ],
            ),
            body: LoadStateView<DishDetail?>(
              model: model,
              missingMessage: 'Este prato não está publicado no catálogo.',
              builder: (BuildContext context, DishDetail? data) => _DishBody(detail: data!),
            ),
            bottomNavigationBar: detail == null
                ? null
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: FilledButton.icon(
                        onPressed: () => AppRoutes.newExperience(context, dishId: dishId),
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('Registrar experiência'),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _DishBody extends StatelessWidget {
  const _DishBody({required this.detail});

  final DishDetail detail;

  @override
  Widget build(BuildContext context) {
    final Dish dish = detail.dish;
    final TextTheme theme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        _DishHeader(detail: detail),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Text(dish.summary, style: theme.bodyLarge),
        ),
        if (dish.history != null) InfoBlock(title: 'História e contexto cultural', text: dish.history!),
        if (detail.ingredients.isNotEmpty) ...<Widget>[
          const SectionHeader('Ingredientes citados nas fontes'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[for (final String i in detail.ingredients) TagLabel(i)],
            ),
          ),
        ],
        if (dish.preparation != null) InfoBlock(title: 'Modo de preparo documentado', text: dish.preparation!),
        if (dish.allergenNote != null)
          NoticeBox(
            icon: Icons.warning_amber_outlined,
            colour: AppColours.warning,
            text: '${dish.allergenNote!} As receitas variam de acordo com quem prepara e com o '
                'estabelecimento; confirme os ingredientes antes de consumir.',
          ),
        if (detail.municipalities.isNotEmpty) ...<Widget>[
          const SectionHeader('Onde as fontes registram'),
          for (final DishMunicipalityLink link in detail.municipalities)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(link.name),
              subtitle: Text(<String>[
                if (link.note != null) link.note!,
                'Fonte: ${link.reference.authors.split(';').first.trim()} (${link.reference.year ?? 's.d.'})',
              ].join('\n')),
              isThreeLine: link.note != null,
              onTap: () => AppRoutes.municipality(context, link.ibgeCode),
            ),
        ],
        if (detail.festivities.isNotEmpty) ...<Widget>[
          const SectionHeader('Festividades relacionadas'),
          for (final FestivityLink link in detail.festivities)
            ListTile(
              leading: const Icon(Icons.celebration_outlined),
              title: Text(link.name),
              onTap: () => AppRoutes.festivity(context, link.id),
            ),
        ],
        if (detail.establishments.isNotEmpty) ...<Widget>[
          const SectionHeader('Onde encontrar (verificado)'),
          for (final Establishment e in detail.establishments)
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(e.name),
              subtitle: Text('${e.kindLabel} · ${e.municipalityName ?? ''} · verificado em ${e.verifiedOn}'),
            ),
        ],
        if (dish.imageCredit != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(
              'Foto: ${dish.imageCredit!}${dish.imageLicence == null ? '' : ' (${dish.imageLicence!})'}',
              style: theme.bodySmall?.copyWith(color: AppColours.muted),
            ),
          ),
        ReferenceList(
          citations: detail.citations,
          onOpen: (String address) => AppRoutes.openLink(context, address),
        ),
      ],
    );
  }
}

/// Name, regional scope, categories and discovery state on a red band. The
/// app ships no dish photos without a licence, so the band carries the
/// mosaic instead of an image.
class _DishHeader extends StatelessWidget {
  const _DishHeader({required this.detail});

  final DishDetail detail;

  @override
  Widget build(BuildContext context) {
    final Dish dish = detail.dish;
    return Container(
      color: AppColours.red,
      child: Stack(
        children: <Widget>[
          const Positioned(
            top: 0,
            right: 0,
            width: 150,
            height: 150,
            child: ExcludeSemantics(child: MosaicPattern(seed: 23, columns: 5, rows: 5)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 96),
                  child: Text(dish.name, style: AppTypography.display(34, colour: AppColours.cream)),
                ),
                const SizedBox(height: 10),
                Text(
                  Dish.scopeLabel(dish.regionalScope),
                  style: AppTypography.text(13, weight: 600, colour: AppColours.cream),
                ),
                if (detail.categories.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[for (final FoodCategory c in detail.categories) TagLabel(c.name)],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Icon(
                      detail.tried ? Icons.verified : Icons.radio_button_unchecked,
                      color: detail.tried ? AppColours.yellow : AppColours.cream,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        detail.tried
                            ? 'Você já registrou este prato'
                                '${detail.experienceCount > 1 ? ' ${detail.experienceCount} vezes' : ''}.'
                            : 'Você ainda não registrou este prato.',
                        style: AppTypography.text(14, weight: 650, colour: AppColours.cream),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
