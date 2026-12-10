from build import File, Section

SECTION = Section(
    title='Configuração do projeto',
    label='sec:config',
    intro=r"""
Dois arquivos na raiz do projeto dizem ao Flutter o que é o aplicativo e como o código deve ser verificado. O \code{pubspec.yaml} declara o nome do pacote, as versões mínimas do Dart e do Flutter, as dependências, as fontes e a tela de abertura nativa. O \code{analysis_options.yaml} liga as regras de análise estática recomendadas pela equipe do Flutter. A pasta \code{android/} não faz parte do repositório: ela é gerada pelo comando \code{flutter create}, no build do GitHub Actions ou na máquina de desenvolvimento, e o comando preserva todos os arquivos existentes (Seção~\ref{sec:limites}).

A pasta \code{assets/} guarda os recursos que acompanham o aplicativo instalado. Ela não contém código, mas o código depende dela:

{\small
\begin{longtable}{@{}L{\dimexpr 0.43\linewidth-1.72\tabcolsep\relax}L{\dimexpr 0.57\linewidth-2.28\tabcolsep\relax}@{}}
\toprule
\textbf{Caminho} & \textbf{Conteúdo} \\
\midrule
\endfirsthead
\toprule
\textbf{Caminho} & \textbf{Conteúdo} \\
\midrule
\endhead
\bottomrule
\endfoot
\code{assets/fonts/lexend_exa/} & Fonte variável Lexend Exa (títulos, provisória) e sua licença SIL OFL 1.1. \\
\code{assets/fonts/plus_jakarta_sans/} & Fonte variável Plus Jakarta Sans, normal e itálica (textos), e sua licença SIL OFL 1.1. \\
\code{assets/branding/five_stars_symbol*.svg} & O símbolo das cinco estrelas em vermelho, creme e monocromático. \\
\code{assets/branding/splash_android12_transparent.png} & Imagem transparente de $1152\times1152$ pixels usada pela abertura nativa do Android 12 ou superior. \\
\code{assets/data/*.json} & O catálogo: referências, municípios, categorias, pratos, festividades, estabelecimentos e medalhas (Seção~\ref{arq:lib-data-services-seed-importer-dart}). \\
\code{assets/launcher/app_icon*.png} & As imagens do ícone do aplicativo (não são empacotadas). \\
\end{longtable}
}
""",
    files=[
        File(
            path='pubspec.yaml',
            title='pubspec.yaml',
            lang='yaml',
            objective=r"""
O \code{pubspec.yaml} é o arquivo de configuração de todo projeto Dart e Flutter. O comando \code{flutter pub get} lê esse arquivo para baixar as dependências, e o Flutter o consulta para saber quais imagens e fontes devem ser empacotadas junto com o aplicativo. No Sergiporte ele também guarda a configuração do pacote \code{flutter_native_splash}, que gera a tela de abertura nativa de Android e iOS.

No incremento 2, com o guia, o diário e o passaporte, entraram as bibliotecas de banco de dados, de fotos e de links; a animação continua feita só com a API do próprio Flutter.
""",
            trechos=[
                (1, 5, 'Identificação do pacote', r"""
O campo \code{name} é o nome do pacote Dart; é por ele que os arquivos se importam uns aos outros (por exemplo, \code{package:sergiporte/...}). A descrição fica em português porque não aparece no código. O valor \code{"none"} em \code{publish_to} impede a publicação acidental do projeto no \code{pub.dev}, o repositório público de pacotes. A versão segue o formato \texttt{versão+build}: \code{1.0.0} é a versão mostrada às pessoas e \code{2} é o número interno que o Android exige que cresça a cada nova versão instalada por cima da anterior.
"""),
                (6, 11, 'Versões mínimas do Dart e do Flutter', r"""
A seção \code{environment} declara com quais versões o projeto funciona. O operador \code{^3.5.0} aceita qualquer Dart 3 a partir da 3.5, e o Flutter 3.24 é a versão estável que acompanha o Dart 3.5. O código usa recursos do Dart 3, como as classes \code{abstract final}, os \emph{records} e o \code{switch} com padrões; exigir uma versão recente evita que o projeto se comporte de um jeito em uma máquina e de outro em outra. O build do GitHub Actions usa a versão estável mais recente (Seção~\ref{sec:limites}).
"""),
                (12, 18, 'Flutter e as traduções dos componentes', r"""
A primeira dependência é o próprio Flutter, que vem do SDK instalado na máquina (\code{sdk: flutter}), e não do \code{pub.dev}. A segunda, \code{flutter_localizations}, também faz parte do SDK: ela traz os textos internos dos componentes do Material Design em português, como os nomes dos meses no seletor de data, os botões \emph{OK} e \emph{Cancelar} dos diálogos e as dicas lidas pelos leitores de tela.
"""),
                (19, 28, 'Bibliotecas de terceiros', r"""
As seis bibliotecas vêm do \code{pub.dev} e são as previstas no enunciado (seção~11.1), conferidas quanto à manutenção e à licença. O comentário diz para que serve cada uma:

\begin{itemize}
\item \code{provider}: entrega os serviços do aplicativo às telas e avisa as telas quando um estado muda (Seção~\ref{arq:lib-app-app-services-dart});
\item \code{sqflite}: o banco de dados SQLite local, onde ficam o catálogo e os registros da pessoa;
\item \code{path}: monta caminhos de arquivo do jeito certo em cada sistema;
\item \code{path_provider}: informa a pasta de documentos do aplicativo, onde as fotos são guardadas;
\item \code{image_picker}: abre a câmera ou a galeria para escolher a foto de uma experiência;
\item \code{url_launcher}: abre o DOI ou o endereço de uma referência no navegador.
\end{itemize}

O operador \code{^} aceita atualizações que não quebram a compatibilidade (por exemplo, \code{^6.1.2} aceita 6.2, mas não 7.0).
"""),
                (29, 42, 'Dependências de desenvolvimento', r"""
As dependências de desenvolvimento servem para construir e verificar o aplicativo, mas não entram no aplicativo instalado. O \code{flutter_test} fornece a biblioteca dos testes automatizados (Seção~\ref{sec:testes}). O \code{flutter_lints} traz as regras de estilo lidas pelo \code{analysis_options.yaml}. O \code{sqflite_common_ffi} roda o SQLite no computador, para que os testes usem o banco de dados de verdade. O \code{flutter_launcher_icons} gera o ícone do aplicativo, e o \code{flutter_native_splash}, a abertura nativa; os comentários indicam o comando de cada um.
"""),
                (43, 52, 'Material Design e arquivos empacotados', r"""
A opção \code{uses-material-design} inclui a fonte de ícones do Material Design. A lista \code{assets} declara o que vai dentro do aplicativo: as pastas \code{assets/branding/} (símbolo e imagem da abertura) e \code{assets/data/} (os arquivos JSON do catálogo, lidos na primeira abertura), e os dois arquivos de licença das fontes, mostrados na página de licenças do aplicativo. Com a barra final, todos os arquivos da pasta entram.
"""),
                (53, 70, 'Fontes: a família dos títulos', r"""
Cada família de fontes recebe um nome (\code{family}) e uma lista de arquivos com seus pesos. As fontes do Sergiporte são variáveis: um único arquivo contém todos os pesos, do mais fino ao mais grosso, controlados por um eixo chamado \code{wght}. Por isso o mesmo arquivo aparece repetido para os pesos 400 a 800.

A repetição tem um motivo prático, explicado no comentário das linhas 53 a 55. Quando um estilo pede um peso que não está declarado, o Flutter engrossa as letras artificialmente, o que deforma o desenho da fonte. Com todos os pesos declarados, isso nunca acontece, e o peso real é aplicado pelo eixo \code{wght} no código de tipografia (Seção~\ref{arq:lib-core-theme-app-typography-dart}). A Lexend Exa é a fonte provisória dos títulos, escolhida enquanto a fonte do cartaz da Casa Baru não é identificada.
"""),
                (71, 99, 'Fontes: a família dos textos', r"""
A Plus Jakarta Sans, fonte dos textos indicada no enunciado, segue a mesma lógica, com dois arquivos variáveis: um para as letras normais e outro para as itálicas. A propriedade \code{style: italic} diz ao Flutter qual arquivo usar quando um texto pede itálico, de modo que a inclinação também seja a desenhada pela fonte, e não uma inclinação artificial.
"""),
                (100, 111, 'Tela de abertura nativa', r"""
Entre o toque no ícone e o primeiro quadro desenhado pelo Flutter, o sistema operacional mostra uma tela nativa. Esta configuração faz essa tela ser apenas o vermelho da marca (\texttt{\#B93924}). O comentário explica a decisão: se a tela nativa já mostrasse o símbolo completo, ele pareceria se desmontar quando a animação do Flutter começasse com as estrelas espalhadas.

O Android 12 e as versões seguintes sempre mostram um ícone no centro da abertura nativa. Para manter só o vermelho, a configuração aponta para uma imagem totalmente transparente. A opção \code{fullscreen: false} mantém a barra de status visível.
"""),
                (112, 121, 'Ícone do aplicativo', r"""
A configuração do \code{flutter_launcher_icons} gera o ícone do Android a partir de duas imagens de $1024\times1024$ pixels desenhadas a partir do símbolo creme. A primeira (\code{image_path}) é o ícone tradicional: o símbolo sobre o quadrado vermelho. As outras duas linhas montam o ícone adaptativo, usado a partir do Android 8, em que o sistema recorta o ícone no formato do aparelho (círculo, quadrado arredondado e outros): o fundo é a cor vermelha e a frente é o símbolo sobre fundo transparente, reduzido para caber na área central que nunca é cortada. A pasta \code{assets/launcher/} não está na lista de \code{assets}, então essas imagens não aumentam o tamanho do aplicativo. A opção \code{ios: false} desliga o iOS, que não faz parte da entrega, e \code{min_sdk_android} informa a versão mínima do Android, para que o pacote não precise lê-la dos arquivos do Android.
"""),
            ],
        ),
        File(
            path='analysis_options.yaml',
            title='analysis_options.yaml',
            lang='yaml',
            objective=r"""
O \code{analysis_options.yaml} configura o analisador estático do Dart, que examina o código sem executá-lo e aponta erros, avisos e desvios de estilo no editor e no comando \code{flutter analyze}.
""",
            trechos=[
                (1, 1, 'Regras recomendadas', r"""
A primeira linha inclui o conjunto de regras do pacote \code{flutter_lints}, mantido pela equipe do Flutter. Entre outras coisas, essas regras pedem \code{const} sempre que um objeto pode ser criado em tempo de compilação, o que evita reconstruções desnecessárias de widgets, e proíbem padrões que costumam esconder erros.
"""),
                (2, 6, 'Pastas fora da análise', r"""
A seção \code{analyzer} ajusta o comportamento do analisador. A lista \code{exclude} tira da análise a pasta \code{documentacao/}, que guarda uma cópia do código usada por esta documentação: sem a exclusão, o analisador apontaria cada problema duas vezes, uma no código real e outra na cópia.
"""),
                (7, 13, 'Avisos de recursos obsoletos', r"""
A partir do Flutter 3.47, a importação \code{package:flutter/material.dart} passou a ser marcada como obsoleta, em favor de um pacote separado chamado \code{material_ui}. O projeto mantém a importação tradicional para continuar compilando nas versões do Flutter instaladas nos laboratórios do curso. A linha \code{deprecated_member_use: ignore} silencia esse aviso, que apareceria em quase todos os arquivos; o comentário registra que os demais usos de recursos obsoletos foram conferidos à mão e onde a decisão está documentada.
"""),
            ],
        ),
    ],
)
