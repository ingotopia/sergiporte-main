from build import File, Section

SECTION = Section(
    title='Tema visual',
    label='sec:tema',
    intro=r"""
As cores e as fontes da marca ficam centralizadas em três arquivos de \code{lib/core/theme}. Nenhuma tela escreve uma cor ou um tamanho de fonte diretamente: todas usam as constantes destes arquivos. Trocar uma cor ou a fonte dos títulos exige, assim, mudar uma única linha.

Os três arquivos usam classes \code{abstract final}, um recurso do Dart 3. Uma classe assim não pode ser instanciada (\code{abstract}) nem estendida ou implementada fora do arquivo (\code{final}); ela serve apenas para agrupar constantes e funções estáticas sob um nome.

O contraste entre o texto e o fundo foi medido pela fórmula das WCAG 2.2 \citep{wcag}, que compara a luminância relativa das duas cores (Equação~\ref{eq:contraste}):

\begin{equation}\label{eq:contraste}
C = \frac{L_1 + 0{,}05}{L_2 + 0{,}05},\qquad
L = 0{,}2126\,R + 0{,}7152\,G + 0{,}0722\,B
\end{equation}

Sendo:

\(L_1\) e \(L_2\): luminâncias relativas da cor mais clara e da mais escura;

\(R\), \(G\), \(B\): componentes vermelho, verde e azul da cor, convertidos para a escala linear (de 0 a 1).

Textos comuns precisam de \(C \geq 4{,}5\), e textos grandes, de \(C \geq 3\).
""",
    files=[
        File(
            path='lib/core/theme/app_colours.dart',
            title='app_colours.dart',
            objective=r"""
O arquivo define as sete cores da marca, tiradas do estudo de conceito do autor do projeto, e registra o contraste medido entre as combinações usadas para texto. No incremento 2 ganhou mais seis cores de estado (sucesso, alerta, erro, texto secundário, bordas e controles desativados), propostas para as telas do guia e do passaporte.
""",
            components=[
                (r'\code{red}', 'Constante', r'Vermelho \texttt{\#B93924}: cor dominante da marca.'),
                (r'\code{terracotta}', 'Constante', r'Terracota \texttt{\#D64B2B}: decoração (mosaico, ilustrações).'),
                (r'\code{darkRed}', 'Constante', r'Vermelho escuro \texttt{\#81291E}: profundidade, estados pressionados, ações secundárias.'),
                (r'\code{cream}', 'Constante', r'Creme \texttt{\#FAEADC}: fundo claro e texto sobre vermelho.'),
                (r'\code{warmWhite}', 'Constante', r'Branco quente \texttt{\#FFFBF5}: superfícies.'),
                (r'\code{yellow}', 'Constante', r'Amarelo \texttt{\#F3B94D}: destaque.'),
                (r'\code{ink}', 'Constante', r'Preto \texttt{\#23231F}: texto.'),
                (r'\code{success}, \code{warning}, \code{error}', 'Constantes', 'Cores de estado: sucesso, alerta e erro.'),
                (r'\code{muted}, \code{border}, \code{disabled}', 'Constantes', 'Texto secundário, bordas e controles desativados.'),
            ],
            trechos=[
                (1, 2, 'Importação', r"""
A classe \code{Color} vem da biblioteca \code{widgets} do Flutter.
"""),
                (3, 13, 'Documentação dos contrastes', r"""
O comentário de documentação (linhas com \code{///}) registra os contrastes medidos com a Equação~\ref{eq:contraste}. Branco quente sobre vermelho dá 5,54 e creme sobre vermelho dá 4,86; os dois passam do mínimo de 4,5 para textos comuns. Nenhuma cor atinge 4,5 sobre o terracota, por isso ele fica restrito à decoração. Os nomes entre colchetes, como \code{[red]}, viram links na documentação gerada pelo Dart.
"""),
                (14, 22, 'Os três vermelhos', r"""
Cada cor é uma constante \code{static const} do tipo \code{Color}. O número hexadecimal tem quatro pares: \code{FF} é a opacidade total (canal alfa), e os três pares seguintes são o vermelho, o verde e o azul. Assim, \code{0xFFB93924} é o vermelho \texttt{\#B93924} sem nenhuma transparência. Por serem constantes, as cores são criadas uma única vez, na compilação.
"""),
                (23, 28, 'Os fundos claros', r"""
O creme é o fundo das telas e a cor dos textos sobre vermelho; o branco quente é o fundo das superfícies, como cartões e a barra superior.
"""),
                (29, 34, 'Destaque e texto', r"""
O amarelo destaca elementos, como as estrelas de uma celebração. O preto é a cor dos textos; sobre o amarelo, o contraste chega a 8,90.
"""),
                (35, 46, 'Cores de estado', r"""
O comentário das linhas 35 a 37 explica a origem das cores de estado: são propostas, escolhidas para alcançar contraste de pelo menos 4,5 sobre o creme e o branco quente, e a regra de que um estado sempre vem acompanhado de ícone ou texto, nunca só da cor. O verde de sucesso, o marrom de alerta e o vermelho de erro trazem no comentário o contraste medido sobre os dois fundos. O vermelho de erro é diferente do vermelho escuro da marca, para que uma mensagem de erro não se confunda com um botão secundário.
"""),
                (47, 57, 'Texto secundário, bordas e desativados', r"""
O \code{muted} é usado em textos de apoio, como datas e legendas. A cor das bordas tem contraste 3,45 sobre o creme, acima do mínimo de 3 que as diretrizes de acessibilidade pedem para componentes de interface, como a borda de um campo. A última cor marca controles desativados.
"""),
            ],
        ),
        File(
            path='lib/core/theme/app_typography.dart',
            title='app_typography.dart',
            objective=r"""
O arquivo define as duas famílias de fontes e as funções que criam os estilos de texto do aplicativo. A Lexend Exa é usada no logotipo e nos títulos, de forma provisória; a Plus Jakarta Sans, nos textos, como pede o enunciado.

As duas fontes são variáveis, e o arquivo resolve um problema prático delas: o Flutter nem sempre converte o peso pedido (\code{FontWeight}) para o eixo \code{wght} da fonte variável. Por isso cada estilo define o eixo explicitamente.
""",
            components=[
                (r'\code{displayFamily}, \code{textFamily}', 'Constantes', r'Nomes das famílias, iguais aos declarados no \code{pubspec.yaml}.'),
                (r'\code{displayTracking}', 'Constante', r'Espaçamento entre letras dos títulos, em fração do tamanho: $-0{,}035$.'),
                (r'\code{display()}', 'Função', 'Estilo dos títulos e do logotipo.'),
                (r'\code{text()}', 'Função', 'Estilo dos textos, rótulos e botões.'),
                (r'\code{nearestWeight()}', 'Função', r'Converte um valor do eixo \code{wght} no \code{FontWeight} mais próximo.'),
                (r'\code{textTheme()}', 'Função', 'Monta a escala tipográfica do Material 3 com as duas famílias.'),
            ],
            trechos=[
                (1, 4, 'Importações', r"""
A biblioteca \code{dart:ui} é importada com o prefixo \code{ui} porque dela vem apenas a classe \code{FontVariation}, e o prefixo deixa claro de onde ela vem. A biblioteca \code{material} fornece \code{TextStyle}, \code{FontWeight} e \code{TextTheme}.
"""),
                (5, 17, 'Documentação da classe', r"""
O comentário resume as decisões: a Lexend Exa substitui provisoriamente a fonte do cartaz da Casa Baru, que não pôde ser identificada com certeza, e pode ser trocada mudando apenas \code{displayFamily} e o \code{pubspec.yaml}. O último parágrafo explica por que cada estilo define o eixo \code{wght} diretamente e ainda mantém o \code{FontWeight}: o segundo continua servindo à acessibilidade, como a opção de texto em negrito do sistema.
"""),
                (18, 24, 'Nomes das famílias e espaçamento', r"""
Os nomes \code{'LexendExa'} e \code{'PlusJakartaSans'} precisam ser idênticos aos do campo \code{family} do \code{pubspec.yaml}. A Lexend Exa é uma fonte larga, desenhada com letras bem espaçadas; nos títulos, \code{displayTracking} aproxima as letras em 3,5\% do tamanho da fonte.
"""),
                (25, 42, 'Estilo dos títulos', r"""
A função \code{display} recebe o tamanho e, opcionalmente, o peso (600 por padrão), a cor e a altura da linha (1,05, bem compacta, como em cartazes). Os parâmetros entre chaves são nomeados: quem chama escreve \code{display(32, weight: 650)}.

O \code{TextStyle} criado combina três informações de peso: \code{fontWeight} recebe o peso padrão mais próximo, \code{fontVariations} aplica o valor exato no eixo \code{wght}, e assim pesos intermediários, como 650, também funcionam. O espaçamento entre letras é calculado em pixels a partir do tamanho (Equação~\ref{eq:tracking}):

\begin{equation}\label{eq:tracking}
\text{letterSpacing} = s \times (-0{,}035)
\end{equation}

Sendo \(s\) o tamanho da fonte em pixels lógicos. Num título de 40\,px, as letras se aproximam 1,4\,px.
"""),
                (43, 63, 'Estilo dos textos', r"""
A função \code{text} segue a mesma lógica com a Plus Jakarta Sans. O peso padrão é 400 (normal) e a altura da linha é 1,45, mais arejada, adequada à leitura de parágrafos. Ela aceita também o estilo da fonte, para itálicos, e um espaçamento entre letras opcional, usado em textos em maiúsculas, como o slogan da abertura.
"""),
                (64, 69, 'Peso mais próximo', r"""
O Flutter define nove pesos padrão, de \code{w100} a \code{w900}, guardados na lista \code{FontWeight.values} nas posições 0 a 8. A função calcula a posição pelo arredondamento do peso dividido por 100 e limita o resultado a esse intervalo (Equação~\ref{eq:peso}):

\begin{equation}\label{eq:peso}
i = \min\bigl(8,\ \max\bigl(0,\ \operatorname{round}(w / 100) - 1\bigr)\bigr)
\end{equation}

Sendo \(w\) o valor do eixo \code{wght} e \(i\) a posição em \code{FontWeight.values}. Para \(w = 650\), \(\operatorname{round}(6{,}5) = 7\) (o Dart arredonda o meio para longe do zero) e \(i = 6\), que corresponde a \code{w700}.
"""),
                (70, 90, 'Escala tipográfica do Material 3', r"""
O Material 3 organiza os textos em quinze estilos, de \code{displayLarge} a \code{labelSmall}. Os seis maiores (\emph{display} e \emph{headline}) usam a fonte dos títulos, com tamanhos de 56 a 24\,px; os demais usam a fonte dos textos. A cor de todos vem do parâmetro \code{ink}. Com essa escala instalada no tema, um widget pode pedir, por exemplo, \code{Theme.of(context).textTheme.titleLarge} e receber o estilo da marca.
"""),
            ],
        ),
        File(
            path='lib/core/theme/app_theme.dart',
            title='app_theme.dart',
            objective=r"""
O arquivo monta o \code{ThemeData} do aplicativo, ligando a paleta e as fontes ao Material 3 e definindo, num só lugar, a aparência dos botões, das etiquetas, da barra de navegação e das mensagens. Assim as telas não precisam repetir cores e formatos: cada componente já sai com o visual da marca.
""",
            trechos=[
                (1, 5, 'Importações', r"""
O tema depende da biblioteca \code{material} e dos dois arquivos anteriores.
"""),
                (6, 13, 'A classe AppTheme', r"""
O comentário resume as escolhas visuais: cantos retos com raio pequeno, nenhuma sombra e o vermelho reservado para a marca e para as ações principais. A constante \code{radius} guarda esse raio de 4 pixels, usado por todos os componentes. A função estática \code{light()} devolve o tema claro.
"""),
                (14, 30, 'Esquema de cores', r"""
O \code{ColorScheme} distribui as cores da marca pelos papéis do Material 3. Cada cor de fundo tem a sua cor de conteúdo, com prefixo \code{on}: o texto sobre o \code{primary} vermelho é branco quente, o texto sobre o \code{secondary} vermelho escuro é creme e o texto sobre o \code{tertiary} amarelo é preto. O papel \code{error} usa a cor de erro, e o comentário registra a regra de que um erro nunca é indicado só pela cor. O \code{onSurfaceVariant} e o \code{outline} recebem o texto secundário e a cor das bordas. Por ser \code{const}, o esquema inteiro é criado na compilação.
"""),
                (31, 39, 'Base do tema', r"""
Três valores são preparados antes da montagem: a escala tipográfica, o tamanho mínimo de toque (64 por 48 pixels, acima dos 48 por 48 recomendados) e o formato retangular com o raio da marca. O \code{ThemeData} liga o Material 3, aplica o esquema de cores, usa o creme como fundo das telas e define a Plus Jakarta Sans como fonte padrão.
"""),
                (40, 64, 'Os três botões', r"""
O botão preenchido (\code{FilledButton}) é a ação principal: fundo vermelho, texto branco quente, cantos da marca e texto com peso 650. O botão contornado (\code{OutlinedButton}) é a ação alternativa, com borda e texto vermelhos. O botão de texto (\code{TextButton}) é a ação discreta, em vermelho escuro. Todos usam a mesma fonte e respeitam o tamanho mínimo de toque.
"""),
                (65, 75, 'Navegação e etiquetas', r"""
A barra de navegação inferior tem fundo branco quente e o indicador da aba atual em amarelo. As etiquetas (\code{Chip}), usadas nos filtros, têm fundo branco quente, ficam amarelas quando selecionadas, levam borda fina e texto pequeno em preto.
"""),
                (76, 89, 'Mensagens, divisórias, progresso e listas', r"""
As mensagens do rodapé (\code{SnackBar}) flutuam sobre o conteúdo, com fundo preto e texto branco quente. As divisórias têm a cor das bordas e um pixel de espessura. Os indicadores de progresso são vermelhos, com trilho creme. Os ícones das listas ficam em vermelho escuro.

O tema não define a barra superior, os cartões, os diálogos nem os campos de texto: os tipos dessas configurações mudaram nas versões recentes do Flutter, e deixá-los no padrão mantém o código compilando em versões diferentes.
"""),
            ],
        ),
    ],
)
