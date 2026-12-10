from build import File, Section

SECTION = Section(
    title='Testes automatizados',
    label='sec:testes',
    intro=r"""
A pasta \code{test} contém cinco arquivos com 39 testes escritos com a biblioteca \code{flutter_test}. Há dois tipos de teste. Os \textbf{testes de unidade} (\code{test}) verificam funções puras, como as coreografias e o gerador do mosaico, sem desenhar nada. Os \textbf{testes de widget} (\code{testWidgets}) montam widgets num ambiente simulado, controlado por um \code{WidgetTester}, e verificam o que acontece na tela e na árvore de acessibilidade.

\textbf{Situação dos testes.} Os testes foram escritos, mas \textbf{ainda não foram executados}: o SDK do Flutter não pôde ser instalado no ambiente em que o incremento foi desenvolvido (Seção~\ref{sec:limites}). O primeiro passo do próximo incremento é rodar \code{flutter test} numa máquina com o Flutter e corrigir o que falhar.

Os testes de widget não dependem do relógio real. O método \texttt{tester.pump(duração)} avança um tempo simulado e desenha um quadro, de modo que uma animação de 1,7\,s é testada em milissegundos e sempre com o mesmo resultado. As verificações usam a função \code{expect} com \emph{matchers}, objetos que descrevem o resultado esperado, como \code{hasLength(5)}, \code{closeTo(1.0, 1e-6)}, \code{inInclusiveRange(0, 1)} e \code{findsOneWidget}.

O primeiro teste de \code{choreographies_test.dart} é gerado uma vez para cada coreografia da lista, por isso o número de casos executados é maior que o de testes escritos.
""",
    files=[
        File(
            path='test/core/animations/choreographies_test.dart',
            title='core/animations/choreographies_test.dart',
            objective=r"""
O arquivo testa as coreografias e a geometria do símbolo: todas devolvem poses válidas, os laços não têm emenda, os movimentos de execução única terminam em repouso, a Constelação acende as estrelas na ordem certa e o símbolo cabe no seu quadrado.
""",
            trechos=[
                (1, 7, 'Importações', r"""
Os testes importam o \code{flutter_test} e os arquivos testados pelo nome do pacote (\code{package:sergiporte/...}), como faria qualquer código externo.
"""),
                (8, 9, 'Tolerância numérica', r"""
Contas com números de ponto flutuante acumulam pequenos erros de arredondamento; por isso as comparações aceitam uma diferença de até \(10^{-6}\).
"""),
                (10, 19, 'Rotação visível', r"""
Como a estrela tem a mesma aparência a cada quinto de volta, duas rotações que diferem por um múltiplo de 72° são equivalentes. A função \code{_visibleRotation} reduz qualquer rotação ao intervalo \((-36^\circ, 36^\circ]\): o resto da divisão por \(2\pi/5\) fica entre 0 e 72°, e valores acima de 36° são deslocados para o lado negativo. Assim, uma estrela que girou 72° e outra que não girou têm a mesma rotação visível, zero.
"""),
                (20, 46, 'Mesma imagem', r"""
\code{_samePicture} decide se duas listas de poses desenham a mesma imagem, mesmo que as estrelas tenham trocado de lugar. É o caso da Ciranda: no fim do ciclo, cada estrela de canto está onde estava a vizinha. A função exige que as estrelas centrais coincidam e procura, para cada estrela de canto da primeira lista, uma estrela ainda não usada da segunda lista com a mesma posição, escala, rotação visível, opacidade e preenchimento. Cada estrela encontrada é removida da lista de candidatas, para que uma mesma estrela não sirva duas vezes.
"""),
                (47, 59, 'Símbolo em repouso', r"""
\code{_expectAtRest} verifica que as cinco poses correspondem ao símbolo parado: cada estrela na posição de repouso, com escala 1, rotação visível zero, opacidade 1 e preenchimento 1. O parâmetro \code{reason} acrescenta à mensagem de falha qual estrela e qual propriedade falharam.
"""),
                (60, 73, 'Lista de coreografias', r"""
A função \code{main} é o ponto de entrada dos testes. O mapa \code{all} reúne todas as coreografias com nomes legíveis, incluindo variantes (Reunir com \code{spread} menor, Pulso só de opacidade) e as seis Constelações, do nível 0 ao 5, geradas por um \emph{collection for} dentro do mapa.
"""),
                (74, 97, 'Propriedades de todas as coreografias', r"""
\code{group} agrupa testes relacionados sob um nome. Para cada coreografia, um teste percorre a linha do tempo em 101 pontos (de 0 a 1, de 0,01 em 0,01) e verifica que há sempre cinco poses, que a opacidade e o preenchimento ficam entre 0 e 1, que a escala nunca é negativa e que as posições são números finitos. O segundo teste confere que todas limitam o progresso: valores abaixo de 0 e acima de 1 dão as mesmas poses que 0 e 1.
"""),
                (98, 135, 'Reunir', r"""
Cinco testes cobrem Reunir: no início, todas as estrelas estão invisíveis; no fim, o símbolo está em repouso; na metade da linha do tempo, as quatro estrelas dos cantos já estão visíveis e a central ainda não (ela começa em 0,52); em \(t = 0{,}3\), cada estrela vem de uma direção diferente, o que confirma que os trajetos são individuais; e um \code{spread} menor mantém as estrelas mais perto do símbolo.
"""),
                (136, 174, 'Laços', r"""
O primeiro teste confirma que a Ciranda é um laço sem emenda: a imagem em \(t = 0\) e em \(t = 1\) é a mesma, e ela começa em repouso. O segundo verifica que as estrelas dos cantos ficam sempre sobre a circunferência, aceitando a aproximação do meio do trajeto: entre 87\% e 100\% do raio \(R\) (a aproximação máxima é de 12\%). O terceiro confirma que o Pulso também é periódico. O último garante que o Pulso só de opacidade nunca move, amplia nem gira uma estrela, o que é a condição para usá-lo com movimento reduzido.
"""),
                (175, 189, 'Movimentos de execução única', r"""
Carimbar e Celebrar terminam em repouso, e Celebrar também começa em repouso. O último teste confere que o carimbo está invisível antes de cair e que, no instante do impacto, a estrela central tem exatamente o tamanho normal: a queda terminou e o achatamento ainda não começou.
"""),
                (190, 223, 'Constelação', r"""
A função local \code{fills} devolve o preenchimento das cinco estrelas para um nível. Os testes verificam a ordem de acendimento (os cantos primeiro, a central no nível 5), que níveis impossíveis são limitados (\(-2\) vira 0 e 9 vira 5), que a estrela mais nova é revelada pela animação enquanto as anteriores já estão cheias, e que duas Constelações iguais em conteúdo são iguais para o operador \code{==}, mesmo quando uma é constante e a outra não.
"""),
                (224, 245, 'Geometria', r"""
O primeiro teste confere os dez vértices da estrela unitária: os de índice par estão no raio 1, os de índice ímpar no raio 0,40, e o primeiro vértice é \((0, -1)\), a ponta voltada para cima. O segundo garante que o símbolo cabe no seu quadrado: para cada estrela, a distância do centro ao seu centro mais o raio não passa de 0,5. As estrelas dos cantos tocam exatamente a borda (\(0{,}38 + 0{,}12 = 0{,}50\)).
"""),
            ],
        ),
        File(
            path='test/core/animations/mosaic_layout_test.dart',
            title='core/animations/mosaic_layout_test.dart',
            objective=r"""
O arquivo testa o gerador de números do mosaico e a montagem dos ladrilhos.
""",
            trechos=[
                (1, 3, 'Importações', r"""
Os testes usam o \code{flutter_test}, que também traz o tipo \code{Offset}, e o arquivo do mosaico.
"""),
                (4, 18, 'Sequência de referência', r"""
O teste compara os cinco primeiros números do gerador com semente 7 com uma sequência de referência, com tolerância de \(10^{-15}\). São os mesmos números produzidos pela prévia em JavaScript; se as duas implementações divergirem, o mosaico do aplicativo e o da prévia deixam de ser iguais, e este teste aponta o problema.
"""),
                (19, 28, 'Mesma semente, mesmo mosaico', r"""
Duas montagens com a mesma semente devem produzir os mesmos ladrilhos, com os mesmos cantos e as mesmas cores. Esse é o determinismo que permite ao mosaico parecer igual em qualquer aparelho.
"""),
                (29, 44, 'Ladrilhos dentro da grade', r"""
Para uma grade de 6 por 6, o teste confere que há ladrilhos, que cada um tem quatro cantos, que os cantos não passam mais de 0,2 célula das bordas da grade (a deformação máxima é de 0,14 a partir de uma folga de 0,07), que a cor é um índice de 0 a 3 e que o atraso não passa de 0,68.
"""),
                (45, 51, 'Aglomerado junto à âncora', r"""
O teste conta os ladrilhos no quadrante superior direito, junto à âncora, e no quadrante inferior esquerdo, o mais distante. O primeiro deve ter mais ladrilhos, o que confirma que o mosaico rareia à medida que se afasta do canto.
"""),
            ],
        ),
        File(
            path='test/ui/animated_splash_screen_test.dart',
            title='ui/animated_splash_screen_test.dart',
            objective=r"""
O arquivo testa as regras da abertura animada: esperar o aplicativo sem atrasá-lo, fechar uma única vez, respeitar o movimento reduzido, tratar erros de inicialização e apresentar o logotipo corretamente aos leitores de tela.
""",
            trechos=[
                (1, 7, 'Importações', r"""
A biblioteca \code{dart:async} fornece o \code{Completer}, que permite ao teste decidir quando a inicialização termina.
"""),
                (8, 24, 'Montagem da abertura para teste', r"""
A função \code{_splash} monta a abertura dentro de um \code{MaterialApp} com o tema da marca e um \code{MediaQuery} que pode simular o movimento reduzido. A função \code{onFinished} é \code{finished.add}: cada chamada acrescenta o valor recebido à lista, e o teste pode contar quantas vezes a abertura terminou e com qual erro.
"""),
                (25, 46, 'Espera e fechamento único', r"""
Um \code{Completer} cria uma inicialização que só termina quando o teste mandar. O teste avança 1,8\,s, mais que a introdução de 1,7\,s, e mais 1,6\,s: a abertura não terminou e ainda há animações rodando, porque as estrelas dançam a Ciranda. Quando a inicialização termina, bastam 250\,ms (o retorno ao repouso leva no máximo 220\,ms) para a abertura fechar, sem erro. Um segundo a mais depois disso confirma que \code{onFinished} foi chamado uma única vez.
"""),
                (47, 56, 'Sem atraso artificial', r"""
Com uma inicialização já concluída (\code{Future.value()}), a abertura fecha em 300\,ms de tempo simulado, bem antes dos 1,7\,s da introdução completa: o restante é comprimido.
"""),
                (57, 69, 'Movimento reduzido', r"""
Com movimento reduzido, não há nenhuma animação rodando depois de 100\,ms, e a abertura fecha assim que a inicialização termina, já no quadro seguinte.
"""),
                (70, 83, 'Erro de inicialização', r"""
A inicialização termina com um erro (\code{completeError}). O erro é registrado pela abertura com \code{FlutterError.reportError}, e o ambiente de testes o guarda; \code{tester.takeException()} o recupera e confirma que é o \code{StateError} esperado. A abertura também fecha e entrega o mesmo erro a \code{onFinished}.
"""),
                (84, 92, 'Logotipo para leitores de tela', r"""
\code{ensureSemantics} liga a árvore de acessibilidade durante o teste. Depois da introdução, o rótulo ``Sergiporte'' é encontrado uma única vez, o que confirma que o logotipo é lido como uma palavra, e o slogan está na tela. O \code{dispose} desliga a árvore no fim.
"""),
            ],
        ),
        File(
            path='test/ui/five_stars_widgets_test.dart',
            title='ui/five_stars_widgets_test.dart',
            objective=r"""
O arquivo testa o indicador de carregamento, o reprodutor de coreografias e o símbolo parado: acessibilidade, laços, movimento reduzido, aviso de conclusão, gatilho e marcas de tempo.
""",
            trechos=[
                (1, 7, 'Importações', r"""
Os testes usam o tema, as coreografias e os dois arquivos de widgets testados.
"""),
                (8, 21, 'Montagem para teste', r"""
A função \code{_host} centraliza o widget testado numa tela com o tema da marca e permite simular o movimento reduzido pelo \code{MediaQuery}.
"""),
                (22, 30, 'Indicador anunciado', r"""
Com a árvore de acessibilidade ligada, o indicador de carregamento é encontrado pelo rótulo ``Carregando''.
"""),
                (31, 38, 'Indicador em laço', r"""
Depois de 4\,s de tempo simulado, em dez passos de 400\,ms, o indicador continua animando: a Ciranda é um laço.
"""),
                (39, 45, 'Indicador com movimento reduzido', r"""
Com movimento reduzido, o indicador continua sinalizando atividade: o Pulso só de opacidade continua rodando, embora nada se desloque na tela.
"""),
                (46, 64, 'Conclusão avisada uma vez', r"""
Um reprodutor de Reunir com 600\,ms ainda não terminou aos 300\,ms. Aos 700\,ms, mais um quadro (para o aviso agendado depois do quadro), \code{onCompleted} foi chamado exatamente uma vez e não há animações rodando.
"""),
                (65, 81, 'Salto para a pose final', r"""
Com movimento reduzido e sem coreografia alternativa, o reprodutor de Carimbar salta para a pose final: depois de um único quadro, a conclusão já foi avisada e nada está animando.
"""),
                (82, 100, 'Gatilho', r"""
A função local \code{player} monta o reprodutor com um valor de gatilho. Montar de novo com outro valor (de 0 para 1) faz o Flutter chamar \code{didUpdateWidget}, que reinicia a animação; ao fim, a conclusão foi avisada duas vezes.
"""),
                (101, 119, 'Marcas de tempo', r"""
Com Carimbar durando 1\,s e uma marca em 0,42, a marca ainda não foi atingida aos 300\,ms, foi atingida uma vez aos 600\,ms e continua com uma única ocorrência aos 1.200\,ms, depois do fim da animação.
"""),
                (120, 126, 'Símbolo com rótulo', r"""
O símbolo parado com rótulo é encontrado pelos leitores de tela pelo texto ``Símbolo do Sergiporte''. O nome do teste fala também do caso sem rótulo (o símbolo escondido), mas o teste só verifica o caso com rótulo; o caso sem rótulo fica como teste a acrescentar.
"""),
            ],
        ),
        File(
            path='test/widget_test.dart',
            title='widget_test.dart',
            objective=r"""
O arquivo contém o teste de fumaça do aplicativo: ele confere que o aplicativo inteiro abre com o banco de dados e o catálogo de verdade, passa pela abertura, mostra a apresentação na primeira vez e chega à tela inicial.
""",
            trechos=[
                (1, 7, 'Importações', r"""
O teste usa o \code{dart:io} para criar uma pasta temporária e ler os arquivos do catálogo, o \code{flutter_test}, o widget raiz, os serviços e o \code{sqflite_common_ffi}, a versão do SQLite que roda no computador.
"""),
                (8, 19, 'Serviços de verdade, num banco em memória', r"""
A chamada \code{sqfliteFfiInit()} prepara o SQLite para o computador. Dentro do teste, os serviços são abertos com o mesmo \code{AppServices.open()} do aplicativo, mas com peças de teste: o banco fica em memória, os arquivos do catálogo são lidos do disco e as fotos vão para uma pasta temporária. Esse trabalho real roda dentro de \code{tester.runAsync}, porque os testes de widgets usam um relógio falso e, sem isso, a leitura de arquivos e o banco de dados nunca terminariam.
"""),
                (20, 27, 'Da abertura à apresentação', r"""
O aplicativo é montado com a inicialização já concluída. Os \code{pump} avançam o relógio falso: 300\,ms para a introdução comprimida da abertura e mais 500\,ms para o esmaecimento entre as telas. Como o banco é novo, a primeira tela é a apresentação, com o título ``Descubra Sergipe''.
"""),
                (28, 35, 'Pular a apresentação', r"""
O teste toca em ``Pular'' e avança o relógio em seis passos de 200\,ms, tempo da transição. Depois confere a saudação ``Olá, Viajante!'' da tela inicial, com o apelido padrão, a aba ``Explorar'' na barra de navegação e, consultando o banco, que a apresentação ficou marcada como vista.
"""),
                (36, 42, 'Limpeza', r"""
No fim, o banco é fechado e a pasta temporária apagada, de novo dentro de \code{runAsync}. Assim, um teste não deixa resíduos que possam afetar outro.
"""),
            ],
        ),
    ],
)
