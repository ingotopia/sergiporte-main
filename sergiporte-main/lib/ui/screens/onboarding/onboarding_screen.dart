import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../core/animations/five_stars/choreographies.dart';
import '../../../core/animations/motion_tokens.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../widgets/five_stars_symbol.dart';
import '../../widgets/mosaic_pattern.dart';
import '../shell/shell_screen.dart';

/// Three-screen introduction on first run (master brief, section 6.2),
/// reopenable from the profile. Each page uses one movement of the star
/// language instead of a stock illustration.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  /// Opened again from the profile: finishing just closes it.
  final bool replay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingPage {
  const _OnboardingPage({required this.title, required this.text, required this.choreography, required this.duration});

  final String title;
  final String text;
  final StarChoreography choreography;
  final Duration duration;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  static const List<_OnboardingPage> _content = <_OnboardingPage>[
    _OnboardingPage(
      title: 'Descubra Sergipe',
      text: 'Pratos, municípios e tradições dos 75 municípios do estado, com as fontes de cada '
          'informação. Funciona sem internet.',
      choreography: GatherChoreography(),
      duration: SergiporteMotion.gather,
    ),
    _OnboardingPage(
      title: 'Experimente novos sabores',
      text: 'Registre o que você provou, onde e quando, com foto, nota e avaliação. O diário é '
          'seu e fica só no seu aparelho.',
      choreography: OrbitChoreography(),
      duration: SergiporteMotion.orbitCycle,
    ),
    _OnboardingPage(
      title: 'Carimbe sua história',
      text: 'Cada descoberta vira um carimbo no passaporte. Junte medalhas e acenda as estrelas da '
          'sua constelação, sem pressa e sem penalidades.',
      choreography: StampChoreography(),
      duration: SergiporteMotion.stamp,
    ),
  ];

  bool get _isLast => _index == _content.length - 1;

  Future<void> _finish() async {
    if (widget.replay) {
      Navigator.of(context).pop();
      return;
    }
    final NavigatorState navigator = Navigator.of(context);
    await context.services.profile.setOnboardingDone();
    if (!mounted) {
      return;
    }
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    navigator.pushReplacement(fadeRoute<void>(const ShellScreen(), instant: reduceMotion));
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColours.red,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerRight,
              child: _isLast
                  ? const SizedBox(height: 48)
                  : TextButton(
                      style: TextButton.styleFrom(foregroundColor: AppColours.cream),
                      onPressed: _finish,
                      child: const Text('Pular'),
                    ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _content.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  final _OnboardingPage page = _content[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          height: 200,
                          child: Stack(
                            children: <Widget>[
                              Positioned(
                                top: 0,
                                right: 0,
                                width: 150,
                                height: 150,
                                child: MosaicPattern(seed: 7 + index * 5),
                              ),
                              Align(
                                alignment: Alignment.bottomLeft,
                                child: FiveStarsPlayer(
                                  key: ValueKey<int>(index),
                                  choreography: page.choreography,
                                  duration: page.duration,
                                  loop: page.choreography is OrbitChoreography,
                                  size: 120,
                                  colour: AppColours.cream,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Semantics(
                          header: true,
                          child: Text(page.title, style: AppTypography.display(36, colour: AppColours.cream)),
                        ),
                        const SizedBox(height: 16),
                        Text(page.text, style: AppTypography.text(17, colour: AppColours.cream)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
              child: Row(
                children: <Widget>[
                  Semantics(
                    label: 'Página ${_index + 1} de ${_content.length}',
                    excludeSemantics: true,
                    child: Row(
                      children: <Widget>[
                        for (int i = 0; i < _content.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            width: i == _index ? 28 : 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: i == _index ? AppColours.yellow : AppColours.cream,
                              borderRadius: const BorderRadius.all(Radius.circular(5)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColours.cream,
                      foregroundColor: AppColours.darkRed,
                    ),
                    onPressed: _next,
                    child: Text(_isLast ? 'Começar' : 'Avançar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
