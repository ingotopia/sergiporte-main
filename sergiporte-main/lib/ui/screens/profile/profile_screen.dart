import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/user_models.dart';
import '../../../data/repositories/user_repositories.dart';
import '../../viewmodels/load_view_model.dart';
import '../../widgets/common.dart';
import '../../widgets/five_stars_symbol.dart';
import '../onboarding/onboarding_screen.dart';

/// Local profile (master brief, section 6.10): no account, no online
/// authentication, only a nickname kept on the device.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editNickname(BuildContext context, String current) async {
    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => _NicknameDialog(initial: current),
    );
    if (value != null && context.mounted) {
      await context.services.profile.saveNickname(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LoadViewModel<PassportView>>(
      create: (BuildContext context) => LoadViewModel<PassportView>(
        () => context.services.passport.load(),
        changes: context.services.changes,
      ),
      child: Consumer<LoadViewModel<PassportView>>(
        builder: (BuildContext context, LoadViewModel<PassportView> model, Widget? child) {
          final PassportView? passport = model.data;
          return Scaffold(
            appBar: AppBar(title: const Text('Perfil')),
            body: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: <Widget>[
                Container(
                  color: AppColours.warmWhite,
                  padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: AppColours.red, shape: BoxShape.circle),
                        child: const FiveStarsSymbol(size: 38, colour: AppColours.cream),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              passport?.nickname ?? ProfileRepository.defaultNickname,
                              style: AppTypography.display(24, colour: AppColours.ink),
                            ),
                            if (passport != null)
                              Text(
                                '${passport.level.name} · ${passport.xp} pontos',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColours.muted),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Editar apelido',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _editNickname(
                          context,
                          passport?.nickname ?? ProfileRepository.defaultNickname,
                        ),
                      ),
                    ],
                  ),
                ),
                if (passport != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Text(
                      '${passport.experienceCount} ${passport.experienceCount == 1 ? 'experiência' : 'experiências'} · '
                      '${passport.dishesTried} de ${passport.publishedDishes} pratos do catálogo · '
                      '${passport.municipalitiesVisited} de ${passport.municipalityStamps.length} municípios · '
                      '${passport.stampsUnlocked} carimbos',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                const SectionHeader('Seus registros'),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Diário de experiências'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppRoutes.diary(context),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('Favoritos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppRoutes.favourites(context),
                ),
                const SectionHeader('Sobre o conteúdo'),
                ListTile(
                  leading: const Icon(Icons.library_books_outlined),
                  title: const Text('Referências'),
                  subtitle: const Text('As fontes de cada informação do guia'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppRoutes.references(context),
                ),
                const SectionHeader('Configurações'),
                ListTile(
                  leading: const Icon(Icons.slideshow_outlined),
                  title: const Text('Rever a apresentação do app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context, rootNavigator: true).push<void>(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => const OnboardingScreen(replay: true),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.accessibility_new),
                  title: const Text('Acessibilidade'),
                  subtitle: const Text(
                    'O app segue o tamanho de texto do aparelho e a opção "Remover animações" '
                    'das configurações de acessibilidade do Android.',
                  ),
                  isThreeLine: true,
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacidade e seus dados'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppRoutes.privacy(context),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Sobre o Sergiporte e créditos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => AppRoutes.about(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Edits the nickname; owns its text controller so that it is disposed only
/// after the dialog's closing animation.
class _NicknameDialog extends StatefulWidget {
  const _NicknameDialog({required this.initial});

  final String initial;

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Como quer ser chamado?'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: ProfileRepository.maxNicknameLength,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Apelido', border: OutlineInputBorder()),
        onSubmitted: (String text) => Navigator.of(context).pop(text),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.of(context).pop(_controller.text), child: const Text('Salvar')),
      ],
    );
  }
}
