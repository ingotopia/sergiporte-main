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

/// Municipality page (master brief, section 6.6): official identification,
/// verified content when there is some and an honest "in preparation"
/// message otherwise, the dishes and festivities the sources link to it,
/// and the explorer's progress there.
class MunicipalityScreen extends StatelessWidget {
  const MunicipalityScreen({super.key, required this.ibgeCode});

  final int ibgeCode;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<MunicipalityDetail?>>(
      create: (BuildContext context) => LoadViewModel<MunicipalityDetail?>(
        () => context.services.catalogue.municipality(ibgeCode),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<MunicipalityDetail?>>(
        builder: (BuildContext context, LoadViewModel<MunicipalityDetail?> model, Widget? child) {
          final MunicipalityDetail? detail = model.data;
          return Scaffold(
            appBar: AppBar(
              title: Text(detail?.municipality.name ?? 'Município'),
              actions: <Widget>[
                if (detail != null)
                  IconButton(
                    tooltip: detail.favourite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
                    icon: Icon(detail.favourite ? Icons.favorite : Icons.favorite_border),
                    color: AppColours.red,
                    onPressed: () => context.services.favourites.toggle('municipality', '$ibgeCode'),
                  ),
              ],
            ),
            body: LoadStateView<MunicipalityDetail?>(
              model: model,
              missingMessage: 'Município não encontrado.',
              builder: (BuildContext context, MunicipalityDetail? data) => _MunicipalityBody(detail: data!),
            ),
            bottomNavigationBar: detail == null
                ? null
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: FilledButton.icon(
                        onPressed: () => AppRoutes.newExperience(context, municipalityCode: ibgeCode),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: const Text('Registrar experiência aqui'),
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _MunicipalityBody extends StatelessWidget {
  const _MunicipalityBody({required this.detail});

  final MunicipalityDetail detail;

  @override
  Widget build(BuildContext context) {
    final Municipality m = detail.municipality;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        Container(
          color: AppColours.red,
          child: Stack(
            children: <Widget>[
              const Positioned(
                top: 0,
                right: 0,
                width: 130,
                height: 130,
                child: MosaicPattern(seed: 41, columns: 5, rows: 5),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 80),
                      child: Text(m.name, style: AppTypography.display(32, colour: AppColours.cream)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Código IBGE ${m.ibgeCode}',
                      style: AppTypography.text(13, weight: 650, colour: AppColours.cream),
                    ),
                    if (m.microregion != null)
                      Text(
                        'Microrregião: ${m.microregion!}',
                        style: AppTypography.text(13, colour: AppColours.cream),
                      ),
                    if (m.mesoregion != null)
                      Text(
                        'Mesorregião: ${m.mesoregion!}',
                        style: AppTypography.text(13, colour: AppColours.cream),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      detail.experienceCount == 0
                          ? 'Você ainda não registrou experiências aqui.'
                          : 'Você registrou ${detail.experienceCount} '
                              '${detail.experienceCount == 1 ? 'experiência' : 'experiências'} aqui'
                              '${detail.stampUnlocked ? ' e tem o carimbo municipal' : ''}.',
                      style: AppTypography.text(14, weight: 650, colour: AppColours.cream),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (m.hasContent) ...<Widget>[
          if (m.summary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(m.summary!, style: Theme.of(context).textTheme.bodyLarge),
            ),
          if (m.history != null) InfoBlock(title: 'História', text: m.history!),
          if (m.culture != null) InfoBlock(title: 'Cultura e tradições', text: m.culture!),
          if (m.gastronomy != null) InfoBlock(title: 'Gastronomia', text: m.gastronomy!),
        ] else
          NoticeBox(
            icon: Icons.hourglass_empty,
            text: 'O conteúdo cultural de ${m.name} está em preparação. Só publicamos textos '
                'apoiados em fontes verificáveis; por enquanto, mostramos os dados oficiais do IBGE'
                '${detail.dishes.isNotEmpty || detail.festivities.isNotEmpty ? ' e o que as fontes já registram' : ''}.',
          ),
        if (detail.dishes.isNotEmpty) ...<Widget>[
          const SectionHeader('Pratos registrados pelas fontes'),
          for (final DishListItem dish in detail.dishes)
            DishCard(dish: dish, onTap: () => AppRoutes.dish(context, dish.id)),
        ],
        if (detail.festivities.isNotEmpty) ...<Widget>[
          const SectionHeader('Festividades'),
          for (final Festivity f in detail.festivities)
            ListTile(
              leading: const Icon(Icons.celebration_outlined),
              title: Text(f.name),
              subtitle: f.period == null ? null : Text(f.period!),
              onTap: () => AppRoutes.festivity(context, f.id),
            ),
        ],
        if (detail.establishments.isNotEmpty) ...<Widget>[
          const SectionHeader('Estabelecimentos verificados'),
          for (final Establishment e in detail.establishments)
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: Text(e.name),
              subtitle: Text('${e.kindLabel} · verificado em ${e.verifiedOn}'),
            ),
        ],
        ReferenceList(
          citations: detail.citations,
          onOpen: (String address) => AppRoutes.openLink(context, address),
        ),
      ],
    );
  }
}
