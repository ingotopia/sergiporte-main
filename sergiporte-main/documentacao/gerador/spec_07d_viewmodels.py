from build import File, Section

VIEWMODELS = [
    File(
        path='lib/ui/viewmodels/load_view_model.dart',
        title='ui/viewmodels/load_view_model.dart',
        objective=r"""
O arquivo define um \emph{view model} genérico, usado pelas telas que mostram um único dado carregado de um repositório, como a página de um prato ou o passaporte. Ele expõe três estados (carregando, com dados e com erro) e recarrega sozinho quando os dados da pessoa mudam em outra tela.
""",
        params=[
            (r'\code{_loader}', r'\code{Future<T> Function()}', 'Função que busca o dado no repositório.'),
            (r'\code{changes}', r'\code{UserDataChanges?}', 'Aviso de mudança; quando informado, o dado é recarregado a cada mudança.'),
        ],
        trechos=[
            (1, 4, 'Importações', r"""
O \code{foundation} traz o \code{ChangeNotifier}; os serviços do aparelho trazem o aviso de mudança.
"""),
            (5, 21, 'Construção', r"""
A classe é genérica em \code{T}, o tipo do dado: \code{LoadViewModel<DishDetail>}, por exemplo, carrega a página de um prato. Ela estende \code{ChangeNotifier}, de modo que a tela pode escutá-la e se redesenhar quando o estado muda. O construtor recebe a função de carga, inscreve o \code{reload} no aviso de mudança (se houver) e já começa a primeira carga. Os campos privados guardam o dado, o erro, se está carregando e se o objeto já foi descartado.
"""),
            (22, 27, 'Estado exposto', r"""
Os \emph{getters} deixam a tela ler o dado e o erro sem poder alterá-los. O \code{loading} só é verdadeiro na primeira carga: numa recarga, a tela continua mostrando o dado antigo até o novo chegar, em vez de piscar um indicador de carregamento.
"""),
            (28, 43, 'Carregar', r"""
O \code{reload} chama a função de carga dentro de um \code{try}. Com sucesso, guarda o dado e limpa o erro; com falha, guarda o erro. O bloco \code{finally} roda nos dois casos: marca o fim da carga e avisa a tela, a menos que o objeto já tenha sido descartado, porque avisar depois do descarte é um erro no Flutter.
"""),
            (44, 50, 'Descartar', r"""
O \code{dispose} marca o descarte e cancela a inscrição no aviso de mudança. Sem isso, o aviso continuaria chamando um objeto de uma tela já fechada.
"""),
        ],
    ),
    File(
        path='lib/ui/viewmodels/explore_view_model.dart',
        title='ui/viewmodels/explore_view_model.dart',
        objective=r"""
O arquivo define o \emph{view model} da seção Explorar. Uma única caixa de busca serve às quatro listas (sabores, municípios, estabelecimentos e tradições), e a lista de sabores tem ainda os filtros por categoria, município, provados e favoritos. O \emph{view model} guarda a busca e os filtros, refaz as consultas quando eles mudam e entrega os resultados à tela.
""",
        components=[
            (r'\code{setQuery()}', 'Método', 'Muda a busca, com uma pequena espera.'),
            (r'\code{toggleCategory()}, \code{setMunicipality()}', 'Métodos', 'Filtros de categoria e de município.'),
            (r'\code{toggleTried()}, \code{toggleFavourites()}', 'Métodos', 'Filtros de provados e de favoritos.'),
            (r'\code{clearFilters()}', 'Método', 'Limpa os filtros.'),
            (r'\code{_reload()}', 'Método', 'Refaz as consultas e descarta resultados velhos.'),
        ],
        trechos=[
            (1, 8, 'Importações', r"""
O \code{dart:async} traz o \code{Timer}, usado para esperar a pausa na digitação. Os demais arquivos são os modelos, o repositório do catálogo e o aviso de mudança.
"""),
            (9, 22, 'Construção e controle interno', r"""
O construtor recebe o repositório e o aviso de mudança, inscreve a recarga no aviso (um prato provado muda a lista ``só provados'') e faz a primeira carga. O \code{_debounce} é o temporizador da busca, e o \code{_generation} é um contador de consultas, explicado adiante.
"""),
            (23, 46, 'Filtros e resultados', r"""
Os campos privados guardam a busca e os filtros; os públicos guardam os resultados das cinco consultas. Os \emph{getters} expõem os filtros sem permitir alteração direta; o conjunto de categorias é devolvido como \code{Set.unmodifiable}, uma cópia que não aceita mudanças. O \code{hasDishFilters} diz se algum filtro está ativo, para a tela mostrar o botão de limpar.
"""),
            (47, 53, 'Busca com espera', r"""
Cada letra digitada chama \code{setQuery}, mas a consulta só roda 250\,ms depois da última letra: o temporizador anterior é cancelado e um novo é criado. Assim, digitar ``queijada'' faz uma consulta, e não oito.
"""),
            (54, 85, 'Os filtros', r"""
O \code{toggleCategory} tira a categoria do conjunto se ela estiver lá, ou a acrescenta se não estiver; o \code{remove} devolve \code{true} quando removeu. O município guarda o código e o nome, mostrado na etiqueta do filtro. Os dois interruptores invertem o valor. Cada mudança refaz as consultas na hora, sem espera, porque é um toque, e não uma digitação.
"""),
            (86, 112, 'Recarregar sem resultados velhos', r"""
O \code{_reload} incrementa o contador e guarda o número desta consulta. Depois faz as cinco consultas, que levam algum tempo. Se, nesse meio-tempo, outra consulta começou, o número guardado não é mais o atual, e os resultados desta são descartados, como diz o comentário. Sem esse cuidado, uma consulta lenta e antiga poderia chegar depois de uma rápida e nova e mostrar resultados de uma busca que a pessoa já trocou.
"""),
            (113, 120, 'Descartar', r"""
O \code{dispose} cancela o temporizador e a inscrição no aviso de mudança.
"""),
        ],
    ),
    File(
        path='lib/ui/viewmodels/experience_form_view_model.dart',
        title='ui/viewmodels/experience_form_view_model.dart',
        objective=r"""
O arquivo define o \emph{view model} do formulário de experiência, usado tanto para registrar quanto para editar. Ele carrega as listas de pratos e de municípios, guarda o que a pessoa escolhe, cuida da foto e salva.

O comentário da classe registra um cuidado com as fotos: a foto escolhida é copiada para a pasta do aplicativo na hora (regra BR-13), e as cópias que acabam sem uso, porque a pessoa cancelou ou trocou de foto, são apagadas quando o formulário fecha.
""",
        components=[
            (r'\code{_load()}', 'Método', 'Carrega as listas e, na edição, a experiência.'),
            (r'\code{setDish()}, \code{setMunicipality()}', 'Métodos', 'Escolhem prato e município.'),
            (r'\code{setDate()}, \code{setTime()}', 'Métodos', 'Mudam a data e a hora.'),
            (r'\code{setRating()}, \code{setNote()}', 'Métodos', 'Nota e anotação.'),
            (r'\code{pickPhoto()}, \code{removePhoto()}', 'Métodos', 'Escolhem ou tiram a foto.'),
            (r'\code{save()}', 'Método', 'Valida e salva; devolve o resultado com as recompensas.'),
        ],
        trechos=[
            (1, 7, 'Importações', r"""
O formulário usa os serviços do aplicativo, os modelos do catálogo e da pessoa e os serviços do aparelho.
"""),
            (8, 22, 'Construção', r"""
O construtor recebe os serviços e, opcionalmente, o identificador da experiência (edição) ou o prato e o município já escolhidos, quando o formulário é aberto a partir da página de um prato ou de um município. Logo em seguida começa a carga.
"""),
            (23, 44, 'Estado do formulário', r"""
O conjunto \code{_copiedPhotos} guarda as fotos copiadas nesta sessão do formulário, e o \code{_savedPhoto}, a foto que está gravada numa experiência. Os campos públicos guardam o estado da tela (carregando, salvando e a mensagem de erro), os valores escolhidos e as listas para os seletores. A data começa com o instante atual. O \code{isEditing} diz se é uma edição.
"""),
            (45, 62, 'Nomes escolhidos', r"""
Os dois \emph{getters} procuram nas listas o nome do prato e do município escolhidos, para mostrar nos campos do formulário.
"""),
            (63, 84, 'Carregar', r"""
O \code{_load} busca todos os pratos e municípios. Na edição, busca a experiência e copia os seus valores para o formulário; se ela não existir mais, uma mensagem explica. No fim, avisa a tela.
"""),
            (85, 116, 'Mudar os valores', r"""
Cada método muda um valor e avisa a tela; escolher um prato ou um município apaga a mensagem de erro anterior. A data e a hora são guardadas juntas: mudar a data preserva a hora, e mudar a hora preserva a data. Na nota, tocar de novo na mesma estrela limpa a nota, porque ela é opcional. A anotação não avisa a tela, porque o campo de texto já mostra o que é digitado.
"""),
            (117, 140, 'A foto', r"""
O \code{pickPhoto} abre a câmera ou a galeria. Se a pessoa cancelar, nada muda (regra BR-13). Se escolher, a foto é copiada na hora para a pasta do aplicativo, e a cópia é lembrada em \code{_copiedPhotos}. Se a câmera ou a galeria não abrirem, por exemplo por falta de permissão, uma mensagem explica o que fazer. O \code{removePhoto} só tira a foto do formulário; o arquivo é apagado ao fechar, se não for usado.
"""),
            (141, 172, 'Salvar', r"""
O \code{save} monta o rascunho e confere os problemas antes de chamar o repositório, para mostrar a mensagem sem esperar o banco. Durante a gravação, \code{saving} fica verdadeiro, e o botão mostra ``Salvando...''. Com sucesso, a foto salva passa a ser a gravada, e o resultado, com as recompensas, volta para a tela. Qualquer falha vira uma mensagem para tentar de novo, e o \code{finally} sempre desliga o \code{saving}.
"""),
            (173, 190, 'Aviso e limpeza', r"""
O \code{_notify} só avisa a tela se o objeto ainda não foi descartado. No \code{dispose}, as fotos copiadas nesta sessão que não ficaram gravadas numa experiência são apagadas, como diz o comentário. Assim, cancelar o formulário depois de tirar três fotos não deixa três arquivos perdidos no celular.
"""),
        ],
    ),
]

COMMON = File(
    path='lib/ui/widgets/common.dart',
    title='ui/widgets/common.dart',
    objective=r"""
O arquivo reúne widgets pequenos usados por várias telas: o título de seção, o bloco de texto com título, o estado vazio, a caixa de aviso, a etiqueta e o widget que mostra os estados de carregamento de um \emph{view model}. Concentrá-los aqui mantém o visual igual em todo o aplicativo.
""",
    components=[
        (r'\code{SectionHeader}', 'Widget', 'Título curto em maiúsculas acima de uma seção.'),
        (r'\code{InfoBlock}', 'Widget', 'Parágrafo com título numa página de conteúdo.'),
        (r'\code{EmptyState}', 'Widget', 'Estado vazio ou indisponível, sempre com mensagem.'),
        (r'\code{NoticeBox}', 'Widget', 'Aviso numa caixa com borda.'),
        (r'\code{TagLabel}', 'Widget', 'Etiqueta estática, como uma categoria.'),
        (r'\code{LoadStateView}', 'Widget', r'Carregando, erro ou dados de um \code{LoadViewModel}.'),
    ],
    trechos=[
        (1, 7, 'Importações', r"""
Os widgets usam a biblioteca \code{material}, as cores, a tipografia, o \emph{view model} de carga e o indicador de carregamento das cinco estrelas.
"""),
        (8, 36, 'Título de seção', r"""
O \code{SectionHeader} escreve o título em maiúsculas, pequeno, com espaçamento entre letras e em vermelho escuro, e aceita uma ação opcional à direita, como um botão. O \code{Semantics(header: true)} avisa os leitores de tela de que o texto é um título, o que permite navegar de seção em seção.
"""),
        (37, 60, 'Bloco de texto', r"""
O \code{InfoBlock} mostra um título e um parágrafo, como a história de um prato ou a cultura de um município. O título também é marcado como cabeçalho para os leitores de tela.
"""),
        (61, 100, 'Estado vazio', r"""
O \code{EmptyState} aparece quando não há o que mostrar: um ícone, um título, uma mensagem e uma ação opcional. O comentário cita a regra BR-06: um estado vazio sempre explica o motivo, e nunca é preenchido com conteúdo de exemplo. O \code{...<Widget>[...]} espalha os itens de uma lista dentro de outra, aqui só quando há ação.
"""),
        (101, 131, 'Caixa de aviso', r"""
O \code{NoticeBox} é uma caixa com borda, ícone e texto. Serve para o aviso de que as receitas variam, para o aviso honesto de conteúdo em preparação e para as regras de verificação. A cor do ícone muda conforme o tipo de aviso, mas o texto sempre diz do que se trata.
"""),
        (132, 152, 'Etiqueta', r"""
O \code{TagLabel} é uma etiqueta estática, que não reage a toques, como as categorias de um prato ou os ingredientes. Com \code{highlighted}, fica amarela.
"""),
        (153, 189, 'Estados de carregamento', r"""
O \code{LoadStateView} recebe um \code{LoadViewModel} e uma função que desenha os dados. Enquanto carrega, mostra o indicador das cinco estrelas. Se houve erro e não há dados, mostra um estado vazio com o botão \emph{Tentar de novo} e a lembrança de que os dados continuam guardados. Se o dado não existe, como um prato retirado do catálogo, mostra a mensagem recebida. Só então desenha os dados. Todas as telas de detalhe usam esse widget, e por isso tratam os três estados do mesmo jeito.
"""),
    ],
)

WIDGETS = [
    File(
        path='lib/ui/widgets/catalogue_widgets.dart',
        title='ui/widgets/catalogue_widgets.dart',
        objective=r"""
O arquivo define os widgets do catálogo: o cartão de prato das listas, a linha de município e a lista de referências que aparece no fim de cada página de conteúdo.
""",
        components=[
            (r'\code{DishCard}', 'Widget', 'Cartão de prato: nome, categorias, resumo e se já foi provado.'),
            (r'\code{_DiscoveryMark}', 'Widget', 'Marca de prato provado ou não provado.'),
            (r'\code{MunicipalityTile}', 'Widget', 'Linha de município na lista.'),
            (r'\code{ReferenceList}, \code{ReferenceTile}', 'Widgets', 'As fontes de uma página, numeradas, com o trecho.'),
        ],
        trechos=[
            (1, 8, 'Importações', r"""
Os widgets usam as cores, a tipografia, os modelos do catálogo, os widgets comuns e o símbolo das cinco estrelas.
"""),
            (9, 24, 'O cartão de prato e o leitor de tela', r"""
O \code{DishCard} é um botão inteiro. O \code{Semantics} dá a ele um rótulo único para os leitores de tela, com o nome e o estado (``já provado'', ``favorito''), e o \code{excludeSemantics} esconde os textos internos, para que o leitor não leia o cartão aos pedaços. O \code{InkWell} faz o efeito de toque e chama \code{onTap}.
"""),
            (25, 76, 'O desenho do cartão', r"""
O cartão tem fundo branco quente e borda clara. À esquerda fica a marca de descoberta; à direita, o nome do prato na fonte dos títulos, o coração quando é favorito, as categorias como etiquetas e o resumo, cortado em três linhas com reticências.
"""),
            (77, 101, 'A marca de descoberta', r"""
A marca é um círculo: vermelho com o símbolo das cinco estrelas quando o prato já foi provado, creme com o ícone de talheres quando não. O comentário explica a escolha: a diferença está na forma, e não só na cor, o que ajuda quem não distingue bem as cores.
"""),
            (102, 130, 'A linha de município', r"""
O \code{MunicipalityTile} mostra o nome, a microrregião e a mesorregião e quantos pratos estão ligados ao município. O ícone muda quando a pessoa já registrou uma experiência lá, com um rótulo para os leitores de tela, e a etiqueta amarela ``Conteúdo'' indica os municípios com texto publicado.
"""),
            (131, 159, 'A lista de referências', r"""
A \code{ReferenceList} mostra o título ``Referências'' e uma linha para cada citação, numerada a partir de 1. Uma página sem citações não mostra nada; na prática isso não acontece, porque o catálogo exige ao menos uma fonte para cada conteúdo (regra BR-01).
"""),
            (160, 215, 'Uma referência', r"""
O \code{ReferenceTile} mostra o número, a citação no estilo da ABNT e, embaixo, o tipo da fonte e o trecho citado. Quando a referência tem DOI ou endereço, a linha inteira pode ser tocada para abri-la, e o ícone de abrir aparece à direita, com rótulo para os leitores de tela.
"""),
        ],
    ),
    File(
        path='lib/ui/widgets/passport_widgets.dart',
        title='ui/widgets/passport_widgets.dart',
        objective=r"""
O arquivo define os widgets do passaporte: o carimbo, a medalha com progresso, o resumo do nível com a animação da Constelação e o contador.
""",
        components=[
            (r'\code{StampBadge}', 'Widget', 'Carimbo: redondo para pratos, quadrado para municípios.'),
            (r'\code{MedalTile}', 'Widget', 'Medalha com critério e barra de progresso.'),
            (r'\code{LevelSummary}', 'Widget', 'Nível: Constelação, nome, pontos e barra.'),
            (r'\code{CounterTile}', 'Widget', 'Número com rótulo.'),
        ],
        trechos=[
            (1, 10, 'Importações', r"""
Além das cores e da tipografia, o arquivo usa as coreografias e os tempos da linguagem de animação, os modelos da pessoa e a tabela de níveis.
"""),
            (11, 32, 'O carimbo', r"""
O comentário explica a regra visual: carimbos de prato são redondos e carimbos de município são quadrados, de modo que a coleção se lê pela forma, e não só pela cor; um carimbo bloqueado é só um contorno claro. O rótulo para os leitores de tela diz o tipo, o nome e se o carimbo foi conquistado.
"""),
            (33, 66, 'O desenho do carimbo', r"""
O carimbo conquistado tem borda grossa vermelha e o símbolo das cinco estrelas; o bloqueado tem borda fina e um ícone apagado (talheres ou marcador de lugar). O nome fica embaixo, em até duas linhas, mais forte quando conquistado.
"""),
            (67, 100, 'A medalha', r"""
O \code{MedalTile} limita o progresso mostrado à meta, para que ``12 de 10'' apareça como ``10 de 10''. O rótulo para os leitores de tela lê o nome, a descrição e o progresso. O círculo é amarelo com o símbolo quando a medalha foi ganha e creme com um cadeado quando não.
"""),
            (101, 132, 'Critério e progresso', r"""
Ao lado do círculo ficam o nome, a descrição e, conforme o caso, a palavra ``Conquistada'' ou uma barra de progresso com o número atual e a meta. O progresso vem do motor de recompensas (Seção~\ref{arq:lib-domain-gamification-reward-engine-dart}).
"""),
            (133, 184, 'O resumo do nível', r"""
O \code{LevelSummary} toca a coreografia Constelação da linguagem de animação: uma estrela acesa por nível. Ao lado ficam o nome do nível, os pontos e quanto falta para o próximo nível (ou ``nível máximo''), e uma barra com o progresso dentro do nível. O parâmetro \code{onRed} troca as cores para quando o resumo aparece sobre o fundo vermelho, como na tela inicial.
"""),
            (185, 208, 'O contador', r"""
O \code{CounterTile} mostra um número grande e um rótulo, como ``12 pratos provados''. O rótulo para os leitores de tela junta os dois numa frase.
"""),
        ],
    ),
    File(
        path='lib/ui/widgets/picker_sheet.dart',
        title='ui/widgets/picker_sheet.dart',
        objective=r"""
O arquivo define uma folha de seleção com busca, aberta de baixo para cima, usada para escolher o prato e o município no formulário de experiência e o município no filtro da lista de sabores. Com 36 pratos e 75 municípios, uma lista simples seria difícil de percorrer; a busca resolve.
""",
        params=[
            (r'\code{title}', r'\code{String}', 'Título da folha.'),
            (r'\code{options}', r'\code{List<PickerOption<T>>}', 'As opções, com valor, rótulo e subtítulo.'),
            (r'\code{searchHint}', r'\code{String}', 'Texto de dica da busca.'),
            ('retorno', r'\code{Future<T?>}', r'O valor escolhido, ou \code{null} se a folha for fechada.'),
        ],
        trechos=[
            (1, 14, 'Importações e opção', r"""
A folha usa a normalização da busca. A classe \code{PickerOption} é genérica: o valor pode ser o identificador de um prato (texto) ou o código de um município (inteiro).
"""),
            (15, 32, 'Abrir a folha', r"""
A função \code{showPickerSheet} abre a folha com \code{showModalBottomSheet}. O \code{isScrollControlled} permite que a folha ocupe mais da metade da tela, e o \code{showDragHandle} mostra a alça para arrastá-la. O \code{Future} devolvido conclui com o valor passado ao \code{Navigator.pop}.
"""),
            (33, 55, 'Filtrar as opções', r"""
A folha é um \code{StatefulWidget}, porque guarda o texto da busca. A cada mudança, as opções são filtradas comparando os textos já normalizados, como no resto do aplicativo: ``sao'' encontra ``São Cristóvão''. A altura é três quartos da tela.
"""),
            (56, 98, 'O desenho da folha', r"""
O espaçamento inferior acompanha o teclado (\code{viewInsetsOf}), para que o campo de busca não fique escondido. A folha mostra o título, o campo de busca e a lista; sem resultados, mostra ``Nada encontrado.''. O \code{ListView.builder} só constrói as linhas visíveis, e o toque numa linha fecha a folha devolvendo o valor.
"""),
        ],
    ),
]

SECTIONS = [
    Section(
        title='View models e widgets das telas',
        label='sec:viewmodels',
        intro=r"""
Os \emph{view models} guardam o estado das telas e falam com os repositórios. Eles estendem \code{ChangeNotifier}: quando o estado muda, chamam \code{notifyListeners}. As telas criam o \emph{view model} com o \code{ChangeNotifierProvider}, do pacote \code{provider}, que também o descarta quando a tela fecha, e se redesenham dentro de um \code{Consumer} a cada aviso. Os widgets desta seção são peças visuais reaproveitadas por várias telas.
""",
        files=VIEWMODELS + [COMMON] + WIDGETS,
    ),
]
