import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_services.dart';
import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/catalogue_models.dart';
import '../../../data/models/user_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/catalogue_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/five_stars_symbol.dart';
import '../../widgets/mosaic_pattern.dart';
import '../../widgets/passport_widgets.dart';

/// What the home screen shows.
class HomeData {
  const HomeData({
    required this.passport,
    required this.featuredDish,
    required this.featuredMunicipality,
    required this.dishCount,
    required this.festivityCount,
  });

  final PassportView passport;
  final DishListItem? featuredDish;
  final Municipality? featuredMunicipality;
  final int dishCount;
  final int festivityCount;

  static Future<HomeData> load(AppServices services) async {
    final PassportView passport = await services.passport.load();
    final (DishListItem?, Municipality?) featured = await services.catalogue.featured(DateTime.now());
    final List<Festivity> festivities = await services.catalogue.festivities();
    return HomeData(
      passport: passport,
      featuredDish: featured.$1,
      featuredMunicipality: featured.$2,
      dishCount: passport.publishedDishes,
      festivityCount: festivities.length,
    );
  }
}

/// Início (master brief, section 6.4): an editorial composition with the
/// greeting, the passport summary, a dish and a municipality of the day and
/// shortcuts to the guide and to recording an experience.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenExplore, required this.onOpenPassport});

  final ValueChanged<int> onOpenExplore;
  final VoidCallback onOpenPassport;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<HomeData>>(
      create: (BuildContext context) {
        final AppServices services = context.services;
        return LoadViewModel<HomeData>(() => HomeData.load(services), changes: services.changes);
      },
      child: Consumer<LoadViewModel<HomeData>>(
        builder: (BuildContext context, LoadViewModel<HomeData> model, Widget? child) {
          return Scaffold(
            body: LoadStateView<HomeData>(
              model: model,
              builder: (BuildContext context, HomeData data) => _HomeBody(
                data: data,
                onOpenExplore: onOpenExplore,
                onOpenPassport: onOpenPassport,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.data, required this.onOpenExplore, required this.onOpenPassport});

  final HomeData data;
  final ValueChanged<int> onOpenExplore;
  final VoidCallback onOpenPassport;

  @override
  Widget build(BuildContext context) {
    final PassportView passport = data.passport;
    final TextTheme theme = Theme.of(context).textTheme;
    final DishListItem? dish = data.featuredDish;
    final Municipality? place = data.featuredMunicipality;
    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        Container(
          color: AppColours.red,
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: <Widget>[
                const Positioned(top: 0, right: 0, width: 170, height: 170, child: MosaicPattern()),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Hero(
                        tag: SergiporteHeroTags.symbol,
                        flightShuttleBuilder: symbolFlightShuttle,
                        child: FiveStarsSymbol(size: 56, colour: AppColours.cream),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Olá, ${passport.nickname}!',
                        style: AppTypography.display(32, colour: AppColours.cream),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'SEU PASSAPORTE DE SABORES',
                        style: AppTypography.text(12, weight: 750, colour: AppColours.cream, letterSpacing: 1.4),
                      ),
                      const SizedBox(height: 22),
                      Semantics(
                        button: true,
                        label: 'Abrir passaporte',
                        child: InkWell(
                          onTap: onOpenPassport,
                          child: LevelSummary(xp: passport.xp, level: passport.level, onRed: true),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: CounterTile(
                              value: '${passport.dishesTried}/${passport.publishedDishes}',
                              label: 'pratos provados',
                              onRed: true,
                            ),
                          ),
                          Expanded(
                            child: CounterTile(
                              value: '${passport.municipalitiesVisited}/${passport.municipalityStamps.length}',
                              label: 'municípios',
                              onRed: true,
                            ),
                          ),
                          Expanded(
                            child: CounterTile(
                              value: '${passport.stampsUnlocked}',
                              label: 'carimbos',
                              onRed: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: FilledButton.icon(
            onPressed: () => AppRoutes.newExperience(context),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Registrar experiência'),
          ),
        ),
        if (dish != null) ...<Widget>[
          const SectionHeader('Sabor do dia'),
          DishCard(dish: dish, onTap: () => AppRoutes.dish(context, dish.id)),
        ],
        if (place != null) ...<Widget>[
          const SectionHeader('Município do dia'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InkWell(
              onTap: () => AppRoutes.municipality(context, place.ibgeCode),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColours.warmWhite,
                  border: Border.all(color: AppColours.border.withAlpha(110)),
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(place.name, style: AppTypography.display(22, colour: AppColours.ink)),
                    if (place.summary != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(place.summary!, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
        const SectionHeader('Explore Sergipe'),
        _Shortcut(
          icon: Icons.restaurant,
          title: 'Sabores',
          subtitle: data.dishCount == 1 ? '1 prato com fontes' : '${data.dishCount} pratos com fontes',
          onTap: () => onOpenExplore(0),
        ),
        _Shortcut(
          icon: Icons.place_outlined,
          title: 'Municípios',
          subtitle: 'As maiores cidades de Sergipe',
          onTap: () => onOpenExplore(1),
        ),
        _Shortcut(
          icon: Icons.celebration_outlined,
          title: 'Tradições e festividades',
          subtitle: data.festivityCount == 1 ? '1 festividade' : '${data.festivityCount} festividades',
          onTap: () => onOpenExplore(2),
        ),
        _Shortcut(
          icon: Icons.menu_book_outlined,
          title: 'Diário de experiências',
          subtitle: passport.experienceCount == 1
              ? '1 experiência registrada'
              : '${passport.experienceCount} experiências registradas',
          onTap: () => AppRoutes.diary(context),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
