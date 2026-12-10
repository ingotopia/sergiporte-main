import 'package:flutter/material.dart';

import '../../core/theme/app_colours.dart';
import '../../core/theme/app_typography.dart';
import '../viewmodels/load_view_model.dart';
import 'sergiporte_loader.dart';

/// Small editorial kicker above a section (capitals for short labels only).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: AppTypography.text(12, weight: 750, colour: AppColours.darkRed, letterSpacing: 1.2),
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// A titled paragraph of a content page.
class InfoBlock extends StatelessWidget {
  const InfoBlock({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(header: true, child: Text(title, style: theme.titleMedium)),
          const SizedBox(height: 6),
          Text(text, style: theme.bodyLarge),
        ],
      ),
    );
  }
}

/// Empty, unavailable or "in preparation" state, always with a message and
/// never with placeholder content (business rule BR-06).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 40, color: AppColours.darkRed),
          const SizedBox(height: 12),
          Text(title, style: theme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.bodyMedium?.copyWith(color: AppColours.muted),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...<Widget>[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// A note in a bordered box (variation warnings, honest "in preparation"
/// messages, verification policies).
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.icon, required this.text, this.colour = AppColours.muted});

  final IconData icon;
  final String text;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColours.warmWhite,
        border: Border.all(color: AppColours.border),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: colour),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// A static label (category, region), not a control.
class TagLabel extends StatelessWidget {
  const TagLabel(this.text, {super.key, this.highlighted = false});

  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? AppColours.yellow : AppColours.cream,
        border: Border.all(color: highlighted ? AppColours.yellow : AppColours.border),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: Text(text, style: AppTypography.text(12, weight: 650, colour: AppColours.ink, height: 1.2)),
    );
  }
}

/// Loading, error and data states of a [LoadViewModel].
class LoadStateView<T> extends StatelessWidget {
  const LoadStateView({
    super.key,
    required this.model,
    required this.builder,
    this.missingMessage = 'Este conteúdo não está disponível.',
  });

  final LoadViewModel<T> model;
  final Widget Function(BuildContext context, T data) builder;
  final String missingMessage;

  @override
  Widget build(BuildContext context) {
    if (model.loading) {
      return const Center(child: SergiporteLoader(size: 56));
    }
    final T? data = model.data;
    if (model.error != null && data == null) {
      return Center(
        child: EmptyState(
          icon: Icons.error_outline,
          title: 'Não foi possível carregar',
          message: 'Tente novamente. Seus dados continuam guardados no aparelho.',
          action: OutlinedButton(onPressed: model.reload, child: const Text('Tentar de novo')),
        ),
      );
    }
    if (data == null) {
      return Center(
        child: EmptyState(icon: Icons.search_off, title: 'Nada por aqui', message: missingMessage),
      );
    }
    return builder(context, data);
  }
}
