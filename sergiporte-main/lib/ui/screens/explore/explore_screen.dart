import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../data/models/catalogue_models.dart';
import '../../viewmodels/explore_view_model.dart';
import '../../widgets/catalogue_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/picker_sheet.dart';
import '../../widgets/sergiporte_loader.dart';

/// Explorar (master brief, section 6.3): Sabores, Municípios,
/// Estabelecimentos and Tradições e festividades, with one search box that
/// ignores case and accents.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.sectionRequests});

  /// Lets the home screen open a given section (0 to 3).
  final ValueListenable<int> sectionRequests;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ExploreViewModel>(
      create: (BuildContext context) =>
          ExploreViewModel(context.services.catalogue, context.services.changes),
      child: _ExploreView(sectionRequests: sectionRequests),
    );
  }
}

class _ExploreView extends StatefulWidget {
  const _ExploreView({required this.sectionRequests});

  final ValueListenable<int> sectionRequests;

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.sectionRequests.addListener(_openRequestedSection);
  }

  void _openRequestedSection() {
    _tabs.animateTo(widget.sectionRequests.value.clamp(0, 3));
  }

  @override
  void dispose() {
    widget.sectionRequests.removeListener(_openRequestedSection);
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ExploreViewModel model = context.watch<ExploreViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorar'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Buscar pratos, ingredientes, municípios...',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: model.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar busca',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _search.clear();
                              model.setQuery('');
                            },
                          ),
                  ),
                  onChanged: model.setQuery,
                ),
              ),
              TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: const <Widget>[
                  Tab(text: 'Sabores'),
                  Tab(text: 'Municípios'),
                  Tab(text: 'Estabelecimentos'),
                  Tab(text: 'Tradições'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: model.loading
          ? const Center(child: SergiporteLoader(size: 56))
          : TabBarView(
              controller: _tabs,
              children: <Widget>[
                _DishesTab(model: model),
                _MunicipalitiesTab(model: model),
                _EstablishmentsTab(model: model),
                _FestivitiesTab(model: model),
              ],
            ),
    );
  }
}

class _DishesTab extends StatelessWidget {
  const _DishesTab({required this.model});

  final ExploreViewModel model;

  Future<void> _pickMunicipality(BuildContext context) async {
    final List<MunicipalityListItem> items = await context.services.catalogue.municipalities();
    if (!context.mounted) {
      return;
    }
    final int? code = await showPickerSheet<int>(
      context: context,
      title: 'Filtrar por município',
      options: <PickerOption<int>>[
        for (final MunicipalityListItem item in items)
          if (item.dishCount > 0)
            PickerOption<int>(
              value: item.municipality.ibgeCode,
              label: item.municipality.name,
              subtitle: item.dishCount == 1 ? '1 prato' : '${item.dishCount} pratos',
            ),
      ],
    );
    if (code == null) {
      return;
    }
    final MunicipalityListItem chosen =
        items.firstWhere((MunicipalityListItem i) => i.municipality.ibgeCode == code);
    model.setMunicipality(code, chosen.municipality.name);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: <Widget>[
              FilterChip(
                label: const Text('Provados'),
                selected: model.onlyTried,
                onSelected: (_) => model.toggleTried(),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Favoritos'),
                selected: model.onlyFavourites,
                onSelected: (_) => model.toggleFavourites(),
              ),
              const SizedBox(width: 8),
              InputChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(model.municipalityName ?? 'Município'),
                selected: model.municipalityCode != null,
                onPressed: () => _pickMunicipality(context),
                onDeleted: model.municipalityCode == null ? null : () => model.setMunicipality(null, null),
                deleteButtonTooltipMessage: 'Remover filtro de município',
              ),
              for (final FoodCategory c in model.categories) ...<Widget>[
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(c.name),
                  selected: model.categoryIds.contains(c.id),
                  onSelected: (_) => model.toggleCategory(c.id),
                ),
              ],
            ],
          ),
        ),
        if (model.hasDishFilters)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextButton(onPressed: model.clearFilters, child: const Text('Limpar filtros')),
            ),
          ),
        if (model.dishes.isEmpty)
          EmptyState(
            icon: Icons.restaurant,
            title: 'Nenhum prato encontrado',
            message: model.query.isEmpty && !model.hasDishFilters
                ? 'O catálogo de sabores ainda está sendo preparado com fontes verificáveis.'
                : 'Tente outra busca ou remova algum filtro.',
          )
        else
          for (final DishListItem dish in model.dishes)
            DishCard(dish: dish, onTap: () => AppRoutes.dish(context, dish.id)),
      ],
    );
  }
}

class _MunicipalitiesTab extends StatelessWidget {
  const _MunicipalitiesTab({required this.model});

  final ExploreViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.municipalities.isEmpty) {
      return const EmptyState(
        icon: Icons.place_outlined,
        title: 'Nenhum município encontrado',
        message: 'Confira a grafia; a busca ignora acentos.',
      );
    }
    final int withContent = model.municipalities.where((MunicipalityListItem i) => i.municipality.hasContent).length;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: model.municipalities.length + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              '${model.municipalities.length} municípios'
              '${withContent > 0 ? ' · $withContent com conteúdo cultural publicado' : ''}. '
              'Nomes e códigos: IBGE.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColours.muted),
            ),
          );
        }
        final MunicipalityListItem item = model.municipalities[index - 1];
        return MunicipalityTile(
          item: item,
          onTap: () => AppRoutes.municipality(context, item.municipality.ibgeCode),
        );
      },
    );
  }
}

class _EstablishmentsTab extends StatelessWidget {
  const _EstablishmentsTab({required this.model});

  final ExploreViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.establishments.isEmpty) {
      return const SingleChildScrollView(
        child: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'Estabelecimentos em preparação',
          message: 'O Sergiporte só mostra restaurantes, mercados, feiras e produtores depois de '
              'verificar endereço e o que é servido, com data e forma da verificação. Nenhum '
              'estabelecimento fictício é exibido.',
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        for (final Establishment e in model.establishments)
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(e.name),
            subtitle: Text('${e.kindLabel} · ${e.municipalityName ?? ''}\nVerificado em ${e.verifiedOn}'),
            isThreeLine: true,
            onTap: () => AppRoutes.municipality(context, e.municipalityCode),
          ),
      ],
    );
  }
}

class _FestivitiesTab extends StatelessWidget {
  const _FestivitiesTab({required this.model});

  final ExploreViewModel model;

  @override
  Widget build(BuildContext context) {
    if (model.festivities.isEmpty) {
      return const EmptyState(
        icon: Icons.celebration_outlined,
        title: 'Nenhuma festividade encontrada',
        message: 'As tradições e festividades entram no guia à medida que são documentadas por fontes verificáveis.',
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        for (final Festivity f in model.festivities)
          ListTile(
            leading: const Icon(Icons.celebration_outlined),
            title: Text(f.name),
            subtitle: f.period == null ? null : Text(f.period!),
            onTap: () => AppRoutes.festivity(context, f.id),
          ),
      ],
    );
  }
}
