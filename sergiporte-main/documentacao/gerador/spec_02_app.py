from build import File, Section

SECTION = Section(
    title='Ponto de entrada, serviços e navegação',
    label='sec:app',
    intro=r"""
Quatro arquivos ligam as peças do aplicativo. O \code{main.dart} é o primeiro código executado. O \code{app/app.dart} define o widget raiz, que aplica o tema, mostra a abertura e decide a primeira tela. O \code{app/app_services.dart} monta, uma única vez, todos os objetos de que as telas precisam: o banco de dados, os repositórios e os serviços do aparelho. O \code{app/routes.dart} reúne as rotas de navegação.

\begin{figure}[H]
\centering
\begin{tikzpicture}[node distance=0.5cm,
  box/.style={draw=teal, rounded corners=1pt, fill=white, align=center, font=\footnotesize, inner sep=4pt, minimum height=0.95cm},
  arr/.style={-{Stealth[length=5pt]}, thick, color=black!65}]
  \node[box] (main) {\texttt{main()}\\[-1pt]{\scriptsize main.dart}};
  \node[box, right=of main] (app) {\texttt{SergiporteApp}\\[-1pt]{\scriptsize tema e abertura}};
  \node[box, right=of app] (splash) {\texttt{AnimatedSplashScreen}\\[-1pt]{\scriptsize espera \texttt{AppServices.open()}}};
  \node[box, above right=0.15cm and 0.9cm of splash] (onb) {\texttt{OnboardingScreen}\\[-1pt]{\scriptsize primeira vez}};
  \node[box, right=0.9cm of splash] (shell) {\texttt{ShellScreen}\\[-1pt]{\scriptsize demais vezes}};
  \node[box, below right=0.15cm and 0.9cm of splash] (err) {\texttt{StartupErrorScreen}\\[-1pt]{\scriptsize se houver erro}};
  \draw[arr] (main) -- (app);
  \draw[arr] (app) -- (splash);
  \draw[arr] (splash.east) -- (onb.west);
  \draw[arr] (splash) -- (shell);
  \draw[arr] (splash.east) -- (err.west);
\end{tikzpicture}
\caption{Caminho do código desde a abertura do aplicativo até a primeira tela.}
\label{fig:fluxo-app}
\end{figure}
""",
    files=[
        File(
            path='lib/main.dart',
            title='main.dart',
            objective=r"""
O \code{main.dart} contém a função \code{main()}, que o Dart executa primeiro, e a função \code{initialiseApp()}, o único lugar onde roda o trabalho de inicialização: abrir o banco de dados, aplicar as migrações e importar o catálogo quando a versão dele mudou. O arquivo também registra as licenças das fontes, mostradas na página de licenças do aplicativo.
""",
            trechos=[
                (1, 7, 'Importações', r"""
O arquivo importa três bibliotecas do Flutter: \code{foundation}, onde fica o registro de licenças; \code{services}, que dá acesso aos arquivos empacotados (\code{rootBundle}); e \code{widgets}, com \code{runApp}. Depois vêm o widget raiz e os serviços do aplicativo. Os caminhos relativos partem da pasta \code{lib}.
"""),
                (8, 12, 'Função main', r"""
A chamada \code{WidgetsFlutterBinding.ensureInitialized()} prepara a ligação entre o Flutter e o sistema operacional antes de qualquer outra coisa. Ela é obrigatória aqui porque a inicialização abre o banco de dados e lê arquivos empacotados antes de o primeiro widget ser desenhado.

Em seguida, \code{runApp} monta o widget raiz com dois argumentos. O primeiro, \code{initialiseApp()}, já \emph{chama} a função: a inicialização começa no mesmo instante em que o aplicativo abre, e o \code{Future} resultante é entregue à abertura. O segundo, \code{initialiseApp} sem parênteses, entrega a \emph{própria função}, para que a tela de erro possa tentar de novo.
"""),
                (13, 18, 'Função initialiseApp', r"""
A função devolve um \code{Future<AppServices>}: um valor que fica pronto no futuro e que, quando pronto, traz todos os serviços do aplicativo. O trabalho em si fica em \code{AppServices.open()} (Seção~\ref{arq:lib-app-app-services-dart}). O comentário registra a regra de projeto: a abertura espera a inicialização, nunca a animação, então um aparelho rápido não fica preso à animação inteira.
"""),
                (19, 32, 'Licenças das fontes', r"""
As duas fontes são distribuídas sob a licença SIL Open Font License, que exige que o texto da licença acompanhe o programa. A função \code{_registerFontLicences} acrescenta esses textos à página de licenças do Flutter, aberta em \emph{Perfil} › \emph{Sobre}. O \code{async*} cria um gerador assíncrono: cada \code{yield} entrega uma entrada, com o nome da fonte e o texto lido do arquivo \code{OFL.txt}. Os textos só são lidos quando alguém abre a página.
"""),
            ],
        ),
        File(
            path='lib/app/app.dart',
            title='app/app.dart',
            objective=r"""
O \code{app.dart} define \code{SergiporteApp}, o widget raiz. Ele cria o \code{MaterialApp} com o tema da marca e o idioma português, coloca a abertura animada como primeira tela e, quando a inicialização termina, troca a abertura pela tela certa: a apresentação na primeira vez, a estrutura com as abas nas demais e a tela de erro se algo falhar.
""",
            components=[
                (r'\code{SergiporteApp}', 'Classe', r'Widget raiz; recebe o \code{Future} da inicialização e a função para tentar de novo.'),
                (r'\code{_SergiporteAppState}', 'Classe', r'Guarda os serviços, a chave do navegador e o estado da apresentação.'),
                (r'\code{_prepare()}', 'Método', r'Espera os serviços e lê se a apresentação já foi vista.'),
                (r'\code{_onSplashFinished()}', 'Método', 'Escolhe a primeira tela quando a abertura termina.'),
                (r'\code{_retry()}', 'Método', 'Recomeça a inicialização depois de um erro.'),
                (r'\code{build()}', 'Método', r'Monta o \code{Provider} e o \code{MaterialApp}.'),
            ],
            trechos=[
                (1, 11, 'Importações', r"""
Além da biblioteca \code{material}, o arquivo importa as traduções dos componentes (\code{flutter_localizations}) e o \code{provider}. Depois vêm o tema, as quatro telas que podem aparecer no início, os serviços e as rotas.
"""),
                (12, 28, 'A classe SergiporteApp', r"""
\code{SergiporteApp} é um \code{StatefulWidget}, porque precisa guardar coisas que mudam: os serviços, quando ficam prontos, e a inicialização, quando é refeita. O campo \code{initialisation} é o trabalho que a abertura espera. O campo \code{retry} é opcional: a função que refaz o trabalho depois de um erro. O \code{createState} cria o objeto de estado, definido a seguir.
"""),
                (29, 40, 'Estado e preparação', r"""
O estado guarda quatro coisas. O \code{_holder} recebe os serviços quando eles ficam prontos; ele existe desde o início para poder ser oferecido às telas antes disso. A \code{_navigator} é uma chave global que dá acesso ao navegador do \code{MaterialApp} de fora dele. O \code{_onboardingDone} diz se a apresentação já foi vista. O \code{_ready} é o \code{Future} que a abertura espera; a palavra \code{late} adia o cálculo até o primeiro uso, quando \code{widget} já está disponível.

O método \code{_prepare} espera os serviços, guarda-os no \code{_holder} e consulta o perfil para saber se a apresentação já foi concluída. Os dois passos ficam dentro do mesmo \code{Future}, de modo que a abertura só termina com tudo pronto.
"""),
                (41, 53, 'A primeira tela', r"""
Quando a abertura termina, \code{_onSplashFinished} escolhe o destino. Se houve erro, ou se os serviços não ficaram prontos, vai para a tela de erro; se a apresentação já foi vista, vai para a \code{ShellScreen}, com as abas; caso contrário, para a apresentação. A variável \code{reduceMotion} lê a preferência de acessibilidade \emph{Remover animações} do aparelho; com ela ligada, a troca de tela é imediata. O \code{pushReplacement} substitui a abertura, de modo que o botão Voltar não retorna a ela.
"""),
                (54, 73, 'Tentar de novo', r"""
O \code{_retry} só age se uma função de nova tentativa foi fornecida. Ele cria um novo \code{_ready} dentro de \code{setState}, para que o widget seja reconstruído, e volta a mostrar a abertura, que passa a esperar a nova tentativa. O método \code{_splash} monta a abertura com o \code{Future} atual e com a função de término; ele é usado tanto na primeira abertura quanto na nova tentativa.
"""),
                (74, 91, 'Provider e MaterialApp', r"""
O \code{build} envolve todo o aplicativo num \code{Provider}, que deixa o \code{_holder} acessível a qualquer tela abaixo dele (Seção~\ref{arq:lib-app-routes-dart}). O \code{MaterialApp} fornece navegação, tema e textos padrão. As linhas 84 a 86 fixam o português do Brasil: \code{locale} escolhe o idioma, \code{supportedLocales} declara o único idioma suportado e \code{localizationsDelegates} carrega as traduções dos componentes, como o seletor de data. O \code{Builder} da linha 87 cria um \code{context} abaixo do \code{MaterialApp}, necessário para que a abertura encontre o tema e o navegador.
"""),
            ],
        ),
        File(
            path='lib/app/app_services.dart',
            title='app/app_services.dart',
            objective=r"""
O \code{app_services.dart} monta o grafo de objetos do aplicativo: abre o banco de dados, importa o catálogo, prepara a pasta das fotos e cria cada repositório com o que ele precisa. Isso acontece uma única vez, na inicialização. As telas recebem os serviços prontos, por meio do \code{Provider}, em vez de criá-los por conta própria; assim, todas usam a mesma conexão com o banco e os testes podem trocar qualquer peça.
""",
            components=[
                (r'\code{AppServices}', 'Classe', 'Reúne o banco de dados, os seis repositórios e os serviços do aparelho.'),
                (r'\code{AppServices.open()}', 'Método', 'Abre e prepara tudo na ordem certa.'),
                (r'\code{AppServicesHolder}', 'Classe', 'Guarda os serviços quando eles ficam prontos.'),
            ],
            params=[
                (r'\code{databaseFactory}', r'\code{DatabaseFactory?}', r'Fábrica do SQLite; os testes passam a versão para computador.'),
                (r'\code{databasePath}', r'\code{String?}', 'Caminho do banco; os testes usam um banco em memória.'),
                (r'\code{loadAsset}', r'\code{AssetTextLoader?}', r'Leitor dos arquivos do catálogo; padrão: \code{rootBundle.loadString}.'),
                (r'\code{documentsDirectory}', r'\code{Future<Directory> Function()?}', 'Pasta das fotos; os testes usam uma pasta temporária.'),
                (r'\code{picker}', r'\code{PhotoPicker?}', 'Seletor de fotos; os testes usam um falso.'),
                ('retorno', r'\code{Future<AppServices>}', 'Os serviços prontos para uso.'),
            ],
            trechos=[
                (1, 11, 'Importações', r"""
O \code{dart:io} fornece o tipo \code{Directory}. O \code{services} do Flutter dá acesso ao \code{rootBundle}, e o \code{sqflite}, ao tipo \code{Database}. As demais importações são as camadas de dados do próprio aplicativo: os repositórios e os serviços.
"""),
                (12, 41, 'Os campos de AppServices', r"""
A classe é um contêiner de objetos já prontos, todos \code{final}: depois de montada, nada é trocado. São onze campos:

\begin{itemize}
\item \code{database}: a conexão com o SQLite;
\item \code{catalogue}: pratos, municípios, festividades e referências;
\item \code{experiences}: o diário;
\item \code{passport}: XP, carimbos e medalhas;
\item \code{favourites} e \code{profile}: favoritos e apelido;
\item \code{userData}: apagar todos os dados da pessoa;
\item \code{photos} e \code{picker}: pasta das fotos e seletor de fotos;
\item \code{links}: abrir referências no navegador;
\item \code{changes}: o aviso de que os dados da pessoa mudaram, que faz as telas abertas se atualizarem.
\end{itemize}
"""),
                (42, 53, 'Abrir o banco e importar o catálogo', r"""
O método estático \code{open} é assíncrono e recebe parâmetros opcionais que só os testes usam; no aplicativo, todos ficam nulos e cada peça usa seu padrão. Primeiro ele abre o banco de dados, o que cria as tabelas na primeira vez (Seção~\ref{arq:lib-data-services-database-service-dart}). Depois roda o importador do catálogo, que só trabalha quando a versão dos arquivos JSON é diferente da que está no banco (Seção~\ref{arq:lib-data-services-seed-importer-dart}). O operador \code{??} escolhe o leitor dos testes, se houver, ou o \code{rootBundle}.
"""),
                (54, 72, 'Fotos e montagem dos repositórios', r"""
O serviço de fotos cria a pasta onde as fotos das experiências são guardadas. O objeto \code{changes} é criado uma única vez e entregue a todos os repositórios que alteram dados da pessoa, para que qualquer alteração avise as telas. Por fim, o construtor recebe cada peça; repare que vários repositórios compartilham o mesmo \code{db}, a mesma pasta de fotos e o mesmo \code{changes}. O \code{ExternalLinks} é \code{const} porque não guarda estado.
"""),
                (73, 90, 'O guardador dos serviços', r"""
O \code{AppServicesHolder} resolve um problema de ordem: o \code{Provider} precisa existir desde o início, mas os serviços só ficam prontos depois da abertura. O guardador começa vazio; \code{isReady} diz se já recebeu os serviços, e o \emph{getter} \code{services} lança um \code{StateError} com uma mensagem clara se alguém pedir os serviços cedo demais, em vez de deixar o erro aparecer longe da causa.
"""),
            ],
        ),
        File(
            path='lib/app/routes.dart',
            title='app/routes.dart',
            objective=r"""
O \code{routes.dart} reúne a navegação do aplicativo. Ele define \code{fadeRoute}, a transição por esmaecimento usada ao sair da abertura; a extensão \code{services}, um atalho para os serviços a partir de qualquer tela; e a classe \code{AppRoutes}, com uma função para abrir cada página de detalhe.
""",
            params=[
                (r'\code{page}', r'\code{Widget}', r'Tela de destino de \code{fadeRoute}.'),
                (r'\code{instant}', r'\code{bool}', r'Quando verdadeiro (movimento reduzido), a troca é imediata. Padrão: \code{false}.'),
                ('retorno', r'\code{PageRoute<T>}', r'Rota pronta para \code{Navigator.push} ou \code{pushReplacement}.'),
            ],
            trechos=[
                (1, 15, 'Importações', r"""
O arquivo usa a biblioteca \code{material}, o \code{provider}, as durações centralizadas em \code{motion_tokens.dart} (Seção~\ref{arq:lib-core-animations-motion-tokens-dart}), as telas de detalhe que as rotas abrem e os serviços.
"""),
                (16, 32, 'A rota de esmaecimento', r"""
A função é genérica em \code{T}, o tipo do valor que a tela pode devolver ao fechar. A duração é zero com \code{instant} e, nos demais casos, a definida nos tokens de movimento. \code{PageRouteBuilder} cria uma rota a partir de duas funções; a mesma duração vale para abrir e para fechar. O \code{pageBuilder} apenas devolve a tela de destino.
"""),
                (33, 45, 'A transição', r"""
O \code{transitionsBuilder} envolve a tela num \code{FadeTransition}, que controla sua opacidade. A animação da rota vai de 0 a 1 de forma linear; \code{CurveTween(curve: Curves.easeOut)} aplica uma curva que começa rápida e termina suave. Durante o esmaecimento, o símbolo das cinco estrelas voa da abertura para a tela inicial, porque as duas telas têm um \code{Hero} com a mesma etiqueta.
"""),
                (46, 51, 'Atalho para os serviços', r"""
Uma extensão acrescenta um \emph{getter} a todo \code{BuildContext}: com ela, qualquer tela escreve \code{context.services} para chegar aos repositórios. Por baixo, \code{Provider.of} procura o \code{AppServicesHolder} oferecido pelo widget raiz. O argumento \code{listen: false} diz que a tela não precisa ser reconstruída quando o guardador muda, porque ele nunca é trocado.
"""),
                (52, 88, 'As rotas das páginas de detalhe', r"""
\code{AppRoutes} é uma classe \code{abstract final}: não pode ser instanciada nem herdada, e serve só para agrupar funções estáticas. O método privado \code{_push} abre uma página no navegador \emph{raiz} (\code{rootNavigator: true}), por cima da estrutura com as abas; assim a página de detalhe ocupa a tela inteira e o botão Voltar retorna à aba de onde se veio. Cada função pública abre uma página: prato, município, festividade, nova experiência (com prato ou município já escolhidos), edição, uma experiência, o diário, os favoritos, as referências, a privacidade e o \emph{Sobre}. Concentrar as rotas aqui evita que as telas conheçam umas às outras.
"""),
                (89, 99, 'Abrir uma referência', r"""
O \code{openLink} abre o DOI ou o endereço de uma referência fora do aplicativo. O \code{ScaffoldMessenger} é obtido \emph{antes} da espera, porque depois dela a tela pode já ter sido fechada e o \code{context} não deve mais ser usado. Se o link não abrir, por exemplo sem internet ou sem navegador, aparece uma mensagem curta no rodapé, em vez de nada acontecer.
"""),
            ],
        ),
    ],
)
