from build import File, Section

GEOMETRY_FIGURE = r"""
\begin{figure}[H]
\centering
\begin{tikzpicture}[x=5.2cm,y=5.2cm]
  \draw[black!35, dashed] (-0.5,-0.5) rectangle (0.5,0.5);
  \draw[black!30] (0,0) circle (0.5374);
  \draw[black!45,-{Stealth[length=4pt]}] (-0.66,0) -- (0.66,0) node[right,font=\scriptsize]{$x$};
  \draw[black!45,-{Stealth[length=4pt]}] (0,0.66) -- (0,-0.66) node[below,font=\scriptsize]{$y$};
  \node[star,star points=5,star point ratio=2.5,fill=sgRed,inner sep=0pt,minimum size=2.184cm] at (0,0) {};
  \foreach \x/\y/\n in {-0.38/0.38/0, 0.38/0.38/1, 0.38/-0.38/2, -0.38/-0.38/3} {
    \node[star,star points=5,star point ratio=2.5,fill=sgRed,inner sep=0pt,minimum size=1.248cm] at (\x,\y) {};
    \node[font=\small\bfseries, text=teal] at (\x+0.15*\x/0.38,\y+0.15*\y/0.38) {\n};
  }
  \node[font=\small\bfseries, text=teal] at (0.12,-0.2) {4};
  \draw[teal,|-|] (0,0.56) -- node[above,font=\scriptsize]{0,38} (0.38,0.56);
  \draw[teal,|-|] (-0.56,0) -- node[left,font=\scriptsize]{0,38} (-0.56,0.38);
  \draw[teal,-{Stealth[length=4pt]}] (0,0) -- node[pos=0.62,above left=-2pt,font=\scriptsize]{$R$} (0.38,-0.38);
  \node[font=\scriptsize, text=black!60, anchor=north east] at (0.5,-0.5) {lado do quadrado = 1};
\end{tikzpicture}
\caption{Geometria do símbolo em unidades do símbolo. Os números indicam a ordem das estrelas usada por todas as coreografias. O eixo $y$ cresce para baixo, como na tela. A circunferência tem raio $R = 0{,}38\sqrt{2} \approx 0{,}537$.}
\label{fig:geometria}
\end{figure}
"""

SECTION = Section(
    title='Núcleo da linguagem de animação',
    label='sec:animacao',
    intro=r"""
A ideia central do incremento é uma linguagem de animação única: as cinco estrelas se movem individualmente e, juntas, formam o símbolo do Sergiporte. A mesma linguagem serve à abertura, aos indicadores de carregamento, aos carimbos do passaporte, às medalhas e aos níveis.

O código separa o problema em três camadas, todas na pasta \code{lib/core/animations}:

\begin{enumerate}
\item \textbf{Geometria e estado} (\code{star_geometry.dart} e \code{star_pose.dart}): onde fica cada estrela no símbolo em repouso e como descrever o estado de uma estrela num instante.
\item \textbf{Coreografias} (\code{choreographies.dart}): cada movimento é uma função pura que recebe o progresso \(t\), de 0 a 1, e devolve as poses das cinco estrelas. Uma função pura não guarda estado nem depende do relógio; para o mesmo \(t\), devolve sempre o mesmo resultado. Isso torna os movimentos fáceis de testar e de reaproveitar.
\item \textbf{Desenho} (\code{five_stars_painter.dart}): um único \code{CustomPainter} desenha as cinco estrelas na tela a partir das poses.
\end{enumerate}

O relógio fica fora dessas camadas: são os widgets (Seção~\ref{sec:widgets}) que criam um \code{AnimationController}, o objeto do Flutter que avança um número de 0 a 1 ao longo de uma duração, e o entregam ao pintor. As durações estão centralizadas em \code{motion_tokens.dart}. Nenhum GIF, vídeo ou biblioteca de animação externa é usado \citep{flutteranim}.
""",
    files=[
        File(
            path='lib/core/animations/motion_tokens.dart',
            title='motion_tokens.dart',
            objective=r"""
O arquivo reúne as durações e a linha do tempo da abertura usadas por todas as animações. Manter os números num só lugar garante que a abertura, a galeria, os testes e a prévia em HTML usem os mesmos valores.
""",
            components=[
                (r'\code{gather}, \code{orbitCycle}, \code{pulseCycle}', 'Constantes', r'Durações de Reunir (1,1\,s), de um ciclo da Ciranda (1,6\,s) e de um ciclo do Pulso (1,4\,s).'),
                (r'\code{pulseCycleReduced}', 'Constante', r'Ciclo mais lento do Pulso com movimento reduzido (2,2\,s).'),
                (r'\code{stamp}, \code{celebrate}, \code{levelUp}', 'Constantes', r'Carimbar (0,9\,s), Celebrar (1,1\,s) e o acender de uma estrela da Constelação (0,65\,s).'),
                (r'\code{splashIntro}', 'Constante', r'Introdução completa da abertura (1,7\,s).'),
                (r'\code{fastForward}, \code{settleLoop}', 'Constantes', r'Tempo máximo para concluir a introdução (260\,ms) e para levar a Ciranda ao repouso (220\,ms).'),
                (r'\code{routeFade}', 'Constante', r'Esmaecimento entre telas (420\,ms).'),
                (r'\code{splashStars} a \code{splashTagline}', 'Intervalos', 'Fatias da introdução reservadas a cada elemento da abertura.'),
            ],
            trechos=[
                (1, 2, 'Importação', r"""
A biblioteca \code{animation} do Flutter fornece \code{Interval} e \code{Curves}.
"""),
                (3, 7, 'A classe SergiporteMotion', r"""
A documentação lembra que estes números precisam coincidir com os de \code{docs/animation_language.md} e da prévia interativa. A classe é \code{abstract final}: serve apenas para agrupar as constantes.
"""),
                (8, 28, 'Durações dos movimentos', r"""
Cada constante é um \code{Duration}, o tipo do Dart para intervalos de tempo. Reunir dura 1,1\,s, tempo suficiente para acompanhar as quatro estrelas chegando uma a uma sem tornar a espera cansativa. A Ciranda e o Pulso são laços: a duração é a de um ciclo, que se repete enquanto o carregamento durar. O Pulso reduzido é mais lento (2,2\,s) porque, sem movimento, uma mudança de brilho lenta é mais calma para quem pediu menos animação. Carimbar, Celebrar e o acender de um nível são movimentos curtos, de resposta a uma ação.
"""),
                (29, 41, 'Durações da abertura e da navegação', r"""
A introdução completa da abertura dura 1,7\,s. As duas constantes seguintes formalizam a regra de não atrasar o aplicativo: quando o aplicativo fica pronto antes do fim da introdução, o restante é comprimido em no máximo 260\,ms, e nunca esticado; quando a Ciranda está girando, ela volta ao repouso em no máximo 220\,ms. A transição entre telas dura 420\,ms.
"""),
                (42, 51, 'Linha do tempo da abertura', r"""
Um \code{Interval} recorta uma fatia da animação principal, expressa como fração de 0 a 1, e pode aplicar uma curva própria dentro dela. Com a introdução de 1,7\,s, as fatias correspondem a: estrelas de 0 a 1.054\,ms; mosaico de 0 a 1.275\,ms; primeira linha do logotipo (``Sergi'') de 850 a 1.360\,ms; segunda linha (``porte.'') de 986 a 1.496\,ms; slogan de 1.326 a 1.700\,ms. A sobreposição das fatias faz cada elemento começar antes de o anterior terminar, o que dá continuidade ao conjunto. A Figura~\ref{fig:linha-tempo} mostra essa linha do tempo.
"""),
            ],
        ),
        File(
            path='lib/core/animations/five_stars/star_geometry.dart',
            title='five_stars/star_geometry.dart',
            objective=r"""
O arquivo descreve a geometria do símbolo: quatro estrelas menores ao redor de uma estrela central maior, como as cinco estrelas da bandeira de Sergipe. Ele define as medidas do símbolo em repouso e constrói o contorno de uma estrela de cinco pontas.

Todas as medidas estão em \emph{unidades do símbolo}: 1,0 é o lado do quadrado que contém o símbolo inteiro, e a origem \((0, 0)\) é o centro desse quadrado. O pintor converte essas unidades em pixels no momento de desenhar, de modo que o símbolo pode ter qualquer tamanho. A Figura~\ref{fig:geometria} resume as medidas.
""" + GEOMETRY_FIGURE,
            components=[
                (r'\code{FiveStarsLayout}', 'Classe', 'Medidas do símbolo e funções auxiliares.'),
                (r'\code{cornerOffset}', 'Constante', r'Distância de cada estrela do canto ao centro, em cada eixo: 0,38.'),
                (r'\code{outerStarRadius}, \code{centreStarRadius}', 'Constantes', r'Raios das estrelas dos cantos (0,12) e da central (0,21).'),
                (r'\code{innerRadiusRatio}', 'Constante', r'Raio interno de cada estrela, em fração do raio externo: 0,40.'),
                (r'\code{ringRadius}, \code{ringAngles}', 'Constantes', 'Raio e ângulos da circunferência que passa pelas quatro estrelas dos cantos.'),
                (r'\code{restPositions}', 'Constante', 'Posição de repouso de cada estrela.'),
                (r'\code{radiusOf()}, \code{outwardDirection()}', 'Funções', 'Raio de uma estrela e direção do centro para ela.'),
                (r'\code{unitStarVertices()}', 'Função', 'Os dez vértices de uma estrela de raio 1.'),
                (r'\code{buildUnitStarPath()}', 'Função', r'O contorno fechado (\code{Path}) desses vértices.'),
            ],
            trechos=[
                (1, 4, 'Importações', r"""
A biblioteca \code{dart:math}, com o prefixo \code{math}, fornece \code{pi}, \code{sqrt2}, seno e cosseno. A biblioteca \code{widgets} fornece \code{Offset}, um par de coordenadas, e \code{Path}, um contorno desenhável.
"""),
                (5, 15, 'Documentação e ordem das estrelas', r"""
O comentário registra de onde vêm as proporções: elas foram medidas no estudo de conceito do autor, com as estrelas dos cantos afastadas 0,38 do centro em cada eixo. O comentário cita estrelas dos cantos com 59\% do tamanho da central; com os valores das constantes, a razão é \(0{,}12 / 0{,}21 \approx 0{,}57\). O que vale no desenho são as constantes. Ele fixa também a ordem das estrelas, válida em todo o código: 0 no canto superior esquerdo, 1 no superior direito, 2 no inferior direito e 3 no inferior esquerdo, no sentido horário, e 4 no centro.
"""),
                (16, 30, 'Medidas do símbolo', r"""
As constantes guardam as medidas da Figura~\ref{fig:geometria}. O raio de uma estrela é o raio da circunferência que passa pelas suas cinco pontas (circunraio). O raio interno, que passa pelos cinco vértices entre as pontas, vale 40\% do externo; esse valor deixa as estrelas com pontas firmes, nem finas demais nem arredondadas.
"""),
                (31, 42, 'A circunferência das estrelas dos cantos', r"""
As quatro estrelas dos cantos estão sobre uma circunferência centrada na origem. Como cada uma está a 0,38 do centro nos dois eixos, o raio dessa circunferência é a diagonal de um quadrado de lado 0,38 (Equação~\ref{eq:raio-anel}):

\begin{equation}\label{eq:raio-anel}
R = 0{,}38\,\sqrt{2} \approx 0{,}537
\end{equation}

Os ângulos das estrelas sobre a circunferência são \(-3\pi/4\), \(-\pi/4\), \(\pi/4\) e \(3\pi/4\). Na tela, o eixo \(y\) cresce para baixo; por isso um ângulo crescente gira no sentido horário, e \(-3\pi/4\) aponta para o canto superior esquerdo. A Ciranda usa esses ângulos para girar as estrelas ao redor do centro.
"""),
                (43, 51, 'Posições de repouso', r"""
A lista \code{restPositions} dá a posição de cada estrela, na ordem 0 a 4, com o símbolo parado. O \code{Offset.zero} da última posição é o centro.
"""),
                (52, 64, 'Raio e direção de uma estrela', r"""
A função \code{radiusOf} devolve o raio da central ou o dos cantos conforme o índice; a sintaxe \code{=>} é a forma curta de uma função com uma única expressão. A função \code{outwardDirection} devolve o vetor unitário que aponta do centro para a estrela: divide a posição pelo seu comprimento (\code{distance}). Para a estrela central, cuja posição é a origem, a divisão por zero é evitada devolvendo \code{Offset.zero}. As coreografias usam essa direção para empurrar as estrelas para fora, como na ``respiração'' do fim de Reunir.
"""),
                (65, 78, 'Vértices de uma estrela de cinco pontas', r"""
Uma estrela de cinco pontas tem dez vértices, que alternam entre as pontas, no raio externo, e os cantos internos, no raio interno. A função os calcula com coordenadas polares (Equação~\ref{eq:vertices}):

\begin{equation}\label{eq:vertices}
P_k = r_k\,\bigl(\cos\theta_k,\ \sin\theta_k\bigr),\qquad
\theta_k = -\frac{\pi}{2} + \frac{k\pi}{5},\qquad
r_k = \begin{cases} 1, & k \text{ par}\\ \rho, & k \text{ ímpar}\end{cases}
\end{equation}

Sendo:

\(k\): índice do vértice, de 0 a 9;

\(\theta_k\): ângulo do vértice; os vértices ficam espaçados de \(\pi/5\) (36°), e o primeiro está em \(-\pi/2\), o que faz a estrela apontar para cima na tela;

\(\rho\): razão entre os raios interno e externo, \code{innerRadiusRatio} (0,40).

A lista é construída com um laço \code{for} dentro do literal de lista, um recurso do Dart chamado \emph{collection for}. A estrela tem raio 1 e centro na origem; o pintor a posiciona, gira e amplia com transformações da tela.
"""),
                (79, 85, 'Contorno fechado', r"""
\code{buildUnitStarPath} cria um \code{Path} e acrescenta o polígono dos dez vértices; o segundo argumento (\code{true}) fecha o contorno, ligando o último vértice ao primeiro. O operador \code{..} (cascata) chama \code{addPolygon} sobre o \code{Path} recém-criado e devolve o próprio \code{Path}.
"""),
            ],
        ),
        File(
            path='lib/core/animations/five_stars/star_pose.dart',
            title='five_stars/star_pose.dart',
            objective=r"""
O arquivo define \code{StarPose}, o estado de uma estrela num instante: posição, escala, rotação, opacidade e preenchimento. Toda coreografia devolve uma lista de cinco \code{StarPose}, e o pintor desenha exatamente o que essas poses descrevem.
""",
            params=[
                (r'\code{position}', r'\code{Offset}', r'Centro da estrela, em unidades do símbolo. Padrão: origem.'),
                (r'\code{scale}', r'\code{double}', 'Multiplicador do raio de repouso. Padrão: 1.'),
                (r'\code{rotation}', r'\code{double}', 'Rotação em radianos; 0 aponta para cima. Padrão: 0.'),
                (r'\code{opacity}', r'\code{double}', 'Opacidade geral, de 0 a 1. Padrão: 1.'),
                (r'\code{fill}', r'\code{double}', 'Preenchimento: 1 desenha a estrela cheia, 0 só o contorno. Padrão: 1.'),
            ],
            trechos=[
                (1, 2, 'Importação', r"""
A biblioteca \code{widgets} fornece \code{Offset} e a anotação \code{@immutable}.
"""),
                (3, 13, 'Classe e construtor', r"""
A anotação \code{@immutable} indica que um \code{StarPose} nunca muda depois de criado; o analisador avisa se algum campo deixar de ser \code{final}. O construtor é \code{const} e todos os parâmetros têm valor padrão, de modo que \code{StarPose()} já descreve uma estrela parada no centro, com tamanho normal, cheia e visível.
"""),
                (14, 29, 'Os cinco campos', r"""
Cada campo corresponde a uma das cinco propriedades da tabela de parâmetros. Sobre a rotação, o comentário registra uma propriedade útil: como a estrela tem simetria de ordem 5, girá-la por qualquer múltiplo de 72° (\(2\pi/5\)) produz a mesma imagem. As coreografias que terminam em repouso usam isso: basta que a rotação final seja um múltiplo de \(2\pi/5\). O preenchimento permite à Constelação desenhar estrelas vazadas para os níveis ainda não alcançados.
"""),
                (30, 45, 'Cópia com alterações', r"""
Como a pose é imutável, mudar uma propriedade significa criar uma pose nova. O método \code{copyWith} faz isso: copia todos os campos e troca apenas os que forem informados. O operador \code{??} usa o valor atual quando o parâmetro é nulo. O Pulso e a Constelação partem das poses de repouso e mudam só a opacidade, a escala ou o preenchimento.
"""),
                (46, 58, 'Igualdade e código de hash', r"""
Por padrão, dois objetos Dart só são iguais se forem o mesmo objeto na memória. A sobrescrita de \code{==} compara o conteúdo: duas poses são iguais quando os cinco campos coincidem. O \code{hashCode} precisa ser coerente com a igualdade, e \code{Object.hash} o calcula a partir dos mesmos campos. Os testes usam essa igualdade para comparar poses.
"""),
                (59, 65, 'Representação em texto', r"""
O \code{toString} gera uma descrição legível, com três casas decimais, usada nas mensagens de falha dos testes. A interpolação \texttt{\$\{...\}} insere o valor de uma expressão dentro do texto.
"""),
            ],
        ),
        File(
            path='lib/core/animations/five_stars/choreographies.dart',
            title='five_stars/choreographies.dart',
            objective=r"""
O arquivo contém as seis coreografias da linguagem de animação: Reunir, Ciranda, Pulso, Carimbar, Celebrar e Constelação, além de uma coreografia de repouso. Cada uma é uma subclasse de \code{StarChoreography} e implementa um único método, \code{posesAt(t)}, que devolve as poses das cinco estrelas para o progresso \(t \in [0, 1]\).
""",
            components=[
                (r'\code{kFifthTurn}, \code{kRestPoses}', 'Constantes', r'Um quinto de volta (\(2\pi/5\)) e as poses do símbolo em repouso.'),
                (r'\code{StarChoreography}', 'Classe abstrata', r'Contrato de toda coreografia: \code{posesAt(t)} e \code{isLoop}.'),
                (r'\code{RestChoreography}', 'Classe', 'Símbolo parado.'),
                (r'\code{GatherFlight}', 'Classe', 'Trajeto de uma estrela de canto em Reunir.'),
                (r'\code{GatherChoreography}', 'Classe', 'Reunir: as estrelas chegam uma a uma e formam o símbolo.'),
                (r'\code{OrbitChoreography}', 'Classe', 'Ciranda: laço de carregamento em que as estrelas giram ao redor do centro.'),
                (r'\code{PulseChoreography}', 'Classe', 'Pulso: as estrelas acendem em sequência, sem se deslocar.'),
                (r'\code{StampChoreography}', 'Classe', 'Carimbar: o símbolo cai como um carimbo.'),
                (r'\code{CelebrateChoreography}', 'Classe', 'Celebrar: explosão e retorno das estrelas dos cantos.'),
                (r'\code{ConstellationChoreography}', 'Classe', 'Constelação: os cinco níveis do passaporte.'),
                (r'\code{_clamp01()}, \code{_unit()}, \code{_lerp()}', 'Funções', 'Limite a [0, 1], janela de tempo e interpolação linear.'),
                (r'\code{_quadratic()}, \code{_rotate()}, \code{_groupPose()}', 'Funções', 'Curva de Bézier, rotação de um ponto e pose de uma estrela dentro do grupo.'),
            ],
            before=r"""
\subsubsection{Funções auxiliares usadas pelas coreografias}

Todas as coreografias combinam quatro operações, definidas no fim do arquivo. A primeira recorta uma janela da linha do tempo: dado o progresso \(t\) e uma janela \([a, b]\), ela devolve quanto da janela já passou, limitado entre 0 e 1 (Equação~\ref{eq:janela-tempo}):

\begin{equation}\label{eq:janela-tempo}
u(t;\,a,\,b) = \min\!\left(1,\ \max\!\left(0,\ \frac{t - a}{b - a}\right)\right)
\end{equation}

A segunda interpola linearmente entre dois valores (Equação~\ref{eq:lerp}):

\begin{equation}\label{eq:lerp}
\operatorname{lerp}(a,\, b,\, \tau) = a + (b - a)\,\tau
\end{equation}

A terceira descreve uma curva de Bézier quadrática, usada nos trajetos curvos de Reunir (Equação~\ref{eq:bezier}):

\begin{equation}\label{eq:bezier}
B(\tau) = (1 - \tau)^2\,P_0 + 2\,(1 - \tau)\,\tau\,C + \tau^2\,P_1,\qquad \tau \in [0, 1]
\end{equation}

Sendo:

\(P_0\) e \(P_1\): pontos inicial e final da curva;

\(C\): ponto de controle, que ``puxa'' a curva sem que ela passe por ele.

A quarta é a família de curvas de aceleração do Flutter (\code{Curves}), que transformam um progresso linear em um progresso acelerado ou desacelerado: \code{easeOut} e \code{easeOutCubic} começam rápido e desaceleram; \code{easeInCubic} começa devagar e acelera; \code{easeInOutCubic} acelera e depois desacelera; \code{easeOutBack} ultrapassa um pouco o valor final e volta, como uma mola.
""",
            trechos=[
                (1, 7, 'Importações', r"""
O arquivo usa \code{dart:math} para as funções trigonométricas e a exponencial, a biblioteca \code{widgets} para \code{Offset} e \code{Curves}, e os dois arquivos anteriores.
"""),
                (8, 10, 'Um quinto de volta', r"""
\code{kFifthTurn} vale \(2\pi/5\) radianos (72°). Girar uma estrela por esse ângulo não muda sua imagem, como explicado em \code{StarPose}. O prefixo \code{k} é uma convenção do Flutter para constantes globais.
"""),
                (11, 27, 'Poses de repouso', r"""
\code{kRestPoses} é a lista constante com as cinco poses do símbolo parado: as quatro estrelas dos cantos nas posições de \code{FiveStarsLayout} e a central na origem (\code{StarPose()} usa todos os valores padrão). Por ser \code{const}, a lista é criada uma única vez e compartilhada por todas as coreografias.
"""),
                (28, 43, 'O contrato de uma coreografia', r"""
\code{StarChoreography} é uma classe abstrata: não pode ser usada diretamente, apenas estendida. Ela exige um único método, \code{posesAt(t)}, que recebe o progresso e devolve as cinco poses. O comentário de documentação resume o princípio da linguagem de animação: a coreografia é pura e sem estado, os widgets a acionam com um \code{Animation} e desenham o resultado, e por isso o mesmo movimento serve em qualquer parte do aplicativo.

A propriedade \code{isLoop} indica se a primeira e a última imagem coincidem. Quando isso acontece, a animação pode se repetir sem um salto visível na emenda; por padrão, uma coreografia não é um laço.
"""),
                (44, 51, 'Coreografia de repouso', r"""
\code{RestChoreography} devolve sempre as poses de repouso, qualquer que seja \(t\). Ela é usada para desenhar o símbolo parado, por exemplo na barra superior da galeria.
"""),
                (52, 76, 'O trajeto de uma estrela em Reunir', r"""
\code{GatherFlight} guarda os dados do trajeto de uma estrela de canto: o ponto de partida (\code{from}), o ponto de controle da curva de Bézier (\code{control}), a rotação inicial, que se desfaz até zero na chegada, e a fatia da linha do tempo que a estrela usa (\code{begin} e \code{end}). O ponto final não é guardado porque é sempre a posição de repouso da estrela.
"""),
                (77, 89, 'Reunir: documentação e parâmetros', r"""
A coreografia Reunir é a da abertura e a do fim de um carregamento. O comentário a descreve: as quatro estrelas dos cantos chegam uma depois da outra por trajetos curvos, girando até seus lugares; então a estrela central aparece, e as estrelas dos cantos dão uma pequena respiração para fora enquanto a composição se acomoda. Todos os parâmetros têm valores padrão, ajustados na prévia interativa.
"""),
                (90, 121, 'Os quatro trajetos padrão', r"""
Cada estrela parte de fora do símbolo, em um lado diferente: a 0 vem da esquerda, a 1 de cima, a 2 da direita e a 3 de baixo. Os pontos de controle ficam do lado de fora dos cantos, o que curva os trajetos e faz as estrelas chegarem ``rodando'' ao redor do símbolo. As rotações iniciais alternam entre \(-0{,}8\pi\) e \(0{,}8\pi\) (144°), de modo que estrelas vizinhas giram em sentidos opostos.

As fatias da linha do tempo começam a cada 0,07 e duram 0,58: a estrela 0 ocupa de 0 a 0,58, a 1 de 0,07 a 0,65, a 2 de 0,14 a 0,72 e a 3 de 0,21 a 0,79. Com a abertura de 1,7\,s ocupando as estrelas por 62\% do tempo, cada estrela leva cerca de 0,6\,s para chegar, e elas partem com cerca de 74\,ms de diferença.
"""),
                (122, 140, 'Os parâmetros de Reunir', r"""
O parâmetro \code{spread} reduz a distância percorrida: com valores menores que 1, as estrelas partem mais perto do símbolo, o que convém em tamanhos pequenos e em telas cheias. \code{startScale} é o tamanho de uma estrela quando aparece (35\% do final). \code{centreBegin} é o instante em que a estrela central começa a surgir (0,52), e \code{settleBegin}, o instante em que começa a respiração final (0,78), cuja amplitude é \code{settleAmplitude} (0,035 unidade do símbolo).
"""),
                (141, 163, 'Reunir: as estrelas dos cantos', r"""
O método começa limitando \(t\) a \([0, 1]\). A respiração final é calculada uma vez para todas as estrelas como \(s = A \sin\bigl(\pi\,u(t;\,0{,}78,\,1)\bigr)\): ela sobe e desce suavemente entre 0,78 e 1, e é zero no fim.

Para cada estrela de canto \(i\), \code{u} mede quanto de sua fatia já passou, e \code{travel} aplica a curva \code{easeOutCubic}, que faz a estrela chegar desacelerando. Os pontos de partida e de controle são aproximados do destino pelo fator \code{spread}. A pose é então:

\begin{itemize}
\item \textbf{posição}: o ponto da curva de Bézier (Equação~\ref{eq:bezier}) correspondente a \code{travel}, mais a respiração na direção para fora da estrela;
\item \textbf{escala}: de \code{startScale} até 1 com a curva \code{easeOutBack}, que passa um pouco de 1 antes de assentar, como um pequeno quique;
\item \textbf{rotação}: a rotação inicial multiplicada por \(1 - \text{travel}\), que chega a zero no pouso;
\item \textbf{opacidade}: a estrela surge no primeiro quarto do seu trajeto, \(u(u;\,0,\,0{,}25)\), em vez de aparecer de repente.
\end{itemize}
"""),
                (164, 175, 'Reunir: a estrela central', r"""
A estrela central usa a janela de 0,52 a 1. Ela cresce de 0 a 1 com \code{easeOutBack}, o que dá o mesmo pequeno quique, gira de \(-0{,}4\pi\) até 0 e surge nos primeiros 30\% da sua janela. Como as estrelas dos cantos terminam entre 0,58 e 0,79, a central aparece quando a moldura já está quase formada e completa o símbolo.
"""),
                (176, 202, 'Ciranda: documentação e parâmetros', r"""
O nome vem da ciranda, a roda de dança: cada estrela de canto anda um quarto de volta ao redor do centro, uma depois da outra, enquanto a central respira. No fim de um ciclo, cada estrela está onde estava a vizinha, e por isso o laço não tem emenda visível.

A estrela \(i\) começa em \(i \times \text{stagger}\) e se move durante \code{travel}. O comentário registra a restrição \(3 \times \text{stagger} + \text{travel} \leq 1\), que garante que a última estrela termine dentro do ciclo; com os valores padrão, \(3 \times 0{,}12 + 0{,}64 = 1\). Os demais parâmetros controlam quanto a estrela se aproxima do centro no meio do caminho (\code{inwardPull}), quanto cresce (\code{scaleSwell}) e quanto a central encolhe no meio do ciclo (\code{centrePulse}).
"""),
                (203, 224, 'Ciranda: as estrelas dos cantos', r"""
A Ciranda declara \code{isLoop = true}. Para cada estrela, \(e_i\) é o progresso da estrela, \(u(t;\,0{,}12\,i,\,0{,}12\,i + 0{,}64)\), com a curva \code{easeInOutCubic}, que parte e chega devagar. A pose da estrela vem de coordenadas polares (Equação~\ref{eq:ciranda}):

\begin{equation}\label{eq:ciranda}
\theta_i = \theta_i^{0} + \frac{\pi}{2}\,e_i,\qquad
r_i = R\,\bigl(1 - \kappa\,\sin(\pi e_i)\bigr),\qquad
\text{posição} = r_i\,(\cos\theta_i,\ \sin\theta_i)
\end{equation}

Sendo:

\(\theta_i^{0}\): ângulo de repouso da estrela (\code{ringAngles});

\(R\): raio da circunferência das estrelas dos cantos (Equação~\ref{eq:raio-anel});

\(\kappa\): \code{inwardPull} (0,12): no meio do caminho, a estrela se aproxima 12\% do centro.

O termo \(\sin(\pi e_i)\), chamado \code{bump} no código, vale 0 no início e no fim e 1 no meio; ele também faz a estrela crescer até 12\% no meio do trajeto. A rotação da estrela é \(e_i\) vezes um quinto de volta: no fim, ela girou 72°, o que não altera sua imagem.
"""),
                (225, 235, 'Ciranda: a estrela central', r"""
A central encolhe até 10\% no meio do ciclo, com \(1 - 0{,}10\,\sin^2(\pi t)\), e gira um quinto de volta ao longo do ciclo. Em \(t = 1\), a escala volta a 1 e a rotação é de 72°: a imagem coincide com a de \(t = 0\), e o laço fecha sem salto.
"""),
                (236, 264, 'Pulso: documentação e parâmetros', r"""
No Pulso, as estrelas acendem uma depois da outra sem sair do lugar. O construtor nomeado \code{PulseChoreography.opacityOnly()} chama o construtor principal com \code{scaleSwell: 0.0}: só a opacidade muda, nada cresce. Essa variante é o indicador de carregamento usado quando o aparelho pede movimento reduzido. Os parâmetros definem a ordem de acendimento, a fração do ciclo em que cada estrela fica acesa (\code{window}, 0,36), a opacidade de uma estrela apagada (0,28) e o crescimento no auge do brilho (14\%). O Pulso também é um laço.
"""),
                (265, 282, 'Pulso: o cálculo do brilho', r"""
O método parte de uma cópia das poses de repouso. Para a \(k\)-ésima estrela da ordem, a fase \(u_k\) é deslocada de \(k/n\) e tomada módulo 1, o que a faz recomeçar a cada ciclo (Equação~\ref{eq:pulso}):

\begin{equation}\label{eq:pulso}
u_k = \left(t - \frac{k}{n}\right) \bmod 1,\qquad
b_k = \begin{cases} \sin^2\!\left(\dfrac{\pi\,u_k}{w}\right), & u_k < w\\[4pt] 0, & u_k \geq w\end{cases}
\end{equation}

Sendo:

\(n\): número de estrelas na ordem (5);

\(w\): \code{window} (0,36);

\(b_k\): brilho da estrela, entre 0 e 1.

A opacidade vai de 0,28 a 1 e a escala de 1 a 1,14 conforme \(b_k\). Como cada estrela fica acesa por 36\% do ciclo e uma nova começa a cada 20\%, duas estrelas vizinhas brilham juntas por um instante, o que deixa a sequência contínua. O seno ao quadrado começa e termina com inclinação zero, sem cantos na transição.
"""),
                (283, 301, 'Carimbar: documentação e parâmetros', r"""
Carimbar imita um carimbo de borracha: o símbolo inteiro cai de cima, achata no impacto e as estrelas dos cantos saltam para fora antes de assentar. O parâmetro \code{impact} (0,42) é o instante do impacto; os widgets o usam para disparar a vibração do aparelho. O símbolo começa 1,9 vezes maior (\code{dropScale}), girado de \(-0{,}21\) radiano (cerca de \(-12\)°), achata 7\% no impacto (\code{squash}) e as estrelas saltam até 0,08 unidade (\code{popDistance}).
"""),
                (302, 327, 'Carimbar: o cálculo da queda e do salto', r"""
A aproximação \(a\) usa a curva \code{easeInCubic} entre 0 e o impacto: o carimbo acelera até tocar o papel, como um objeto que cai. A escala do grupo diminui de 1,9 para 1 com \(a\) e, logo após o impacto, perde até 7\% por um instante (o achatamento), entre 0,42 e 0,62. A rotação do grupo se desfaz com \(a\), e a opacidade surge nos primeiros 60\% da queda.

Depois do impacto, o salto das estrelas dos cantos é uma oscilação amortecida (Equação~\ref{eq:salto}):

\begin{equation}\label{eq:salto}
p(v) = d\,(1 - v)\,e^{-3v}\,\sin(3\pi v),\qquad v = u(t;\,0{,}42,\,1)
\end{equation}

Sendo \(d\) a distância máxima (\code{popDistance}). O seno faz a estrela ir e voltar; a exponencial e o fator \((1 - v)\) reduzem a amplitude até zero no fim. A estrela central não salta (deslocamento zero). Cada pose é calculada por \code{_groupPose}, que trata o símbolo como um único corpo: amplia, desloca para fora e gira todas as estrelas em torno do centro.
"""),
                (328, 340, 'Celebrar: documentação e parâmetros', r"""
Celebrar marca o desbloqueio de uma medalha ou desafio: as estrelas dos cantos explodem para fora girando e voltam de uma vez, enquanto a central cresce. A explosão ocupa o início da linha do tempo (até 0,38), afasta as estrelas até 75\% além da posição de repouso e faz a central crescer até 30\%.
"""),
                (341, 365, 'Celebrar: o cálculo da explosão', r"""
O movimento combina duas fases: \code{burst}, com \code{easeOutCubic} entre 0 e 0,38, e \code{back}, com \code{easeOutBack} entre 0,38 e 1. O afastamento \(0{,}75 \times \text{burst} \times (1 - \text{back})\) cresce na primeira fase e some na segunda; a posição de cada estrela é a de repouso multiplicada por \(1 + \text{afastamento}\), isto é, ela se move na direção do centro para fora.

A rotação é \(2 \times \tfrac{2\pi}{5} \times (\text{burst} + \text{back})\). O comentário da linha 347 explica a escolha: dois quintos de volta na ida e mais dois na volta somam quatro quintos, um múltiplo de 72°, e as estrelas terminam na posição normal. A central gira em sentido contrário, com metade do ângulo (dois quintos de volta no total, também um múltiplo de 72°). Durante o movimento, a opacidade das estrelas dos cantos cai 15\% no meio (para 85\%), o que destaca a central.
"""),
                (366, 387, 'Constelação: documentação e parâmetros', r"""
A Constelação representa os cinco níveis do passaporte. As estrelas acesas são cheias e as outras são só contornos, de modo que o nível nunca depende apenas da cor, uma exigência de acessibilidade. As estrelas dos cantos acendem primeiro e a central completa o símbolo no nível 5, na mesma ordem de Reunir. O comentário registra que associar as estrelas aos níveis é uma decisão de projeto do Sergiporte, e não uma interpretação da bandeira de Sergipe.

O parâmetro obrigatório \code{litStars} é o número de estrelas acesas (de 0 a 5); \code{unlitOpacity} (0,55) é a opacidade das apagadas. Com animação, \(t\) revela a estrela mais nova; parada, a coreografia usa \(t = 1\).
"""),
                (388, 408, 'Constelação: o cálculo dos níveis', r"""
O número de estrelas acesas é limitado ao intervalo de 0 a 5 com \code{math.max} e \code{math.min}, o que protege contra valores inválidos. Partindo das poses de repouso (todas cheias), o laço percorre a ordem de acendimento:

\begin{itemize}
\item estrelas com posição \(k\) maior ou igual ao número de acesas ficam vazadas (\code{fill: 0}) e com opacidade 0,55;
\item a estrela mais nova (\(k = \text{lit} - 1\)) é revelada com \(t\): o preenchimento e a opacidade crescem com \code{easeOut}, e a escala aumenta até 25\% no meio da animação, \(1 + 0{,}25\,\sin(\pi t)\), e volta a 1;
\item as demais estrelas acesas continuam cheias, como no repouso.
\end{itemize}
"""),
                (409, 420, 'Constelação: igualdade', r"""
Diferente das outras coreografias, a Constelação muda conforme o nível; a galeria cria uma nova a cada mudança de nível. Por isso ela define \code{==} e \code{hashCode} pelo conteúdo: duas constelações com o mesmo número de estrelas, a mesma opacidade e a mesma ordem são iguais. O pintor usa essa igualdade para decidir se precisa redesenhar (\code{shouldRepaint}). \code{Object.hashAll} combina os elementos da lista num único código.
"""),
                (421, 437, 'Limite, janela, interpolação e Bézier', r"""
Estas funções implementam as Equações~\ref{eq:janela-tempo} a \ref{eq:bezier}. O sublinhado no início do nome as torna privadas ao arquivo. \code{_unit} trata um caso especial: se a janela tiver duração zero ou negativa (\(b \leq a\)), não há divisão possível, e a função devolve 0 antes do fim da janela e 1 depois. \code{_quadratic} aplica a fórmula da curva de Bézier com operações de \code{Offset}, que multiplicam e somam as duas coordenadas de uma vez.
"""),
                (438, 460, 'Rotação de um ponto e pose dentro do grupo', r"""
\code{_rotate} gira um ponto em torno da origem pela matriz de rotação (Equação~\ref{eq:rotacao}):

\begin{equation}\label{eq:rotacao}
\begin{pmatrix} x' \\ y' \end{pmatrix} =
\begin{pmatrix} \cos\alpha & -\sin\alpha \\ \sin\alpha & \cos\alpha \end{pmatrix}
\begin{pmatrix} x \\ y \end{pmatrix}
\end{equation}

\code{_groupPose} usa essa rotação para tratar o símbolo como um único objeto em Carimbar: a posição de repouso da estrela é ampliada pela escala do grupo, recebe um deslocamento extra para fora (o salto) e é girada pelo ângulo do grupo. A estrela recebe também a mesma escala, rotação e opacidade do grupo, de modo que o conjunto se comporta como um carimbo rígido.
"""),
                (461, 471, 'Comparação de listas de inteiros', r"""
\code{_sameInts} compara duas listas elemento a elemento. Ela é necessária porque, no Dart, \code{==} entre listas compara a identidade dos objetos, e não o conteúdo; a igualdade da Constelação usa esta função para comparar as ordens de acendimento.
"""),
            ],
        ),
        File(
            path='lib/core/animations/five_stars/five_stars_painter.dart',
            title='five_stars/five_stars_painter.dart',
            objective=r"""
O arquivo define \code{FiveStarsPainter}, o \code{CustomPainter} que desenha as cinco estrelas. Um \code{CustomPainter} é a forma do Flutter de desenhar diretamente numa tela (\code{Canvas}) com comandos de baixo nível, como transladar, girar e preencher um contorno. Este é o único lugar do aplicativo que desenha estrelas: abertura, indicadores, carimbo, celebração e níveis passam todos por ele.
""",
            params=[
                (r'\code{choreography}', r'\code{StarChoreography}', 'Movimento a desenhar.'),
                (r'\code{progress}', r'\code{Animation<double>}', 'Progresso atual; o pintor redesenha a cada mudança.'),
                (r'\code{colours}', r'\code{List<Color>}', 'Uma cor por estrela, ou menos (as cores se repetem).'),
                (r'\code{outlineWidth}', r'\code{double}', r'Espessura do contorno das estrelas apagadas, em unidades do símbolo. Padrão: 0,022.'),
            ],
            trechos=[
                (1, 6, 'Importações', r"""
O pintor usa \code{Canvas}, \code{Paint}, \code{Path} e \code{Animation}, da biblioteca \code{widgets}, e os três arquivos do núcleo das estrelas.
"""),
                (7, 22, 'Classe e construtor', r"""
O comentário destaca a decisão de desempenho mais importante do incremento. O construtor repassa \code{progress} ao parâmetro \code{repaint} da superclasse: o pintor passa a ``escutar'' a animação e redesenha a tela a cada quadro, sem reconstruir nenhum widget. Numa animação de 60 quadros por segundo, isso evita refazer a árvore de widgets 60 vezes por segundo; apenas a camada da tela é redesenhada.

O símbolo ocupa o menor lado da área de desenho e fica centralizado; estrelas em voo podem sair da área, o que é intencional (em Reunir, elas partem de fora). O \code{assert} confere, em modo de depuração, que a lista de cores não está vazia.
"""),
                (23, 34, 'Campos e o contorno compartilhado', r"""
Além dos parâmetros, a classe guarda o contorno da estrela unitária num campo \code{static final}: ele é calculado uma única vez, na primeira utilização, e compartilhado por todos os pintores. Cada estrela desenhada reutiliza esse mesmo \code{Path}, posicionado por transformações da tela. As cores são tratadas como opacas; a opacidade vem sempre da pose.
"""),
                (35, 50, 'Preparação do desenho', r"""
O método \code{paint} recebe a tela e o tamanho da área. O lado do símbolo é o menor lado da área (\code{shortestSide}); se for zero, não há o que desenhar. O centro da área é calculado, e a coreografia fornece as cinco poses para o valor atual de \code{progress}. Dois objetos \code{Paint} são preparados: um para preenchimento e outro para contorno, ambos com suavização de bordas (\emph{anti-aliasing}). A junção \code{miter} mantém pontas afiadas nos contornos.
"""),
                (51, 78, 'Desenho de cada estrela', r"""
Para cada pose, o raio em pixels é o raio da estrela em unidades do símbolo, multiplicado pelo lado da área e pela escala da pose. Estrelas invisíveis ou de tamanho zero são puladas.

O desenho usa transformações da tela, empilhadas entre \code{save} e \code{restore}. Primeiro, \code{translate} leva a origem ao centro da estrela; depois, \code{rotate} gira o sistema de coordenadas; por fim, \code{scale} amplia tudo pelo raio. Assim, o contorno unitário, de raio 1 e centrado na origem, sai na posição, rotação e tamanho certos. O \code{restore} desfaz as transformações antes da próxima estrela.

O preenchimento usa a opacidade da pose multiplicada por \code{fill}; o contorno usa a opacidade multiplicada por \(1 - \text{fill}\). Entre 0 e 1 os dois se misturam, o que permite à Constelação passar de vazada a cheia suavemente. Como a tela está ampliada pelo raio, a espessura do contorno é dividida pelo raio, \(\text{outlineWidth} \times \text{lado} / \text{raio}\), para que a linha tenha sempre a mesma espessura visível.
"""),
                (79, 83, 'Cor com opacidade', r"""
\code{_withOpacity} limita a opacidade a \([0, 1]\) e a converte para o canal alfa, um inteiro de 0 a 255, com \code{withAlpha}. Usar o alfa inteiro evita métodos de opacidade que mudaram entre versões do Flutter.
"""),
                (84, 103, 'Quando redesenhar', r"""
O Flutter chama \code{shouldRepaint} quando um novo pintor substitui o anterior, por exemplo quando o widget é reconstruído. Ele só redesenha se algo mudou: a coreografia, a animação, a espessura ou as cores. As cores são comparadas elemento a elemento por \code{_sameColours}, porque duas listas com as mesmas cores são objetos diferentes e \code{!=} entre elas seria sempre verdadeiro. As mudanças quadro a quadro não passam por aqui: elas chegam pelo \code{repaint} do construtor.
"""),
            ],
        ),
    ],
)
