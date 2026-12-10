import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/date_format.dart';
import '../../../data/models/user_models.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/common.dart';

/// One diary entry, with edit and delete.
class ExperienceScreen extends StatelessWidget {
  const ExperienceScreen({super.key, required this.experienceId});

  final int experienceId;

  Future<void> _confirmDelete(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Apagar esta experiência?'),
        content: const Text(
          'O registro e a foto dele serão apagados deste aparelho. Os carimbos, medalhas e '
          'pontos já conquistados continuam no seu passaporte.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColours.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.services.experiences.delete(experienceId);
    messenger.showSnackBar(const SnackBar(content: Text('Experiência apagada.')));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<Experience?>>(
      create: (BuildContext context) => LoadViewModel<Experience?>(
        () => context.services.experiences.find(experienceId),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<Experience?>>(
        builder: (BuildContext context, LoadViewModel<Experience?> model, Widget? child) {
          final Experience? experience = model.data;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Experiência'),
              actions: experience == null
                  ? null
                  : <Widget>[
                      IconButton(
                        tooltip: 'Editar',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => AppRoutes.editExperience(context, experienceId),
                      ),
                      IconButton(
                        tooltip: 'Apagar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context),
                      ),
                    ],
            ),
            body: LoadStateView<Experience?>(
              model: model,
              missingMessage: 'Esta experiência foi apagada.',
              builder: (BuildContext context, Experience? data) => _ExperienceBody(experience: data!),
            ),
          );
        },
      ),
    );
  }
}

class _ExperienceBody extends StatelessWidget {
  const _ExperienceBody({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    final String? photo = experience.photoPath;
    final int rating = experience.rating ?? 0;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        if (photo != null)
          Image.file(
            context.services.photos.fileFor(photo),
            height: 280,
            fit: BoxFit.cover,
            semanticLabel: 'Foto de ${experience.title}',
            errorBuilder: (BuildContext context, Object error, StackTrace? stack) => const SizedBox.shrink(),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text(experience.title, style: AppTypography.display(28, colour: AppColours.ink)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '${DateFormatBr.long(experience.occurredAt)}, às ${DateFormatBr.time(experience.occurredAt)}',
            style: theme.bodyMedium?.copyWith(color: AppColours.muted),
          ),
        ),
        if (rating > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Semantics(
              label: 'Avaliação: $rating de 5 estrelas',
              excludeSemantics: true,
              child: Row(
                children: <Widget>[
                  for (int star = 1; star <= 5; star++)
                    Icon(star <= rating ? Icons.star : Icons.star_border, color: AppColours.red),
                ],
              ),
            ),
          ),
        if (experience.note != null) InfoBlock(title: 'Anotação', text: experience.note!),
        const SectionHeader('Ligações'),
        if (experience.dishId != null)
          ListTile(
            leading: const Icon(Icons.restaurant),
            title: Text(experience.dishName ?? 'Prato'),
            subtitle: const Text('Ver página do prato'),
            onTap: () => AppRoutes.dish(context, experience.dishId!),
          ),
        if (experience.municipalityCode != null)
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(experience.municipalityName ?? 'Município'),
            subtitle: const Text('Ver página do município'),
            onTap: () => AppRoutes.municipality(context, experience.municipalityCode!),
          ),
      ],
    );
  }
}
