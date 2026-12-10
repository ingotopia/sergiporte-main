import 'package:flutter/material.dart';

import '../../core/animations/five_stars/choreographies.dart';
import '../../core/animations/motion_tokens.dart';
import '../../core/theme/app_colours.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/user_models.dart';
import '../../domain/gamification/level_table.dart';
import 'five_stars_symbol.dart';

/// A passport stamp. Dish stamps are round and municipality stamps square,
/// so the collection reads by shape and not only by colour; a locked stamp
/// is drawn as a faint outline.
class StampBadge extends StatelessWidget {
  const StampBadge({super.key, required this.stamp, this.size = 76});

  final StampView stamp;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool round = stamp.kind == 'dish';
    final Color ink = stamp.unlocked ? AppColours.red : AppColours.border;
    return Semantics(
      label: '${round ? 'Carimbo do prato' : 'Carimbo de'} ${stamp.title}, '
          '${stamp.unlocked ? 'conquistado' : 'ainda não conquistado'}',
      excludeSemantics: true,
      child: SizedBox(
        width: size + 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: stamp.unlocked ? AppColours.warmWhite : AppColours.cream,
                shape: round ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: round ? null : const BorderRadius.all(Radius.circular(6)),
                border: Border.all(color: ink, width: stamp.unlocked ? 3 : 1.5),
              ),
              child: stamp.unlocked
                  ? FiveStarsSymbol(size: size * 0.55, colour: AppColours.red)
                  : Icon(round ? Icons.restaurant : Icons.place_outlined, color: ink, size: size * 0.32),
            ),
            const SizedBox(height: 6),
            Text(
              stamp.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.text(
                11.5,
                weight: stamp.unlocked ? 700 : 500,
                colour: stamp.unlocked ? AppColours.ink : AppColours.muted,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A medal with its criterion and progress (master brief, section 7.2).
class MedalTile extends StatelessWidget {
  const MedalTile({super.key, required this.medal});

  final AchievementView medal;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    final int current = medal.progress.current > medal.progress.target
        ? medal.progress.target
        : medal.progress.current;
    return Semantics(
      label: '${medal.name}. ${medal.description}. '
          '${medal.unlocked ? 'Conquistada' : 'Progresso: $current de ${medal.progress.target}'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Row(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: medal.unlocked ? AppColours.yellow : AppColours.cream,
                shape: BoxShape.circle,
                border: Border.all(color: medal.unlocked ? AppColours.darkRed : AppColours.border, width: 2),
              ),
              child: medal.unlocked
                  ? const FiveStarsSymbol(size: 30, colour: AppColours.darkRed)
                  : const Icon(Icons.lock_outline, color: AppColours.muted, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(medal.name, style: theme.titleMedium),
                  Text(medal.description, style: theme.bodySmall?.copyWith(color: AppColours.muted)),
                  const SizedBox(height: 6),
                  if (medal.unlocked)
                    Text('Conquistada', style: theme.labelMedium?.copyWith(color: AppColours.success))
                  else
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.all(Radius.circular(2)),
                            child: LinearProgressIndicator(value: medal.progress.fraction, minHeight: 6),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('$current/${medal.progress.target}', style: theme.labelMedium),
                      ],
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

/// The explorer's level: the Constelação visual (one star per level), the
/// level name and the XP still needed for the next one.
class LevelSummary extends StatelessWidget {
  const LevelSummary({super.key, required this.xp, required this.level, this.onRed = false});

  final int xp;
  final Level level;
  final bool onRed;

  @override
  Widget build(BuildContext context) {
    final Color ink = onRed ? AppColours.cream : AppColours.ink;
    final Color star = onRed ? AppColours.cream : AppColours.red;
    final int? next = level.nextXp;
    return Row(
      children: <Widget>[
        FiveStarsPlayer(
          choreography: ConstellationChoreography(litStars: level.number),
          duration: SergiporteMotion.levelUp,
          size: 64,
          colour: star,
          semanticLabel: 'Nível ${level.number} de 5',
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(level.name, style: AppTypography.display(20, colour: ink)),
              const SizedBox(height: 4),
              Text(
                next == null ? '$xp pontos · nível máximo' : '$xp pontos · faltam ${next - xp} para o próximo nível',
                style: AppTypography.text(13, colour: ink),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(2)),
                child: LinearProgressIndicator(
                  value: level.progressFor(xp),
                  minHeight: 8,
                  color: onRed ? AppColours.yellow : AppColours.red,
                  backgroundColor: onRed ? AppColours.darkRed : AppColours.cream,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A number with its label (pratos provados, municípios, carimbos...).
class CounterTile extends StatelessWidget {
  const CounterTile({super.key, required this.value, required this.label, this.onRed = false});

  final String value;
  final String label;
  final bool onRed;

  @override
  Widget build(BuildContext context) {
    final Color ink = onRed ? AppColours.cream : AppColours.ink;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(value, style: AppTypography.display(26, colour: ink)),
          Text(label, style: AppTypography.text(12, weight: 600, colour: ink, height: 1.2)),
        ],
      ),
    );
  }
}
