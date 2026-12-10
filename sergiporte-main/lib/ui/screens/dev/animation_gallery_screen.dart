import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/routes.dart';
import '../../../core/animations/five_stars/choreographies.dart';
import '../../../core/animations/motion_tokens.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../widgets/five_stars_symbol.dart';
import '../../widgets/mosaic_pattern.dart';
import '../../widgets/sergiporte_loader.dart';
import '../../widgets/sergiporte_wordmark.dart';
import '../splash/animated_splash_screen.dart';

/// Development screen that shows every movement of the five-star animation
/// language, with a switch that simulates the system's reduced-motion
/// setting. It stands in for the home screen until that screen exists.
class AnimationGalleryScreen extends StatefulWidget {
  const AnimationGalleryScreen({super.key});

  @override
  State<AnimationGalleryScreen> createState() => _AnimationGalleryScreenState();
}

enum _LoadingTime {
  instant('Imediato', Duration.zero),
  normal('1,2 s', Duration(milliseconds: 1200)),
  slow('4 s', Duration(seconds: 4));

  const _LoadingTime(this.label, this.duration);
  final String label;
  final Duration duration;
}

class _AnimationGalleryScreenState extends State<AnimationGalleryScreen> {
  static const List<String> _levelNames = <String>[
    'Aprendiz de sabores',
    'Aventureiro gastronômico',
    'Explorador sergipano',
    'Mestre dos sabores',
    'Embaixador de Sergipe',
  ];

  bool _reduceMotion = false;
  int _gatherRun = 0;
  int _stampRun = 0;
  int _celebrateRun = 0;
  int _level = 3;
  _LoadingTime _loadingTime = _LoadingTime.normal;

  void _openSplash() {
    final NavigatorState navigator = Navigator.of(context);
    final bool instant =
        _reduceMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    navigator.push(
      fadeRoute<void>(
        MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: instant),
          child: AnimatedSplashScreen(
            // Simulated loading time, for demonstration only.
            initialisation: Future<void>.delayed(_loadingTime.duration),
            onFinished: (Object? error) => navigator.pop(),
          ),
        ),
        instant: instant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: media.disableAnimations || _reduceMotion,
      ),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColours.cream,
          foregroundColor: AppColours.ink,
          surfaceTintColor: AppColours.cream,
          scrolledUnderElevation: 0,
          titleSpacing: 20,
          title: Row(
            children: <Widget>[
              const Hero(
                tag: SergiporteHeroTags.symbol,
                flightShuttleBuilder: symbolFlightShuttle,
                child: FiveStarsSymbol(size: 30),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Linguagem das estrelas',
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: <Widget>[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reduzir movimento'),
              subtitle: const Text(
                'Simula a preferência do sistema: sem deslocamentos, só opacidade.',
              ),
              value: _reduceMotion,
              onChanged: (bool value) => setState(() => _reduceMotion = value),
            ),
            _Section(
              title: 'Abertura',
              description:
                  'As quatro estrelas chegam uma a uma, a central completa o símbolo e '
                  'a marca sobe linha a linha. Se o app ficar pronto antes, o resto é '
                  'acelerado; se demorar, as estrelas giram até terminar.',
              stage: const _Stage(
                colour: AppColours.red,
                child: _SplashThumbnail(),
              ),
              actions: <Widget>[
                SegmentedButton<_LoadingTime>(
                  segments: <ButtonSegment<_LoadingTime>>[
                    for (final _LoadingTime time in _LoadingTime.values)
                      ButtonSegment<_LoadingTime>(
                        value: time,
                        label: Text(time.label),
                      ),
                  ],
                  selected: <_LoadingTime>{_loadingTime},
                  showSelectedIcon: false,
                  onSelectionChanged: (Set<_LoadingTime> selection) =>
                      setState(() => _loadingTime = selection.first),
                ),
                FilledButton(
                  onPressed: _openSplash,
                  child: const Text('Ver abertura'),
                ),
              ],
            ),
            _Section(
              title: 'Reunir',
              description:
                  'Cada estrela faz seu próprio caminho até formar o símbolo. '
                  'Usado na abertura e quando um conteúdo termina de carregar.',
              stage: _Stage(
                colour: AppColours.red,
                child: FiveStarsPlayer(
                  choreography: const GatherChoreography(),
                  duration: SergiporteMotion.gather,
                  trigger: _gatherRun,
                  size: 120,
                  colour: AppColours.cream,
                ),
              ),
              actions: <Widget>[
                OutlinedButton(
                  onPressed: () => setState(() => _gatherRun++),
                  child: const Text('Repetir'),
                ),
              ],
            ),
            const _Section(
              title: 'Ciranda',
              description:
                  'Indicador de carregamento: as estrelas dão a volta uma após a outra, '
                  'como numa roda. Com movimento reduzido, vira um pulso de opacidade.',
              stage: Row(
                children: <Widget>[
                  Expanded(
                    child: _Stage(
                      colour: AppColours.warmWhite,
                      child: SergiporteLoader(size: 64),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _Stage(
                      colour: AppColours.red,
                      child: SergiporteLoader(size: 64, colour: AppColours.cream),
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SergiporteLoader(size: 22),
                    SizedBox(width: 10),
                    Text('Carregando receitas…'),
                  ],
                ),
              ],
            ),
            const _Section(
              title: 'Pulso',
              description:
                  'As estrelas acendem em sequência, sem sair do lugar. '
                  'Alternativa discreta para áreas pequenas.',
              stage: _Stage(
                colour: AppColours.warmWhite,
                child: FiveStarsPlayer(
                  choreography: PulseChoreography(),
                  duration: SergiporteMotion.pulseCycle,
                  loop: true,
                  size: 72,
                  reducedMotionChoreography: PulseChoreography.opacityOnly(),
                  reducedMotionDuration: SergiporteMotion.pulseCycleReduced,
                ),
              ),
            ),
            _Section(
              title: 'Carimbar',
              description:
                  'O símbolo desce como um carimbo, achata no impacto e as estrelas '
                  'se assentam. Usado ao ganhar um carimbo no passaporte.',
              stage: _Stage(
                colour: AppColours.warmWhite,
                child: _StampDemo(run: _stampRun),
              ),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => setState(() => _stampRun++),
                  child: const Text('Carimbar'),
                ),
              ],
            ),
            _Section(
              title: 'Celebrar',
              description:
                  'As estrelas se espalham girando e voltam com um estalo. '
                  'Usado ao desbloquear uma medalha ou concluir um desafio.',
              stage: _Stage(
                colour: AppColours.darkRed,
                child: FiveStarsPlayer(
                  choreography: const CelebrateChoreography(),
                  duration: SergiporteMotion.celebrate,
                  trigger: _celebrateRun,
                  autoplay: false,
                  size: 96,
                  colour: AppColours.cream,
                  centreColour: AppColours.yellow,
                ),
              ),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => setState(() => _celebrateRun++),
                  child: const Text('Celebrar'),
                ),
              ],
            ),
            _Section(
              title: 'Constelação',
              description:
                  'Os cinco níveis do passaporte. Estrelas acesas são sólidas e as '
                  'demais só têm contorno, para não depender apenas da cor.',
              stage: _Stage(
                colour: AppColours.warmWhite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FiveStarsPlayer(
                      choreography: ConstellationChoreography(litStars: _level),
                      duration: SergiporteMotion.levelUp,
                      trigger: _level,
                      size: 96,
                      semanticLabel:
                          'Nível $_level de 5: ${_levelNames[_level - 1]}',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nível $_level · ${_levelNames[_level - 1]}',
                      style: text.titleMedium,
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                FilledButton(
                  onPressed: _level < 5 ? () => setState(() => _level++) : null,
                  child: const Text('Subir de nível'),
                ),
                OutlinedButton(
                  onPressed: _level > 1 ? () => setState(() => _level = 1) : null,
                  child: const Text('Recomeçar'),
                ),
              ],
            ),
            _Section(
              title: 'Marca e títulos',
              description:
                  'Lexend Exa (provisória, licença livre OFL) no lugar da fonte do '
                  'cartaz da Casa Baru, que ainda não foi identificada com certeza.',
              stage: const _Stage(
                colour: AppColours.cream,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FiveStarsSymbol(size: 44),
                    SizedBox(width: 16),
                    SergiporteWordmark(fontSize: 40, colour: AppColours.ink),
                  ],
                ),
              ),
              footer: Text(
                'Sergipe tem muito sabor.',
                style: AppTypography.display(28, colour: AppColours.ink),
              ),
            ),
            const SizedBox(
              height: 140,
              child: MosaicPattern(palette: MosaicPattern.onCreamPalette, seed: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.description,
    required this.stage,
    this.actions = const <Widget>[],
    this.footer,
  });

  final String title;
  final String description;
  final Widget stage;
  final List<Widget> actions;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: text.headlineMedium),
          const SizedBox(height: 6),
          Text(description, style: text.bodyMedium),
          const SizedBox(height: 14),
          stage,
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
          ],
          if (footer != null) ...<Widget>[
            const SizedBox(height: 16),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Flat colour block that frames a demonstration.
class _Stage extends StatelessWidget {
  const _Stage({required this.colour, required this.child});

  final Color colour;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 180),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      color: colour,
      child: child,
    );
  }
}

/// Static miniature of the splash composition.
class _SplashThumbnail extends StatelessWidget {
  const _SplashThumbnail();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 220,
      height: 150,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -24,
            right: -24,
            width: 120,
            height: 120,
            child: MosaicPattern(),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FiveStarsSymbol(size: 40, colour: AppColours.cream),
                SizedBox(height: 10),
                SergiporteWordmark(fontSize: 30, colour: AppColours.cream),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Passport stamp demonstration: a ring and the symbol landing on it.
class _StampDemo extends StatelessWidget {
  const _StampDemo({required this.run});

  final int run;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 132,
          height: 132,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColours.red, width: 3),
          ),
          child: FiveStarsPlayer(
            choreography: const StampChoreography(),
            duration: SergiporteMotion.stamp,
            trigger: run,
            autoplay: false,
            size: 84,
            cues: <FiveStarsCue>[
              FiveStarsCue(
                at: const StampChoreography().impact,
                onReached: () {
                  HapticFeedback.lightImpact();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          run == 0 ? 'Toque em Carimbar' : 'Mais um sabor na sua história!',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
