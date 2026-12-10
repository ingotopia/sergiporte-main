import 'package:flutter/material.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colours.dart';
import '../../widgets/common.dart';

/// Privacy (master brief, section 14.4; LGPD principles): what is stored,
/// where, which permissions are used and when, and "Apagar meus dados".
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _deleteAll(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Apagar todos os seus dados?'),
        content: const Text(
          'Serão apagados deste aparelho o seu apelido, o diário com as fotos, os favoritos e o '
          'passaporte (carimbos, medalhas e pontos). O guia de sabores continua disponível. '
          'Esta ação não pode ser desfeita.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColours.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Apagar tudo'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.services.userData.deleteAll();
    messenger.showSnackBar(const SnackBar(content: Text('Seus dados foram apagados deste aparelho.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidade')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          const InfoBlock(
            title: 'O que fica guardado',
            text: 'O seu apelido, as experiências que você registra (prato, município, data, hora, '
                'avaliação, anotação e foto), os favoritos e o passaporte. Tudo fica apenas neste '
                'aparelho: o Sergiporte não tem cadastro, conta online ou servidor, e não envia os '
                'seus registros para ninguém.',
          ),
          const InfoBlock(
            title: 'Permissões',
            text: 'A câmera e a galeria só são abertas quando você toca em Câmera ou Galeria no '
                'formulário de experiência. O app não usa a sua localização e não funciona em '
                'segundo plano.',
          ),
          const InfoBlock(
            title: 'Internet',
            text: 'O guia funciona sem conexão. A internet só é usada quando você toca em uma '
                'referência para abrir o artigo ou a página da fonte no navegador.',
          ),
          const InfoBlock(
            title: 'Seus direitos',
            text: 'Você pode corrigir ou apagar cada experiência no diário a qualquer momento, ou '
                'apagar todos os seus dados de uma vez no botão abaixo. Desinstalar o app também '
                'remove tudo o que ele guardou.',
          ),
          const SectionHeader('Apagar meus dados'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColours.error,
                side: const BorderSide(color: AppColours.error, width: 1.5),
              ),
              onPressed: () => _deleteAll(context),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Apagar meus dados'),
            ),
          ),
        ],
      ),
    );
  }
}
