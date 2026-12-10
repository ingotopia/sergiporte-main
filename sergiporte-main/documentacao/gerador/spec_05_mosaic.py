from build import File, Section

SECTION = Section(
    title='Mosaico',
    label='sec:mosaico',
    intro=r"""
O mosaico de ladrilhos irregulares no canto da abertura vem das referências visuais do projeto, em especial do cartaz da Casa Baru. Ele é gerado por código, e não desenhado à mão: um gerador de números pseudoaleatórios com semente fixa decide quais ladrilhos existem, como cada um é deformado e qual cor recebe. Com a mesma semente, o mosaico sai idêntico em qualquer aparelho e também na prévia em HTML.

A pasta \code{lib/core/animations/mosaic} tem dois arquivos, que repetem a divisão das estrelas: \code{mosaic_layout.dart} calcula os ladrilhos (dados puros) e \code{mosaic_painter.dart} os desenha, com cada ladrilho surgindo no seu momento.
""",
    files=[
        File(
            path='lib/core/animations/mosaic/mosaic_layout.dart',
            title='mosaic/mosaic_layout.dart',
            objective=r"""
O arquivo contém o gerador de números pseudoaleatórios de Park e Miller \citep{parkmiller}, a classe que descreve um ladrilho e a função que monta o conjunto de ladrilhos a partir de uma semente.
""",
            components=[
                (r'\code{MinimalStandardRandom}', 'Classe', 'Gerador de Park e Miller (padrão mínimo), com sequência idêntica no Dart e no JavaScript.'),
                (r'\code{MosaicTile}', 'Classe', 'Um ladrilho: cantos, centro, inclinação, cor, atraso e giro.'),
                (r'\code{buildMosaicTiles()}', 'Função', 'Monta os ladrilhos de uma grade a partir da semente.'),
            ],
            params=[
                (r'\code{seed}', r'\code{int}', 'Semente do gerador. Padrão: 7.'),
                (r'\code{columns}, \code{rows}', r'\code{int}', 'Tamanho da grade. Padrão: 6 por 6.'),
                (r'\code{colourWeights}', r'\code{List<double>}', 'Probabilidade de cada cor da paleta. Padrão: 0,56; 0,20; 0,14; 0,10.'),
                ('retorno', r'\code{List<MosaicTile>}', 'Ladrilhos em unidades de célula (1,0 = uma célula da grade).'),
            ],
            trechos=[
                (1, 4, 'Importações', r"""
O arquivo usa \code{dart:math} para a raiz quadrada e o mínimo, e a biblioteca \code{widgets} para \code{Offset} e \code{@immutable}.
"""),
                (5, 12, 'O gerador e seu estado', r"""
O comentário explica por que o projeto não usa o \code{Random} do Dart: a sequência do \code{Random} depende de uma implementação interna da linguagem, difícil de reproduzir em outra linguagem, enquanto o gerador de Park e Miller é uma fórmula de uma linha, que dá exatamente a mesma sequência no Dart e no JavaScript da prévia. O gerador guarda um único inteiro, \code{_state}, e o construtor o inicializa a partir da semente com a lista de inicialização (o trecho depois dos dois-pontos).
"""),
                (13, 20, 'Estado inicial', r"""
O estado precisa ficar entre 1 e \(2^{31} - 2\). A semente é reduzida módulo \(2^{31} - 1 = 2.147.483.647\). No Dart, o operador \texttt{\%} devolve sempre um resto não negativo quando o divisor é positivo; assim, o único caso tratado pelo \code{if} é o resto zero, que travaria o gerador, porque zero multiplicado por qualquer número continua zero. Nesse caso, o estado passa a \(2^{31} - 2\).
"""),
                (21, 27, 'Próximo número', r"""
Cada chamada avança o estado pela recorrência do gerador congruencial multiplicativo e converte o resultado para o intervalo \([0, 1)\) (Equação~\ref{eq:minstd}):

\begin{equation}\label{eq:minstd}
x_{n+1} = 48271\,x_n \bmod \bigl(2^{31} - 1\bigr),\qquad
r_{n+1} = \frac{x_{n+1} - 1}{2^{31} - 2}
\end{equation}

Sendo:

\(x_n\): estado do gerador, um inteiro entre 1 e \(2^{31} - 2\);

\(r_{n+1}\): número devolvido, com \(0 \leq r < 1\).

O módulo \(2^{31} - 1\) é um número primo, e o gerador percorre todos os estados de 1 a \(2^{31} - 2\) antes de repetir a sequência. O artigo original usava o multiplicador 16807; a variante com 48271, adotada aqui, é a mesma do gerador \code{minstd_rand} da biblioteca padrão do C++. O maior produto possível, cerca de \(1{,}04 \times 10^{14}\), cabe nos inteiros de 64 bits do Dart e também nos 53 bits exatos dos números do JavaScript; por isso as duas implementações dão resultados idênticos.
"""),
                (28, 55, 'O ladrilho', r"""
\code{MosaicTile} é imutável e guarda tudo o que o pintor precisa: os quatro cantos do ladrilho, o centroide (o ponto médio dos cantos, em torno do qual o ladrilho gira e cresce), a inclinação de repouso, o índice da cor na paleta, o momento em que começa a aparecer (\code{delay}) e um giro extra que se desfaz durante a entrada (\code{spin}). As medidas estão em unidades de célula: 1,0 é o lado de uma célula da grade.
"""),
                (56, 71, 'Montagem: preparação', r"""
O comentário descreve o resultado: um aglomerado de ladrilhos ancorado no canto superior direito de uma grade de \code{columns} por \code{rows} células, que vai rareando em direção ao canto oposto; os ladrilhos mais próximos da âncora aparecem primeiro.

A função cria o gerador com a semente e calcula a distância de referência, \(0{,}62\sqrt{c^2 + l^2}\), usada para normalizar as distâncias: numa grade de 6 por 6, cerca de 5,26 células. As constantes \code{gap} e \code{jitter} definem, respectivamente, a folga entre ladrilhos vizinhos (0,07 célula de cada lado) e quanto cada canto pode se deslocar (até 0,14 célula para cada lado).
"""),
                (72, 80, 'Quais células recebem ladrilho', r"""
O laço percorre a grade linha por linha. Para cada célula, \code{dx} e \code{dy} medem a distância do centro da célula ao canto superior direito, e \code{distance} é essa distância normalizada (Equação~\ref{eq:mosaico-dist}):

\begin{equation}\label{eq:mosaico-dist}
d = \frac{\sqrt{\Delta x^2 + \Delta y^2}}{0{,}62\sqrt{c^2 + l^2}},\qquad
\text{a célula fica se}\quad d + 0{,}35\,(r - 0{,}5) < 0{,}92
\end{equation}

Sendo:

\(\Delta x\), \(\Delta y\): distâncias, em células, do centro da célula à borda direita e à borda superior;

\(c\), \(l\): número de colunas e de linhas;

\(r\): número sorteado pelo gerador, entre 0 e 1.

O sorteio desloca o limite em até 0,175 para mais ou para menos, o que deixa a borda do aglomerado irregular, em vez de um arco perfeito. Células descartadas passam para a próxima com \code{continue}.
"""),
                (81, 92, 'Os cantos do ladrilho', r"""
O ponto de partida é o quadrado da célula, recuado de \code{gap} em cada lado. Cada um dos quatro cantos é então deslocado ao acaso, na horizontal e na vertical, em até metade do \code{jitter}: o resultado é um quadrilátero irregular, como uma pedra cortada à mão. Os oito sorteios são feitos sempre na mesma ordem, uma condição para que a prévia em JavaScript reproduza exatamente os mesmos ladrilhos.
"""),
                (93, 97, 'Inclinação, cor, atraso e giro', r"""
Quatro sorteios completam o ladrilho: a inclinação de repouso, de até \(\pm 0{,}09\) radiano (cerca de 5°); o número que decidirá a cor; o número que ajusta o atraso; e o giro de entrada, de até \(\pm 0{,}4\) radiano.
"""),
                (98, 107, 'Escolha da cor', r"""
A cor é sorteada pelo método da roleta: os pesos são somados um a um, e a cor escolhida é a primeira cuja soma acumulada ultrapassa o número sorteado. Com os pesos padrão, um sorteio abaixo de 0,56 escolhe a cor 0, abaixo de 0,76 a cor 1, abaixo de 0,90 a cor 2 e, nos demais casos, a cor 3. A variável começa com o último índice, o que cobre também pesos cuja soma seja menor que 1.
"""),
                (108, 112, 'Centroide', r"""
O centroide é a média dos quatro cantos: o laço soma os pontos, e a divisão pelo número de cantos é feita na criação do ladrilho, no trecho seguinte.
"""),
                (113, 127, 'Criação do ladrilho e atraso', r"""
O atraso combina a distância e um pequeno sorteio: \(\min\bigl(0{,}68,\ 0{,}55\,d + 0{,}12\,r\bigr)\). Os ladrilhos perto da âncora aparecem primeiro, e o sorteio evita que ladrilhos à mesma distância surjam juntos. O limite de 0,68 é explicado no comentário: como cada ladrilho leva 0,32 da linha do tempo para aparecer (Seção~\ref{arq:lib-core-animations-mosaic-mosaic-painter-dart}), \(0{,}68 + 0{,}32 = 1\), e o último ladrilho termina exatamente quando a animação chega ao fim.
"""),
            ],
        ),
        File(
            path='lib/core/animations/mosaic/mosaic_painter.dart',
            title='mosaic/mosaic_painter.dart',
            objective=r"""
O arquivo define \code{MosaicPainter}, o \code{CustomPainter} que desenha os ladrilhos. Cada ladrilho surge no seu momento, crescendo com um pequeno quique e desfazendo um giro, até o mosaico completo em \code{progress} = 1.
""",
            params=[
                (r'\code{tiles}', r'\code{List<MosaicTile>}', r'Ladrilhos de \code{buildMosaicTiles()}.'),
                (r'\code{progress}', r'\code{Animation<double>}', 'Progresso da entrada; 1 desenha o mosaico pronto.'),
                (r'\code{palette}', r'\code{List<Color>}', 'Cores, indexadas pelo campo de cor de cada ladrilho.'),
                (r'\code{columns}', r'\code{int}', 'Colunas da grade; define o tamanho da célula em pixels.'),
            ],
            trechos=[
                (1, 4, 'Importações', r"""
O pintor depende da biblioteca \code{widgets} e da descrição dos ladrilhos.
"""),
                (5, 26, 'Construtor e contornos pré-calculados', r"""
O construtor usa a lista de inicialização para calcular, uma única vez, o contorno de cada ladrilho. Os cantos são deslocados para que o centroide fique na origem (\code{corner - tile.centroid}); assim, ao desenhar, girar e ampliar o contorno faz o ladrilho girar e crescer em torno do próprio centro, e não em torno do canto da grade. Como no pintor das estrelas, \code{repaint: progress} faz a tela ser redesenhada a cada quadro sem reconstruir widgets, e o \code{assert} exige uma paleta não vazia.
"""),
                (27, 38, 'Campos e duração de cada ladrilho', r"""
Os ladrilhos e seus contornos ficam em campos privados. A constante \code{tileDuration} define que cada ladrilho usa 0,32 da linha do tempo para aparecer; é ela que, somada ao atraso máximo de 0,68, completa a animação em 1.
"""),
                (39, 46, 'Preparação do desenho', r"""
O tamanho de uma célula em pixels é a largura da área dividida pelo número de colunas. O progresso atual é lido uma vez, e um único \code{Paint} é reutilizado para todos os ladrilhos, o que evita criar objetos a cada quadro.
"""),
                (47, 58, 'O estado de cada ladrilho', r"""
Para cada ladrilho, \code{p} mede quanto da sua entrada já passou, entre o atraso e o atraso mais 0,32; ladrilhos que ainda não começaram são pulados. A escala cresce de 0 até o tamanho da célula com \code{easeOutBack}, que passa um pouco do tamanho final e volta, como uma peça que encaixa. A rotação parte da inclinação de repouso somada ao giro de entrada e perde o giro com \code{easeOutCubic}. A opacidade surge nos primeiros 40\% da entrada. A cor vem da paleta pelo índice do ladrilho; o resto da divisão (\texttt{\%}) protege contra paletas menores que o número de cores sorteadas.
"""),
                (59, 67, 'Desenho com transformações', r"""
O desenho repete a técnica do pintor das estrelas: \code{translate} leva a origem ao centroide do ladrilho, convertido em pixels; \code{rotate} aplica a inclinação; \code{scale} amplia o contorno, que está em unidades de célula, para pixels; e \code{drawPath} preenche o contorno. O par \code{save} e \code{restore} isola as transformações de cada ladrilho.
"""),
                (68, 75, 'Quando redesenhar', r"""
O pintor só redesenha por substituição se mudarem os ladrilhos, a animação, o número de colunas ou a paleta. Para as listas, \code{identical} compara a identidade dos objetos, uma verificação instantânea; o widget que usa o pintor guarda os ladrilhos e a paleta, de modo que as mesmas listas são reaproveitadas enquanto nada muda.
"""),
                (76, 80, 'Janela de tempo', r"""
\code{_unit} é a mesma janela de tempo da Equação~\ref{eq:janela-tempo}. Aqui ela não precisa tratar janelas de duração zero, porque a duração de cada ladrilho é sempre 0,32.
"""),
            ],
        ),
    ],
)
