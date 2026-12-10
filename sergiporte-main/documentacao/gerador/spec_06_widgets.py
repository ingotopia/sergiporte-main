from build import File, Section

SECTION = Section(
    title='Widgets reutilizáveis',
    label='sec:widgets',
    intro=r"""
Os widgets de \code{lib/ui/widgets} transformam o núcleo de animação em peças prontas para as telas. Eles escondem o \code{AnimationController}, a acessibilidade e o desempenho atrás de parâmetros simples, como o tamanho e a cor. A Figura~\ref{fig:widgets} mostra como eles se encaixam.

\begin{figure}[H]
\centering
\begin{tikzpicture}[node distance=0.55cm and 0.7cm,
  box/.style={draw=teal, rounded corners=1pt, fill=white, align=center, font=\footnotesize, inner sep=4pt, minimum height=0.8cm, text width=3.3cm},
  core/.style={box, draw=black!45, fill=black!4},
  arr/.style={-{Stealth[length=4.5pt]}, color=black!65}]
  \node[box] (loader) {\texttt{SergiporteLoader}\\[-1pt]{\scriptsize indicador de carregamento}};
  \node[box, below=of loader] (player) {\texttt{FiveStarsPlayer}\\[-1pt]{\scriptsize controlador próprio}};
  \node[box, left=of player] (symbol) {\texttt{FiveStarsSymbol}\\[-1pt]{\scriptsize símbolo parado}};
  \node[box, right=of player] (splash) {\texttt{AnimatedSplashScreen}\\[-1pt]{\scriptsize controlador da tela}};
  \node[box, below=of player] (animated) {\texttt{AnimatedFiveStars}\\[-1pt]{\scriptsize cores e acessibilidade}};
  \node[core, below=of animated] (painter) {\texttt{FiveStarsPainter}\\[-1pt]{\scriptsize desenho}};
  \node[core, right=of painter] (choreo) {\texttt{StarChoreography}\\[-1pt]{\scriptsize poses no instante $t$}};
  \draw[arr] (loader) -- (player);
  \draw[arr] (player) -- (animated);
  \draw[arr] (symbol) |- (animated);
  \draw[arr] (splash) |- (animated);
  \draw[arr] (animated) -- (painter);
  \draw[arr] (choreo) -- (painter);
\end{tikzpicture}
\caption{Relação entre os widgets das estrelas e o núcleo de animação. As setas indicam ``usa''.}
\label{fig:widgets}
\end{figure}

O mosaico segue um caminho análogo e mais curto: \code{MosaicPattern} guarda os ladrilhos e entrega o desenho ao \code{MosaicPainter}. O logotipo em texto, \code{SergiporteWordmark}, não depende de nenhum pintor: ele usa as fontes da marca e anima apenas a entrada das duas linhas.
""",
    files=[
        File(
            path='lib/ui/widgets/five_stars_symbol.dart',
            title='five_stars_symbol.dart',
            objective=r"""
É o arquivo central da camada de widgets. Ele define a etiqueta do \code{Hero} do símbolo, a animação que troca a cor do símbolo durante o voo entre telas, o símbolo parado (\code{FiveStarsSymbol}), o widget que desenha uma coreografia comandada de fora (\code{AnimatedFiveStars}) e o reprodutor com controlador próprio (\code{FiveStarsPlayer}), com laço, repetição sob comando, movimento reduzido e marcas de tempo.
""",
            components=[
                (r'\code{SergiporteHeroTags}', 'Classe', r'Etiqueta comum do \code{Hero} do símbolo.'),
                (r'\code{symbolFlightShuttle()}', 'Função', 'Mistura o símbolo de origem com o de destino durante o voo.'),
                (r'\code{FiveStarsSymbol}', 'Classe', 'Símbolo parado, decorativo ou com descrição para leitores de tela.'),
                (r'\code{AnimatedFiveStars}', 'Classe', 'Desenha uma coreografia acionada por uma animação externa.'),
                (r'\code{FiveStarsCue}', 'Classe', 'Marca de tempo que chama uma função quando o progresso a atravessa.'),
                (r'\code{FiveStarsPlayer}', 'Classe', 'Reproduz uma coreografia com controlador próprio.'),
                (r'\code{_FiveStarsPlayerState}', 'Classe', 'Estado do reprodutor: controlador, movimento reduzido, marcas de tempo.'),
            ],
            trechos=[
                (1, 5, 'Importações', r"""
O arquivo usa a biblioteca \code{material} (para o tema, o \code{Hero} e o \code{MediaQuery}) e dois arquivos do núcleo: as coreografias e o pintor.
"""),
                (6, 11, 'Etiqueta do Hero', r"""
Um \code{Hero} é um widget que ``voa'' de uma tela para outra durante a navegação. O Flutter liga o \code{Hero} da tela de origem ao da tela de destino pela etiqueta (\code{tag}); por isso a abertura e a galeria precisam usar exatamente o mesmo texto, guardado numa constante.
"""),
                (12, 21, 'Animação do voo: assinatura', r"""
Durante o voo, o Flutter mostra um widget intermediário, chamado \emph{shuttle}, que viaja entre as duas posições. Esta função substitui o \emph{shuttle} padrão. O comentário explica o motivo: na abertura, o símbolo é creme sobre o vermelho; na galeria, é vermelho sobre o fundo claro. O \emph{shuttle} personalizado mistura os dois para que a cor mude suavemente durante o voo. Os parâmetros são definidos pelo Flutter: o contexto do voo, a animação, a direção (ida ou volta) e os contextos dos dois \code{Hero}.
"""),
                (22, 41, 'Animação do voo: a mistura', r"""
A função recupera o filho de cada \code{Hero} a partir do seu contexto (\code{as Hero} converte o widget para o tipo \code{Hero}). O \code{AnimatedBuilder} reconstrói o conteúdo a cada quadro da animação.

Na ida (\code{push}), a animação vai de 0 a 1; na volta (\code{pop}), de 1 a 0. A variável \code{raw} corrige isso, de modo que \(t\) signifique sempre ``quanto do símbolo de destino já aparece''. Depois de limitado a \([0, 1]\), \(t\) controla duas opacidades complementares num \code{Stack}: o símbolo de origem com \(1 - t\) e o de destino com \(t\). \code{StackFit.expand} faz os dois ocuparem todo o espaço do voo.
"""),
                (42, 63, 'Símbolo parado: parâmetros', r"""
\code{FiveStarsSymbol} desenha o símbolo em repouso. O tamanho padrão é 48 pixels lógicos. A cor, se não for informada, vem do tema (o vermelho primário), e a estrela central pode ter uma cor própria. O comentário de \code{semanticLabel} registra uma regra de acessibilidade: o símbolo só deve ser descrito para leitores de tela quando carrega significado; quando é apenas decoração, o rótulo fica nulo e o símbolo é ignorado pelo leitor.
"""),
                (64, 76, 'Símbolo parado: desenho', r"""
O símbolo parado reaproveita o widget animado, alimentado por duas peças fixas. A primeira é \code{kAlwaysCompleteAnimation}, uma animação do Flutter que está sempre em 1 e nunca muda; a segunda é a coreografia de repouso. Assim, existe um único caminho de desenho para o símbolo, parado ou em movimento.
"""),
                (77, 97, 'Coreografia comandada de fora: parâmetros', r"""
\code{AnimatedFiveStars} desenha uma coreografia acionada por uma animação recebida como parâmetro. O comentário indica quando usá-lo: quando uma tela coordena várias animações com um único controlador, como a abertura, que sincroniza estrelas, mosaico e textos. Nos demais casos, o \code{FiveStarsPlayer}, que tem controlador próprio, é mais simples.
"""),
                (98, 110, 'Coreografia comandada de fora: desenho', r"""
A cor base vem do parâmetro ou do tema. A lista de cores tem cinco posições, na ordem das estrelas: as quatro dos cantos com a cor base e a central com a cor própria, se houver.

O \code{CustomPaint} reserva um quadrado do tamanho pedido e entrega o desenho ao \code{FiveStarsPainter}. O \code{RepaintBoundary} em volta é uma otimização: ele põe as estrelas numa camada gráfica própria, e o redesenho a cada quadro da animação não obriga o Flutter a redesenhar o resto da tela.
"""),
                (111, 121, 'Coreografia comandada de fora: acessibilidade', r"""
Sem rótulo, o desenho é envolvido por \code{ExcludeSemantics} e fica invisível para leitores de tela, como o TalkBack. Com rótulo, \code{Semantics} anuncia o texto e marca o elemento como imagem (\code{image: true}); o \code{ExcludeSemantics} interno impede que algo além do rótulo seja anunciado.
"""),
                (122, 130, 'Marca de tempo', r"""
\code{FiveStarsCue} associa um ponto da linha do tempo (\code{at}, de 0 a 1) a uma função sem parâmetros (\code{VoidCallback}). A galeria usa uma marca no impacto de Carimbar, em 0,42, para fazer o aparelho vibrar no instante em que o carimbo toca o papel.
"""),
                (131, 156, 'Reprodutor: documentação e construtor', r"""
\code{FiveStarsPlayer} é um \code{StatefulWidget}: ele guarda estado entre reconstruções, no caso o seu controlador de animação. O comentário resume o comportamento:

\begin{itemize}
\item mudar o valor de \code{trigger} reinicia a animação (por exemplo, um contador incrementado por um botão);
\item quando o aparelho pede movimento reduzido, ele usa a coreografia alternativa ou, se não houver, salta direto para a pose final;
\item o controlador é descartado junto com o widget.
\end{itemize}
"""),
                (157, 176, 'Reprodutor: parâmetros', r"""
Os campos repetem os de \code{AnimatedFiveStars} e acrescentam o controle da reprodução: duração, laço, início automático (\code{autoplay}), o gatilho, a coreografia e a duração para movimento reduzido, a lista de marcas de tempo e a função chamada no fim de uma animação de execução única (\code{onCompleted}), que não se aplica a laços. O método \code{createState} cria o objeto de estado, onde fica a lógica.
"""),
                (177, 184, 'Estado do reprodutor', r"""
O \code{SingleTickerProviderStateMixin} fornece um \code{Ticker}, um relógio que dispara uma vez a cada quadro da tela; o controlador o recebe pelo parâmetro \code{vsync}. Quando o widget não está visível, o \code{Ticker} pausa e a animação não gasta bateria.

O controlador é declarado \code{late final}: ele é criado na primeira vez em que for usado, quando \code{widget.duration} já está disponível, e nunca é trocado. Três variáveis completam o estado: se o reprodutor já foi configurado, se o movimento reduzido está ativo e o valor anterior do progresso, usado para detectar as marcas de tempo.
"""),
                (185, 192, 'Inicialização', r"""
\code{initState} é chamado uma única vez, quando o estado é criado. Ele registra dois ouvintes no controlador: um que observa cada mudança de valor, para as marcas de tempo, e outro que observa mudanças de estado (iniciada, concluída), para avisar o fim da animação. O operador \code{..} encadeia as duas chamadas sobre o mesmo controlador.
"""),
                (193, 203, 'Reação à preferência de movimento reduzido', r"""
\code{didChangeDependencies} é chamado logo depois de \code{initState} e sempre que um dado herdado do qual o widget depende muda. Aqui, esse dado é a preferência de acessibilidade lida em \code{MediaQuery}. A configuração é feita na primeira chamada e sempre que a preferência mudar com o aplicativo aberto, seja pelas configurações do aparelho, seja pela chave \emph{Reduzir movimento} da galeria.
"""),
                (204, 214, 'Reação a novos parâmetros', r"""
Quando o widget pai se reconstrói com parâmetros novos, o Flutter chama \code{didUpdateWidget} com o widget antigo. Se o gatilho, o laço ou alguma duração mudaram, a animação é reconfigurada e tocada de novo. É assim que o padrão do gatilho funciona: o pai só precisa trocar o valor de \code{trigger} para reiniciar o movimento.
"""),
                (215, 218, 'Coreografia em uso', r"""
O \emph{getter} \code{_choreography} escolhe a coreografia a desenhar: com movimento reduzido, a alternativa, se existir; nos demais casos, a principal.
"""),
                (219, 242, 'Configuração da animação', r"""
\code{_configure} para o controlador e ajusta a duração, que pode ser a reduzida. Em seguida, trata três casos:

\begin{enumerate}
\item \textbf{Movimento reduzido sem coreografia alternativa:} o controlador salta para a pose final. O valor passa por 0 antes de chegar a 1 de propósito: se o valor já fosse 1, atribuir 1 de novo não mudaria o estado do controlador, e o aviso de conclusão (\code{onCompleted}) não seria disparado.
\item \textbf{Sem reprodução automática:} nada mais acontece; a animação espera o gatilho.
\item \textbf{Reprodução:} o valor anterior é zerado, e o controlador repete indefinidamente (\code{repeat}, nos laços) ou toca uma vez desde o início (\code{forward(from: 0.0)}).
\end{enumerate}
"""),
                (243, 255, 'Detecção das marcas de tempo', r"""
A cada quadro, \code{_checkCues} compara o valor atual com o anterior. Uma marca é atingida em dois casos. No primeiro, o progresso a atravessou neste quadro: o valor anterior estava antes da marca e o atual está nela ou depois. No segundo, que só ocorre em laços, a animação deu a volta (o valor atual é menor que o anterior) e a marca ficou no trecho pulado, entre o valor anterior e o fim ou entre o início e o valor atual. Sem esse segundo caso, uma marca perto do fim do ciclo poderia ser perdida quando um quadro cai do outro lado da emenda.
"""),
                (256, 267, 'Aviso de conclusão', r"""
Quando uma animação de execução única termina, o reprodutor chama \code{onCompleted}, mas só depois do quadro atual (\code{addPostFrameCallback}). O comentário explica o motivo: no caso do movimento reduzido, a conclusão acontece dentro de \code{didChangeDependencies}, durante a construção da tela; se a função do pai alterasse o estado nesse momento, o Flutter acusaria erro. A verificação \code{mounted} evita chamar a função se o widget já tiver saído da tela.
"""),
                (268, 273, 'Descarte do controlador', r"""
\code{dispose} libera o controlador e o seu \code{Ticker} quando o widget sai da tela. Esquecer esse passo deixa um relógio ativo sem dono, um vazamento de recursos que o próprio enunciado pede para evitar.
"""),
                (274, 285, 'Desenho', r"""
O reprodutor delega o desenho ao \code{AnimatedFiveStars}, passando o próprio controlador como animação; um \code{AnimationController} é também um \code{Animation<double>}.
"""),
            ],
        ),
        File(
            path='lib/ui/widgets/sergiporte_loader.dart',
            title='sergiporte_loader.dart',
            objective=r"""
O arquivo define o indicador de carregamento do Sergiporte: as cinco estrelas dançando a Ciranda, ou acendendo em Pulso suave quando o aparelho pede movimento reduzido. Ele substitui o indicador circular padrão do Material onde for preciso esperar.
""",
            params=[
                (r'\code{size}', r'\code{double}', 'Tamanho do símbolo. Padrão: 48.'),
                (r'\code{colour}', r'\code{Color?}', 'Cor das estrelas; padrão: a cor primária do tema.'),
                (r'\code{label}', r'\code{String}', r'Texto lido pelos leitores de tela. Padrão: \code{Carregando}.'),
            ],
            trechos=[
                (1, 6, 'Importações', r"""
O indicador usa as coreografias, as durações e o reprodutor.
"""),
                (7, 25, 'Documentação e parâmetros', r"""
O comentário registra uma orientação de uso tirada do enunciado: sempre que houver conteúdo já guardado no aparelho, ele deve ser mostrado de imediato, e o indicador só aparece enquanto nada puder ser exibido. O rótulo padrão, em português, é o que os leitores de tela anunciam.
"""),
                (26, 42, 'Montagem', r"""
O \code{Semantics} com \code{container: true} cria um nó próprio na árvore de acessibilidade, de modo que o leitor de tela anuncie ``Carregando'' como um único elemento. Dentro dele, o reprodutor toca a Ciranda em laço, com ciclos de 1,6\,s. Para movimento reduzido, o reprodutor recebe o Pulso que só muda a opacidade, num ciclo mais lento de 2,2\,s.
"""),
            ],
        ),
        File(
            path='lib/ui/widgets/sergiporte_wordmark.dart',
            title='sergiporte_wordmark.dart',
            objective=r"""
O arquivo define o logotipo em texto, ``Sergi / porte.'', composto na fonte dos títulos. Cada linha pode subir de trás de uma máscara, comandada por uma animação; é assim que o nome aparece na abertura.
""",
            params=[
                (r'\code{fontSize}', r'\code{double}', 'Tamanho da fonte. Padrão: 44.'),
                (r'\code{colour}', r'\code{Color?}', r'Cor do texto; padrão: a cor \code{onSurface} do tema.'),
                (r'\code{periodColour}', r'\code{Color?}', 'Cor do ponto final; padrão: a do texto.'),
                (r'\code{stacked}', r'\code{bool}', r'Duas linhas (``Sergi'' e ``porte.'') ou uma (``Sergiporte.''). Padrão: duas.'),
                (r'\code{firstLineReveal}, \code{secondLineReveal}', r'\code{Animation<double>?}', 'Entrada de cada linha: 0 escondida, 1 no lugar. Sem animação, o texto aparece parado.'),
            ],
            trechos=[
                (1, 4, 'Importações', r"""
O logotipo depende da biblioteca \code{material} e do estilo de títulos de \code{AppTypography}.
"""),
                (5, 20, 'Documentação e construtor', r"""
O comentário resume duas decisões de acessibilidade. O logotipo ignora a escala de texto do sistema, porque é uma marca e não um texto de leitura; ampliá-lo quebraria a composição sem ganho de legibilidade. Em troca, os leitores de tela ouvem ``Sergiporte'' como uma única palavra.
"""),
                (21, 34, 'Parâmetros', r"""
Os campos correspondem à tabela de parâmetros. O ponto final pode ter cor própria, um detalhe tipográfico do estudo de conceito.
"""),
                (35, 41, 'Estilos', r"""
O estilo usa a fonte dos títulos com peso 650 e altura de linha 1,0, que encosta as duas linhas como num cartaz. O estilo do ponto é uma cópia com outra cor (\code{copyWith}).
"""),
                (42, 56, 'Uma palavra do logotipo', r"""
A função local \code{word} monta uma linha com \code{Text.rich}, que permite trechos de estilos diferentes no mesmo texto. O ponto entra como um segundo trecho apenas quando \code{withPeriod} é verdadeiro; o \code{if} dentro da lista de filhos é um \emph{collection if}, que inclui o elemento só quando a condição vale. A linha nunca quebra (\code{maxLines: 1}, \code{softWrap: false}) e \code{TextScaler.noScaling} desliga a escala de texto do sistema.
"""),
                (57, 73, 'Uma ou duas linhas', r"""
Com \code{stacked}, as duas linhas ficam numa \code{Column} alinhada à esquerda, cada uma dentro de uma máscara com a sua animação. Sem \code{stacked}, o nome inteiro ocupa uma linha, revelada pela primeira animação. \code{MainAxisSize.min} faz a coluna ocupar só a altura das linhas.
"""),
                (74, 81, 'Leitura por leitores de tela', r"""
\code{Semantics} com \code{excludeSemantics: true} substitui tudo o que há dentro por um único rótulo. Sem isso, o leitor de tela anunciaria ``Sergi'' e ``porte'' como duas palavras.
"""),
                (82, 91, 'A máscara de cada linha', r"""
\code{_MaskedLine} é privado ao arquivo (o sublinhado no nome) e faz uma linha subir de trás dos próprios limites. O comentário registra um detalhe descoberto ao testar a animação: com altura de linha 1,0, as hastes descendentes de ``g'' e ``p'' passam um pouco do limite da linha, e a máscara as cortaria; por isso ela é retirada quando a linha chega ao lugar.
"""),
                (92, 114, 'A animação da máscara', r"""
Sem animação, a linha é devolvida parada. Com animação, o \code{AnimatedBuilder} reconstrói a máscara a cada quadro. Enquanto o valor é menor que 1, \code{FractionalTranslation} desloca a linha para baixo numa fração da própria altura, \(1 - v\), e \code{ClipRect} esconde o que sai dos limites: a linha começa inteiramente escondida e sobe até o lugar. Quando o valor chega a 1, a linha é devolvida sem máscara.

O parâmetro \code{child} do \code{AnimatedBuilder} é uma otimização: a linha de texto é construída uma única vez e repassada ao \code{builder} como \code{line}, sem ser refeita a cada quadro.
"""),
            ],
        ),
        File(
            path='lib/ui/widgets/mosaic_pattern.dart',
            title='mosaic_pattern.dart',
            objective=r"""
O arquivo define o widget do mosaico decorativo. Ele guarda os ladrilhos gerados, para não recalculá-los a cada quadro, e os entrega ao pintor. Sem animação, o mosaico aparece completo.
""",
            params=[
                (r'\code{progress}', r'\code{Animation<double>}', r'Entrada dos ladrilhos; padrão: \code{kAlwaysCompleteAnimation} (mosaico pronto).'),
                (r'\code{palette}', r'\code{List<Color>}', r'Quatro cores, da mais à menos frequente. Padrão: \code{onRedPalette}.'),
                (r'\code{seed}', r'\code{int}', 'Semente do gerador. Padrão: 7.'),
                (r'\code{columns}, \code{rows}', r'\code{int}', 'Tamanho da grade. Padrão: 6 por 6.'),
            ],
            trechos=[
                (1, 6, 'Importações', r"""
O widget usa o gerador de ladrilhos, o pintor e as cores da marca.
"""),
                (7, 20, 'Documentação e construtor', r"""
O comentário descreve o widget: um aglomerado decorativo ancorado no canto superior direito da sua área, que se monta enquanto \code{progress} vai de 0 a 1 e é escondido dos leitores de tela, por ser só decoração.
"""),
                (21, 36, 'Paletas', r"""
Duas paletas constantes atendem aos dois fundos da marca. Sobre o vermelho, os ladrilhos usam terracota, vermelho escuro, amarelo e preto; sobre o creme ou o branco quente, vermelho, terracota, amarelo e preto. A ordem importa: a primeira cor é a mais frequente, conforme os pesos do gerador (Seção~\ref{arq:lib-core-animations-mosaic-mosaic-layout-dart}).
"""),
                (37, 48, 'Parâmetros e criação do estado', r"""
Os campos correspondem à tabela de parâmetros. O widget é um \code{StatefulWidget} porque precisa guardar os ladrilhos entre reconstruções.
"""),
                (49, 57, 'Ladrilhos guardados no estado', r"""
O campo \code{_tiles} é \code{late}: os ladrilhos são gerados na primeira vez em que forem usados. Diferente do controlador do reprodutor, o campo não é \code{final}, porque pode ser recalculado.
"""),
                (58, 67, 'Recalcular só quando necessário', r"""
Se o widget pai mudar a semente ou o tamanho da grade, os ladrilhos são gerados de novo. Mudar apenas a animação ou a paleta não exige recalcular nada.
"""),
                (68, 86, 'Montagem', r"""
A montagem empilha quatro widgets, de fora para dentro: \code{ExcludeSemantics} esconde o mosaico dos leitores de tela; \code{ClipRect} corta ladrilhos que, pela deformação ou pelo quique de entrada, passariam dos limites; \code{RepaintBoundary} isola o redesenho numa camada própria; e \code{CustomPaint} entrega o desenho ao \code{MosaicPainter}. O filho \code{SizedBox.expand()} faz o mosaico ocupar todo o espaço disponível, cuja largura define o tamanho das células.
"""),
            ],
        ),
    ],
)
