import 'package:flutter/material.dart';

import '../../core/theme/app_colours.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/catalogue_models.dart';
import 'common.dart';
import 'five_stars_symbol.dart';

/// A dish in a list: name, categories, summary and discovery state.
class DishCard extends StatelessWidget {
  const DishCard({super.key, required this.dish, required this.onTap});

  final DishListItem dish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${dish.name}${dish.tried ? ', já provado' : ''}${dish.favourite ? ', favorito' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColours.warmWhite,
            border: Border.all(color: AppColours.border.withAlpha(110)),
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _DiscoveryMark(tried: dish.tried),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(dish.name, style: AppTypography.display(20, colour: AppColours.ink)),
                        ),
                        if (dish.favourite)
                          const Icon(Icons.favorite, size: 18, color: AppColours.red),
                      ],
                    ),
                    if (dish.categoryNames.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[for (final String name in dish.categoryNames) TagLabel(name)],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      dish.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Five stars filled when the dish was tried, outlined otherwise, so the
/// state does not depend on colour alone.
class _DiscoveryMark extends StatelessWidget {
  const _DiscoveryMark({required this.tried});

  final bool tried;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tried ? AppColours.red : AppColours.cream,
        shape: BoxShape.circle,
        border: Border.all(color: AppColours.red, width: 1.5),
      ),
      child: tried
          ? const FiveStarsSymbol(size: 26, colour: AppColours.cream)
          : const Icon(Icons.restaurant, size: 20, color: AppColours.red),
    );
  }
}

/// A municipality in a list.
class MunicipalityTile extends StatelessWidget {
  const MunicipalityTile({super.key, required this.item, required this.onTap});

  final MunicipalityListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Municipality m = item.municipality;
    final List<String> details = <String>[
      if (m.regionLine != null) m.regionLine!,
      if (item.dishCount > 0) item.dishCount == 1 ? '1 prato' : '${item.dishCount} pratos',
    ];
    return ListTile(
      onTap: onTap,
      minVerticalPadding: 12,
      leading: Icon(
        item.visited ? Icons.verified : Icons.place_outlined,
        color: item.visited ? AppColours.success : AppColours.darkRed,
        semanticLabel: item.visited ? 'visitado' : null,
      ),
      title: Text(m.name, style: Theme.of(context).textTheme.titleMedium),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: m.hasContent ? const TagLabel('Conteúdo', highlighted: true) : null,
    );
  }
}

/// The sources of a page (master brief, section 16). Tapping a reference
/// with a DOI or address opens it outside the app.
class ReferenceList extends StatelessWidget {
  const ReferenceList({super.key, required this.citations, required this.onOpen});

  final List<Citation> citations;
  final void Function(String address) onOpen;

  @override
  Widget build(BuildContext context) {
    if (citations.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionHeader('Referências'),
        for (int i = 0; i < citations.length; i++)
          ReferenceTile(
            number: i + 1,
            reference: citations[i].reference,
            locator: citations[i].locator,
            onOpen: onOpen,
          ),
      ],
    );
  }
}

/// One reference: citation, classification and locator.
class ReferenceTile extends StatelessWidget {
  const ReferenceTile({
    super.key,
    required this.reference,
    required this.onOpen,
    this.number,
    this.locator,
  });

  final BibliographicReference reference;
  final void Function(String address) onOpen;
  final int? number;
  final String? locator;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    final String? link = reference.link;
    final List<String> details = <String>[
      reference.sourceTypeLabel,
      if (locator != null && locator!.isNotEmpty) 'Trecho: $locator',
    ];
    return InkWell(
      onTap: link == null ? null : () => onOpen(link),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (number != null)
              SizedBox(
                width: 28,
                child: Text('[$number]', style: theme.labelLarge?.copyWith(color: AppColours.darkRed)),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(reference.citation, style: theme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(details.join(' · '), style: theme.bodySmall?.copyWith(color: AppColours.muted)),
                ],
              ),
            ),
            if (link != null)
              const Padding(
                padding: EdgeInsets.only(left: 8, top: 2),
                child: Icon(Icons.open_in_new, size: 18, color: AppColours.darkRed, semanticLabel: 'abrir fonte'),
              ),
          ],
        ),
      ),
    );
  }
}
