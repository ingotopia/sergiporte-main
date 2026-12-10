import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/animations/five_stars/choreographies.dart';
import '../../../core/animations/motion_tokens.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/user_models.dart';
import '../../widgets/five_stars_symbol.dart';

/// Shows everything a save unlocked in one summary, instead of a chain of
/// dialogs (docs/gamification.md): the Carimbar movement for stamps, with a
/// light haptic at the impact, or Celebrar when only medals were earned.
Future<void> showRewardDialog(BuildContext context, SaveResult result) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) => _RewardDialog(result: result),
  );
}

class _RewardDialog extends StatelessWidget {
  const _RewardDialog({required this.result});

  final SaveResult result;

  @override
  Widget build(BuildContext context) {
    final List<UnlockedReward> stamps =
        result.rewards.where((UnlockedReward r) => r.kind != 'achievement').toList();
    final List<UnlockedReward> medals =
        result.rewards.where((UnlockedReward r) => r.kind == 'achievement').toList();
    final bool stamped = stamps.isNotEmpty;
    final TextTheme theme = Theme.of(context).textTheme;
    return AlertDialog(
      backgroundColor: AppColours.warmWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      content: SingleChildScrollView(
        child: Column(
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
                choreography: stamped ? const StampChoreography() : const CelebrateChoreography(),
                duration: stamped ? SergiporteMotion.stamp : SergiporteMotion.celebrate,
                size: 84,
                cues: <FiveStarsCue>[
                  if (stamped)
                    FiveStarsCue(
                      at: const StampChoreography().impact,
                      onReached: () {
                        HapticFeedback.lightImpact();
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              stamped ? 'Mais um sabor na sua história!' : 'Experiência registrada!',
              textAlign: TextAlign.center,
              style: AppTypography.display(22, colour: AppColours.ink),
            ),
            if (result.xp > 0) ...<Widget>[
              const SizedBox(height: 8),
              Text('+${result.xp} pontos', style: theme.titleMedium?.copyWith(color: AppColours.darkRed)),
            ],
            if (stamps.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Carimbos novos', style: theme.labelLarge),
              ),
              for (final UnlockedReward stamp in stamps)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    stamp.kind == 'dish_stamp' ? Icons.restaurant : Icons.place,
                    color: AppColours.red,
                  ),
                  title: Text(stamp.title),
                  subtitle: Text(stamp.kind == 'dish_stamp' ? 'Carimbo gastronômico' : 'Carimbo municipal'),
                ),
            ],
            if (medals.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Medalhas conquistadas', style: theme.labelLarge),
              ),
              for (final UnlockedReward medal in medals)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.military_tech_outlined, color: AppColours.darkRed),
                  title: Text(medal.title),
                ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Continuar')),
      ],
    );
  }
}
