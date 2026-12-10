import 'package:flutter/material.dart';

import '../../../core/theme/app_colours.dart';
import '../../widgets/common.dart';
import '../../widgets/five_stars_symbol.dart';
import '../../widgets/sergiporte_wordmark.dart';
import '../dev/animation_gallery_screen.dart';

/// About, credits and licences.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String version = '1.0.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o Sergiporte')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          Container(
            color: AppColours.red,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: const Row(
              children: <Widget>[
                FiveStarsSymbol(size: 64, colour: AppColours.cream),
                SizedBox(width: 18),
                SergiporteWordmark(fontSize: 34, colour: AppColours.cream),
              ],
            ),
          ),
          const InfoBlock(
            title: 'O que é',
            text: 'Um guia gastronômico e cultural de Sergipe com um passaporte digital: você descobre '
                'pratos, municípios e tradições, registra as suas experiências e coleciona carimbos e '
                'medalhas. Tudo funciona sem internet e fica guardado no seu aparelho.',
          ),
          const InfoBlock(
            title: 'Compromisso com as fontes',
            text: 'Nenhuma origem, data, tradição ou reconhecimento de patrimônio é publicado sem uma '
                'referência rastreável. Quando ainda não há fonte, o app diz que o conteúdo está em '
                'preparação. Nenhum estabelecimento fictício é exibido.',
          ),
          const InfoBlock(
            title: 'Projeto acadêmico',
            text: 'Trabalho final da disciplina Programação para Dispositivos Móveis do Bacharelado em '
                'Sistemas de Informação do Instituto Federal de Sergipe, Campus Lagarto. '
                'Autoria: Indigo Tavares.',
          ),
          const NoticeBox(
            icon: Icons.info_outline,
            text: 'O Sergiporte não é um produto oficial do Governo de Sergipe nem de qualquer órgão '
                'público. As cinco estrelas do símbolo são uma escolha de design do projeto.',
          ),
          const InfoBlock(
            title: 'Tipografia',
            text: 'Lexend Exa (títulos, provisória) e Plus Jakarta Sans (textos), ambas sob a licença '
                'SIL Open Font License 1.1.',
          ),
          const SectionHeader('Mais'),
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: const Text('Linguagem das estrelas'),
            subtitle: const Text('Os movimentos do símbolo usados no app'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (BuildContext context) => const AnimationGalleryScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Licenças de software'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Sergiporte',
              applicationVersion: version,
            ),
          ),
        ],
      ),
    );
  }
}
