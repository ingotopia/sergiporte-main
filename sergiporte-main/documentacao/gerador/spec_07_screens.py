from build import File, Section

TIMELINE_FIGURE = r"""
\begin{figure}[H]
\centering
\begin{tikzpicture}[x=0.0064cm, y=0.62cm]
  \foreach \t in {0,425,850,1275,1700} {
    \draw[black!18] (\t,0.45) -- (\t,-4.6);
    \node[font=\scriptsize, text=black!60] at (\t,-5.0) {\t};
  }
  \node[font=\scriptsize, text=black!60, anchor=west] at (1760,-5.0) {ms};
  \foreach \a/\b/\y/\n/\c in {0/1054/0/Estrelas (Reunir)/sgRed, 0/1275/-1/Mosaico/sgTerra, 850/1360/-2/``Sergi''/sgDark, 986/1496/-3/``porte.''/sgDark, 1326/1700/-4/Slogan/sgYellow} {
    \fill[\c] (\a,\y-0.28) rectangle (\b,\y+0.28);
    \node[anchor=east, font=\footnotesize] at (-40,\y) {\n};
    \node[anchor=west, font=\scriptsize, text=black!60] at (\b+20,\y) {\a--\b};
  }
\end{tikzpicture}
\caption{Linha do tempo da introdução da abertura (1,7\,s), com as fatias definidas em \texttt{motion\_tokens.dart}. As fatias se sobrepõem para que cada elemento comece antes de o anterior terminar.}
\label{fig:linha-tempo}
\end{figure}
"""

SITUATIONS_TABLE = r"""
{\small
\begin{longtable}{@{}L{\dimexpr 0.34\linewidth-0.68\tabcolsep\relax}L{\dimexpr 0.66\linewidth-1.32\tabcolsep\relax}@{}}
\toprule
\textbf{Situação} & \textbf{O que a abertura faz} \\
\midrule
\endfirsthead
\toprule
\textbf{Situação} & \textbf{O que a abertura faz} \\
\midrule
\endhead
\bottomrule
\endfoot
O aplicativo fica pronto durante a introdução & Comprime o restante da introdução em no máximo 260\,ms, proporcionalmente ao que falta, e fecha ao concluir. \\
A introdução termina e o aplicativo ainda carrega & Troca Reunir pela Ciranda, que gira em laço. \\
O aplicativo fica pronto durante a Ciranda & Conclui o ciclo atual em no máximo 220\,ms, o que devolve o símbolo ao repouso, e fecha. \\
Movimento reduzido & Mostra a composição final de imediato e fecha assim que o aplicativo fica pronto. \\
Erro na inicialização & Registra o erro, entrega-o a \code{onFinished} e fecha normalmente. \\
\end{longtable}
}
"""

SECTION = Section(
    title='Telas',
    label='sec:telas',
    intro=r"""
O incremento 1 tem duas telas. A abertura animada é definitiva: é a tela que o aplicativo mostra enquanto inicializa. A galeria de animações é uma tela de desenvolvimento, que reúne todos os movimentos da linguagem das estrelas e ocupa o lugar da tela inicial enquanto ela não existe.
""",
    files=[
        File(
            path='lib/ui/screens/splash/animated_splash_screen.dart',
            title='splash/animated_splash_screen.dart',
            objective=r"""
O arquivo define a abertura animada, mostrada depois da abertura nativa enquanto o aplicativo inicializa. Sobre o fundo vermelho, as quatro estrelas dos cantos chegam uma a uma, a central completa o símbolo, o logotipo sobe linha a linha e o slogan aparece; ao mesmo tempo, o mosaico se monta no canto superior direito (Figura~\ref{fig:linha-tempo}).

A regra mais importante da abertura é nunca atrasar o aplicativo por causa da animação. A tabela abaixo resume o comportamento em cada situação.
""" + TIMELINE_FIGURE + SITUATIONS_TABLE,
            params=[
                (r'\code{initialisation}', r'\code{Future<void>}', 'Trabalho de inicialização que a abertura espera.'),
                (r'\code{onFinished}', r'\code{ValueChanged<Object?>}', 'Chamada uma única vez no fim, com o erro da inicialização ou nulo.'),
                (r'\code{showMosaic}', r'\code{bool}', 'Mostra o mosaico. Padrão: verdadeiro.'),
            ],
            trechos=[
                (1, 12, 'Importações', r"""
A abertura reúne quase todo o incremento: as coreografias, as durações, as cores, a tipografia e os três widgets da marca (estrelas, mosaico e logotipo).
"""),
                (13, 31, 'Documentação', r"""
O comentário descreve a linha do tempo, tirada da seção do enunciado sobre a tela de abertura, e as três regras da tabela acima. Ele registra também o contrato de \code{onFinished}: a função recebe o erro da inicialização, ou nulo, é chamada uma única vez e cabe a quem chama decidir para onde ir.
"""),
                (32, 47, 'O widget e seus parâmetros', r"""
A abertura é um \code{StatefulWidget}, porque guarda controladores de animação e o estado da inicialização. \code{ValueChanged<Object?>} é o tipo do Flutter para uma função que recebe um valor e não devolve nada.
"""),
                (48, 54, 'Os dois controladores', r"""
A abertura usa dois controladores: \code{_intro}, de 1,7\,s, para a introdução, e \code{_waiting}, de 1,6\,s, para a Ciranda de espera. Com mais de um controlador, o estado precisa de \code{TickerProviderStateMixin}, que fornece vários relógios, em vez da versão \code{Single}, que fornece apenas um.
"""),
                (55, 65, 'As fatias da linha do tempo', r"""
Cada elemento da tela recebe a sua própria animação, derivada da introdução pelo método \code{drive} com uma \code{CurveTween}. O \code{Interval} de \code{motion_tokens.dart} funciona como curva: fora da fatia, a animação derivada fica em 0 (antes) ou em 1 (depois); dentro dela, vai de 0 a 1. Assim, um único controlador sincroniza estrelas, mosaico, as duas linhas do logotipo e o slogan.
"""),
                (66, 72, 'O estado da abertura', r"""
Seis variáveis acompanham a abertura: se a introdução já começou, se o movimento reduzido está ativo, se o aplicativo está pronto, se a Ciranda de espera está girando, se a abertura já terminou e qual erro, se houver, a inicialização produziu.
"""),
                (73, 92, 'Início: esperar a inicialização', r"""
Em \code{initState}, a abertura registra o ouvinte que observa o fim da introdução e começa a esperar o \code{Future} da inicialização. O método \code{then} recebe duas funções: a primeira, chamada quando a inicialização termina bem, avisa que o aplicativo está pronto sem erro; a segunda, chamada se houver erro, primeiro o registra com \code{FlutterError.reportError}, que mostra a exceção, o rastreamento da pilha e o contexto no console, e depois avisa que o aplicativo está pronto, entregando o erro.
"""),
                (93, 107, 'Início da introdução', r"""
A introdução começa em \code{didChangeDependencies}, e não em \code{initState}, porque só aqui é seguro ler o \code{MediaQuery}. A variável \code{_started} garante que isso aconteça uma única vez. Com movimento reduzido, o controlador salta direto para o fim (\code{value = 1.0}), e a composição final aparece imediatamente; nos demais casos, \code{forward} toca a introdução.
"""),
                (108, 119, 'Fim da introdução', r"""
Quando a introdução termina, há duas possibilidades. Se o aplicativo já está pronto, a abertura fecha. Se não está, e o movimento não é reduzido, a abertura passa a mostrar a Ciranda: \code{setState} marca a espera, o que faz a tela ser reconstruída com a nova coreografia, e \code{repeat} põe o controlador de espera em laço.
"""),
                (120, 146, 'O aplicativo ficou pronto', r"""
\code{_handleReady} é chamado uma única vez (a verificação de \code{_ready} impede repetições) e só se a tela ainda estiver montada. Depois de guardar o erro, ele decide conforme a fase da abertura:

\begin{itemize}
\item \textbf{movimento reduzido}: fecha de imediato;
\item \textbf{introdução em andamento}: comprime o restante com \code{animateTo(1.0)}, com duração de \(260\,\text{ms} \times (1 - v)\), em que \(v\) é o progresso atual. Se faltam 30\% da introdução, ela termina em 78\,ms. O fechamento acontece pelo ouvinte do fim da introdução, como diz o comentário;
\item \textbf{Ciranda girando}: leva o ciclo atual até o fim em \(220\,\text{ms} \times (1 - w)\), em que \(w\) é o progresso do ciclo. Como a Ciranda é um laço sem emenda, o fim do ciclo é o símbolo em repouso. \code{whenCompleteOrCancel} fecha a tela quando o movimento acaba;
\item \textbf{qualquer outro caso}: fecha.
\end{itemize}
"""),
                (147, 154, 'Fechamento', r"""
\code{_finish} garante que \code{onFinished} seja chamado uma única vez e só com a tela montada. A navegação fica a cargo de quem criou a abertura: no aplicativo, o \code{SergiporteApp} abre a galeria; na galeria, a demonstração volta para a própria galeria.
"""),
                (155, 161, 'Descarte', r"""
Os dois controladores são liberados quando a tela sai de cena.
"""),
                (162, 168, 'Tamanhos proporcionais à tela', r"""
Os tamanhos se adaptam à tela, com limites mínimo e máximo: o símbolo tem 26\% do menor lado da tela, entre 72 e 120 pixels lógicos; o logotipo tem 16\% da largura, entre 40 e 76; o mosaico ocupa um quadrado de 68\% da largura. \code{MediaQuery.sizeOf} lê apenas o tamanho da tela, o que evita reconstruções quando outras informações do \code{MediaQuery} mudam.
"""),
                (169, 180, 'Fundo vermelho e mosaico', r"""
O \code{Scaffold} pinta o fundo de vermelho. O \code{Stack} sobrepõe as camadas: primeiro o mosaico, preso ao canto superior direito com \code{Positioned}, e por cima o conteúdo. O mosaico recebe a sua fatia da linha do tempo como progresso.
"""),
                (181, 199, 'O símbolo, dentro do Hero', r"""
O \code{SafeArea} afasta o conteúdo das áreas ocupadas pelo sistema, como a barra de status e a barra de gestos. A coluna alinha tudo embaixo e à esquerda, como na composição do estudo de conceito.

O símbolo fica dentro de um \code{Hero} com a etiqueta comum e a animação de voo personalizada; quando a abertura fecha, ele voa até a barra superior da galeria. A coreografia e a animação mudam conforme a fase: Reunir com a fatia das estrelas durante a introdução, ou a Ciranda com o controlador de espera. As estrelas são creme sobre o vermelho.
"""),
                (200, 210, 'O logotipo', r"""
O espaço entre o símbolo e o logotipo é proporcional ao símbolo (32\%). O \code{FittedBox} com \code{BoxFit.scaleDown} reduz o logotipo se ele não couber na largura disponível, mas nunca o amplia. Cada linha do logotipo recebe a sua animação de entrada.
"""),
                (211, 232, 'O slogan', r"""
O slogan ``SEU PASSAPORTE DE SABORES'' aparece por esmaecimento com \code{FadeTransition}, comandado pela última fatia da linha do tempo. Ele usa a fonte dos textos em peso 700 e com espaçamento de 1,6 pixel entre as letras, que melhora a leitura de textos curtos em maiúsculas.
"""),
            ],
        ),
        File(
            path='lib/ui/screens/dev/animation_gallery_screen.dart',
            title='dev/animation_gallery_screen.dart',
            objective=r"""
O arquivo define a galeria de animações, uma tela de desenvolvimento que mostra cada movimento da linguagem das estrelas com botões para repeti-lo. Uma chave simula a preferência de movimento reduzido do sistema, o que permite conferir as alternativas sem mudar as configurações do aparelho. A galeria também abre a abertura animada com tempos de carregamento simulados. Ela ocupa o lugar da tela inicial até que esta exista.
""",
            components=[
                (r'\code{AnimationGalleryScreen}', 'Classe', 'A tela da galeria.'),
                (r'\code{_LoadingTime}', 'Enumeração', r'Tempos de carregamento simulados: imediato, 1,2\,s e 4\,s.'),
                (r'\code{_AnimationGalleryScreenState}', 'Classe', 'Estado: chave de movimento reduzido, contadores dos botões, nível e tempo simulado.'),
                (r'\code{_Section}', 'Classe', 'Bloco com título, descrição, demonstração, botões e rodapé.'),
                (r'\code{_Stage}', 'Classe', 'Fundo de cor chapada que emoldura cada demonstração.'),
                (r'\code{_SplashThumbnail}', 'Classe', 'Miniatura estática da composição da abertura.'),
                (r'\code{_StampDemo}', 'Classe', 'Demonstração do carimbo, com vibração no impacto.'),
            ],
            trechos=[
                (1, 14, 'Importações', r"""
Além da biblioteca \code{material}, a galeria importa \code{services}, que fornece a vibração do aparelho (\code{HapticFeedback}). As demais importações trazem a rota, o núcleo de animação, o tema, todos os widgets da marca e a abertura.
"""),
                (15, 24, 'A tela', r"""
O comentário explica o papel provisório da galeria. Ela é um \code{StatefulWidget} porque os botões alteram o que está na tela.
"""),
                (25, 34, 'Tempos de carregamento simulados', r"""
\code{_LoadingTime} é uma enumeração com campos, recurso do Dart chamado \emph{enhanced enum}: cada valor tem um rótulo, mostrado no botão, e uma duração. O construtor \code{const} recebe os dois campos. Os três valores correspondem às três situações da abertura: aplicativo pronto de imediato, pronto durante a introdução (1,2\,s) e pronto depois do fim da introdução (4\,s).
"""),
                (35, 43, 'Nomes dos níveis', r"""
A lista guarda os nomes dos cinco níveis do passaporte, definidos no enunciado, usados na demonstração da Constelação.
"""),
                (44, 50, 'Estado da galeria', r"""
O estado guarda a chave de movimento reduzido, três contadores que servem de gatilho para Reunir, Carimbar e Celebrar, o nível atual da Constelação (começa em 3) e o tempo de carregamento escolhido (1,2\,s por padrão). Incrementar um contador muda o \code{trigger} do reprodutor correspondente e reinicia a animação.
"""),
                (51, 69, 'Abrir a abertura animada', r"""
O \code{Navigator} é lido antes da navegação para poder ser usado depois, na função de fechamento. A transição é instantânea se a chave da galeria ou a preferência do aparelho pedirem movimento reduzido.

A abertura é empilhada dentro de um \code{MediaQuery} próprio, que copia o atual e sobrescreve \code{disableAnimations}: assim, a abertura enxerga a preferência simulada pela chave como se fosse a do sistema. A inicialização é um \code{Future.delayed} com o tempo escolhido; o comentário deixa claro que é apenas uma demonstração. Quando a abertura termina, \code{pop} volta à galeria.
"""),
                (70, 77, 'Movimento reduzido simulado', r"""
O \code{build} envolve a tela inteira num \code{MediaQuery} que liga \code{disableAnimations} quando o sistema ou a chave pedem movimento reduzido. Todos os reprodutores da galeria leem essa informação (Seção~\ref{arq:lib-ui-widgets-five-stars-symbol-dart}) e passam a usar as alternativas sem deslocamento.
"""),
                (78, 102, 'Barra superior', r"""
A barra superior usa o creme da marca, sem a tonalidade que o Material 3 aplica quando o conteúdo rola por baixo (\code{surfaceTintColor} e \code{scrolledUnderElevation}). O título combina o símbolo, dentro do \code{Hero} que recebe o voo vindo da abertura, e o texto ``Linguagem das estrelas''. O \code{Flexible} com \code{TextOverflow.ellipsis} corta o título com reticências em telas estreitas, em vez de estourar a barra.
"""),
                (103, 114, 'Lista e chave de movimento reduzido', r"""
O conteúdo é um \code{ListView}, que rola quando não cabe na tela. O primeiro item é um \code{SwitchListTile}, uma linha com título, subtítulo e chave; ao ser tocada, ela atualiza \code{_reduceMotion} com \code{setState}, e a tela é reconstruída com a nova preferência.
"""),
                (115, 144, 'Seção Abertura', r"""
A demonstração da abertura mostra a miniatura estática da composição sobre fundo vermelho. Os botões são um \code{SegmentedButton}, que escolhe um entre os três tempos simulados, e o botão \emph{Ver abertura}. O \code{SegmentedButton} recebe os segmentos gerados por um \emph{collection for} sobre os valores da enumeração, o conjunto com o valor selecionado e a função que atualiza a escolha.
"""),
                (145, 166, 'Seção Reunir', r"""
Reunir é tocado por um reprodutor de 120 pixels, com estrelas creme sobre vermelho. O botão \emph{Repetir} incrementa o contador, o que reinicia o movimento.
"""),
                (167, 199, 'Seção Ciranda', r"""
A Ciranda aparece em três situações: um indicador grande sobre branco quente, outro sobre vermelho e um pequeno, de 22 pixels, ao lado do texto ``Carregando receitas\ldots'', que mostra o indicador dentro de uma linha de texto. Toda a seção é \code{const}, porque nada nela depende do estado: os indicadores animam sozinhos.
"""),
                (200, 216, 'Seção Pulso', r"""
O Pulso é tocado em laço por um reprodutor de 72 pixels. Para movimento reduzido, o reprodutor recebe a variante que só muda a opacidade, com ciclo mais lento.
"""),
                (217, 232, 'Seção Carimbar', r"""
A demonstração do carimbo fica num widget próprio, \code{_StampDemo}, que recebe o contador como gatilho. O botão \emph{Carimbar} incrementa o contador.
"""),
                (233, 256, 'Seção Celebrar', r"""
Celebrar usa o vermelho escuro como fundo, estrelas creme e a central em amarelo, que se destaca quando as outras se afastam. Com \code{autoplay: false}, a animação não toca quando a galeria abre; ela espera o primeiro toque no botão.
"""),
                (257, 293, 'Seção Constelação', r"""
A Constelação recebe o nível atual como número de estrelas acesas e também como gatilho: a cada mudança de nível, a estrela nova é revelada. O rótulo de acessibilidade descreve o nível por extenso, por exemplo ``Nível 3 de 5: Explorador sergipano'', e um texto repete a informação na tela. A interpolação \texttt{\$\_level} insere o valor da variável no texto.

O botão \emph{Subir de nível} fica desabilitado no nível 5 e \emph{Recomeçar} no nível 1: no Flutter, um botão com \code{onPressed} nulo é desenhado como desabilitado e não responde ao toque.
"""),
                (294, 315, 'Seção Marca e títulos', r"""
A última seção mostra o símbolo ao lado do logotipo e um título de exemplo, ``Sergipe tem muito sabor.'', na fonte dos títulos. A descrição registra que a Lexend Exa é provisória, no lugar da fonte do cartaz da Casa Baru.
"""),
                (316, 326, 'Mosaico de encerramento', r"""
A lista termina com uma faixa de mosaico sobre o fundo creme, com a paleta para fundos claros e outra semente (11), que gera uma composição diferente da abertura.
"""),
                (327, 341, 'Bloco de seção: parâmetros', r"""
\code{_Section} padroniza a apresentação de cada movimento: título, descrição, a demonstração (\code{stage}), uma lista opcional de botões e um rodapé opcional.
"""),
                (342, 373, 'Bloco de seção: montagem', r"""
O título usa o estilo \code{headlineMedium} e a descrição, \code{bodyMedium}, ambos do tema. Os botões entram apenas se existirem: o \code{if} dentro da lista, combinado com o operador de espalhamento \code{...}, insere vários widgets de uma vez (o espaçamento e o \code{Wrap}). O \code{Wrap} distribui os botões em linha e quebra para a linha seguinte quando falta espaço. O rodapé segue o mesmo padrão; o \code{!} afirma ao Dart que \code{footer} não é nulo naquele ponto.
"""),
                (374, 392, 'Fundo das demonstrações', r"""
\code{_Stage} é um bloco de cor chapada, com altura mínima de 180 pixels lógicos e conteúdo centralizado, que segue a estética de blocos de cor das referências visuais.
"""),
                (393, 428, 'Miniatura da abertura', r"""
\code{_SplashThumbnail} reproduz a composição da abertura em tamanho reduzido e parada: o mosaico completo no canto superior direito, deslocado 24 pixels para fora (o \code{Stack} corta o que excede seus limites), e o símbolo e o logotipo creme no canto inferior esquerdo.
"""),
                (429, 472, 'Demonstração do carimbo', r"""
\code{_StampDemo} desenha o anel do carimbo, um círculo com borda vermelha de 3 pixels, e dentro dele o reprodutor de Carimbar, que só toca quando o contador muda. A marca de tempo fica no instante do impacto, lido da própria coreografia, e chama \code{HapticFeedback.lightImpact()}, uma vibração leve, quando o carimbo toca o papel; em aparelhos sem vibração, a chamada não faz nada. O texto abaixo convida a tocar em \emph{Carimbar} e, depois do primeiro carimbo, mostra a mensagem prevista no enunciado: ``Mais um sabor na sua história!''.
"""),
            ],
        ),
    ],
)
