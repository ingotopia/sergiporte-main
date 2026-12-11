import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/user_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/common.dart';
import '../../widgets/mosaic_pattern.dart';
import '../../widgets/passport_widgets.dart';

/// The digital passport (master brief, section 6.8): the explorer, the
/// level, the discoveries, the stamp collection and the medals.
class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<PassportView>>(
      create: (BuildContext context) => LoadViewModel<PassportView>(
        () => context.services.passport.load(),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<PassportView>>(
        builder: (BuildContext context, LoadViewModel<PassportView> model, Widget? child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Passaporte'),
              actions: <Widget>[
                IconButton(
                  tooltip: 'Diário de experiências',
                  icon: const Icon(Icons.menu_book_outlined),
                  onPressed: () => AppRoutes.diary(context),
                ),
              ],
            ),
            body: LoadStateView<PassportView>(
              model: model,
              builder: (BuildContext context, PassportView passport) => _PassportBody(passport: passport),
            ),
          );
        },
      ),
    );
  }
}

class _PassportBody extends StatelessWidget {
  const _PassportBody({required this.passport});

  final PassportView passport;

  @override
  Widget build(BuildContext context) {
    final int municipalitiesUnlocked = passport.municipalityStamps.where((StampView s) => s.unlocked).length;
    final List<StampView> visitedPlaces = passport.municipalityStamps.where((StampView s) => s.unlocked).toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: <Widget>[
        _PassportCover(passport: passport),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: FilledButton.icon(
            onPressed: () => AppRoutes.newExperience(context),
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Registrar experiência'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OutlinedButton.icon(
            onPressed: () => AppRoutes.diary(context),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text('Diário (${passport.experienceCount})'),
          ),
        ),
        SectionHeader('Carimbos de sabores · ${passport.dishStamps.where((StampView s) => s.unlocked).length}/${passport.dishStamps.length}'),
        if (passport.dishStamps.isEmpty)
          const NoticeBox(
            icon: Icons.restaurant,
            text: 'Os carimbos de sabores aparecem à medida que pratos com fontes verificadas entram no catálogo.',
          )
        else
          _StampGrid(stamps: passport.dishStamps),
        SectionHeader('Carimbos municipais · $municipalitiesUnlocked/${passport.municipalityStamps.length}'),
        if (visitedPlaces.isEmpty)
          const NoticeBox(
            icon: Icons.place_outlined,
            text: 'Registre uma experiência em um município para ganhar o carimbo dele. O guia traz as '
                'maiores cidades de Sergipe.',
          )
        else
          _StampGrid(stamps: visitedPlaces),
        if (passport.achievements.isNotEmpty) ...<Widget>[
          SectionHeader('Medalhas · ${passport.achievementsUnlocked}/${passport.achievements.length}'),
          for (final AchievementView medal in passport.achievements) MedalTile(medal: medal),
        ],
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text(
            'O passaporte recompensa descobertas: um prato novo, um município novo. Repetir registros '
            'não gera pontos de novo, e nada se perde se você ficar dias sem abrir o app.',
            style: TextStyle(color: AppColours.muted),
          ),
        ),
      ],
    );
  }
}

/// The passport cover: red, the mosaic in the corner, the explorer's name
/// and level.
class _PassportCover extends StatelessWidget {
  const _PassportCover({required this.passport});

  final PassportView passport;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColours.red,
      child: Stack(
        children: <Widget>[
          const Positioned(top: 0, right: 0, width: 140, height: 140, child: MosaicPattern(seed: 7)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PASSAPORTE DE SABORES',
                  style: AppTypography.text(12, weight: 750, colour: AppColours.cream, letterSpacing: 1.4),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 100),
                  child: Text(passport.nickname, style: AppTypography.display(32, colour: AppColours.cream)),
                ),
                const SizedBox(height: 18),
                LevelSummary(xp: passport.xp, level: passport.level, onRed: true),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: CounterTile(
                        value: '${passport.dishesTried}',
                        label: passport.dishesTried == 1 ? 'prato provado' : 'pratos provados',
                        onRed: true,
                      ),
                    ),
                    Expanded(
                      child: CounterTile(
                        value: '${passport.municipalitiesVisited}',
                        label: passport.municipalitiesVisited == 1 ? 'município' : 'municípios',
                        onRed: true,
                      ),
                    ),
                    Expanded(
                      child: CounterTile(
                        value: '${passport.achievementsUnlocked}',
                        label: passport.achievementsUnlocked == 1 ? 'medalha' : 'medalhas',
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
    );
  }
}

class _StampGrid extends StatelessWidget {
  const _StampGrid({required this.stamps});

  final List<StampView> stamps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 4,
        runSpacing: 12,
        children: <Widget>[
          for (final StampView stamp in stamps)
            InkWell(
              onTap: stamp.subjectId == null
                  ? null
                  : () {
                      if (stamp.kind == 'dish') {
                        AppRoutes.dish(context, stamp.subjectId!);
                      } else {
                        AppRoutes.municipality(context, int.parse(stamp.subjectId!));
                      }
                    },
              child: StampBadge(stamp: stamp),
            ),
        ],
      ),
    );
  }
}
