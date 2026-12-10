from build import File, Section

MODELS = [
    File(
        path='lib/data/models/catalogue_models.dart',
        title='data/models/catalogue_models.dart',
        objective=r"""
O arquivo define as classes que representam o catálogo depois de lido do banco: referência, citação, categoria, município, prato, festividade, estabelecimento e as composições que cada página mostra. Todas são imutáveis (campos \code{final} e construtor \code{const}): uma tela recebe um objeto pronto e não consegue alterá-lo por engano. Quem cria esses objetos são os repositórios, a partir das linhas do banco, com os construtores \code{fromMap}.
""",
        components=[
            (r'\code{BibliographicReference}', 'Classe', 'Uma fonte, com link, rótulo do tipo e citação no estilo ABNT.'),
            (r'\code{Citation}', 'Classe', 'Uma fonte citada por um conteúdo, com o trecho.'),
            (r'\code{FoodCategory}', 'Classe', 'Uma categoria de comida.'),
            (r'\code{Municipality}', 'Classe', 'Um município, com os quatro textos e a situação do conteúdo.'),
            (r'\code{MunicipalityListItem}', 'Classe', 'Município numa lista, com quantidade de pratos e se já foi visitado.'),
            (r'\code{DishListItem}', 'Classe', 'Prato numa lista.'),
            (r'\code{Dish}', 'Classe', 'Prato completo, com o rótulo da abrangência regional.'),
            (r'\code{DishMunicipalityLink}, \code{FestivityLink}', 'Classes', 'Ligações do prato, cada uma com a sua fonte.'),
            (r'\code{DishDetail}', 'Classe', 'Tudo o que a página do prato mostra.'),
            (r'\code{Festivity}, \code{FestivityDetail}', 'Classes', 'Festividade e a sua página.'),
            (r'\code{Establishment}', 'Classe', 'Estabelecimento verificado.'),
            (r'\code{MunicipalityDetail}', 'Classe', 'Tudo o que a página do município mostra.'),
        ],
        trechos=[
            (1, 4, 'Biblioteca', r"""
A diretiva \code{library;} sem nome permite que o comentário de documentação do topo valha para o arquivo inteiro.
"""),
            (5, 45, 'A referência bibliográfica', r"""
A referência tem os mesmos campos da tabela \code{bibliographic_reference}. O construtor \code{fromMap} recebe uma linha do banco, que é um mapa do nome da coluna para o valor, e converte cada valor para o tipo certo. O ponto de exclamação em \code{map['id']!} afirma que o valor não é nulo, porque a coluna é obrigatória; as colunas opcionais são lidas com \code{as String?}.
"""),
            (46, 54, 'O link da fonte', r"""
O \emph{getter} \code{link} devolve o endereço que o botão da referência abre: o endereço do DOI, quando há DOI, porque ele continua válido mesmo se a revista mudar de site; senão, o endereço guardado.
"""),
            (55, 70, 'O rótulo do tipo de fonte', r"""
O \code{sourceTypeLabel} traduz o tipo da fonte para o rótulo mostrado ao lado dela, como pede a regra BR-08: quem lê sabe se está diante de um artigo revisado por pares ou de um documento institucional.
"""),
            (71, 84, 'A citação', r"""
O \code{citation} monta a citação no estilo da ABNT: autores, título, veículo e ano. Um \code{StringBuffer} junta os pedaços, e os campos ausentes são pulados sem deixar pontuação sobrando.
"""),
            (85, 110, 'Citação e categoria', r"""
\code{Citation} junta uma referência ao trecho que sustenta um conteúdo (\code{locator}), como ``p.~391''. \code{FoodCategory} é a categoria de comida; o nome da classe evita conflito com a classe \code{Category} do próprio Flutter.
"""),
            (111, 160, 'O município', r"""
O município tem o código do IBGE, o nome, a situação do conteúdo, a microrregião e a mesorregião e os quatro textos. O \code{hasContent} diz se há conteúdo publicado; quando não há, a tela mostra o aviso de conteúdo em preparação, em vez de um texto genérico (regra BR-06). O \code{regionLine} junta microrregião e mesorregião numa linha só, separadas por um ponto médio.
"""),
            (161, 195, 'Itens de lista', r"""
As listas não precisam de todos os campos. \code{MunicipalityListItem} leva o município, quantos pratos estão ligados a ele e se a pessoa já registrou uma experiência lá. \code{DishListItem} leva o necessário para o cartão do prato: nome, resumo, abrangência, se já foi provado, se é favorito e os nomes das categorias.
"""),
            (196, 251, 'O prato', r"""
\code{Dish} tem todos os campos da página do prato. O método estático \code{scopeLabel} traduz a abrangência regional em linguagem simples: ``Característico de Sergipe, segundo as fontes'', ``Presente em Sergipe e em outras regiões'' ou ``Abrangência regional não determinada pelas fontes''. As três frases deixam claro que a classificação vem das fontes, e não de uma opinião do aplicativo (regra BR-02).
"""),
            (252, 276, 'Ligações do prato', r"""
\code{DishMunicipalityLink} é um município ligado ao prato, com a nota da ligação e a referência que a sustenta (regra BR-03). \code{FestivityLink} é uma festividade ligada ao prato, também com a sua referência.
"""),
            (277, 303, 'A página do prato', r"""
\code{DishDetail} reúne tudo o que a página do prato mostra: o prato, as categorias, os ingredientes, os municípios, as festividades, os estabelecimentos, as citações, quantas experiências a pessoa registrou e se o prato é favorito. O \code{tried} diz se o prato já foi provado.
"""),
            (304, 342, 'Festividade', r"""
\code{Festivity} tem nome, descrição e período. \code{FestivityDetail} acrescenta os municípios, os pratos e as citações, para a página da festividade.
"""),
            (343, 395, 'Estabelecimento', r"""
\code{Establishment} carrega os campos de verificação obrigatórios e o nome do município, que vem de uma junção com a tabela de municípios. O \code{kindLabel} traduz o tipo do estabelecimento para o rótulo mostrado na tela.
"""),
            (396, 417, 'A página do município', r"""
\code{MunicipalityDetail} reúne o município, os pratos, as festividades, os estabelecimentos, as citações, quantas experiências a pessoa registrou lá, se o carimbo do município já foi desbloqueado e se ele é favorito.
"""),
        ],
    ),
    File(
        path='lib/data/models/user_models.dart',
        title='data/models/user_models.dart',
        objective=r"""
O arquivo define as classes dos dados da pessoa: a experiência do diário, o rascunho editado pelo formulário, o perfil, os carimbos, as medalhas, o resumo do passaporte e o resultado de salvar uma experiência. Esses dados ficam só no aparelho (regra BR-14).
""",
        components=[
            (r'\code{Experience}', 'Classe', 'Uma experiência registrada.'),
            (r'\code{ExperienceDraft}', 'Classe', 'O que o formulário edita, com a validação.'),
            (r'\code{Profile}', 'Classe', 'O perfil local.'),
            (r'\code{StampView}, \code{AchievementView}', 'Classes', 'Um carimbo e uma medalha do passaporte.'),
            (r'\code{PassportView}', 'Classe', 'Tudo o que o passaporte e a tela inicial mostram.'),
            (r'\code{UnlockedReward}, \code{SaveResult}', 'Classes', 'O que uma experiência salva desbloqueou.'),
            (r'\code{FavouriteItem}', 'Classe', 'Um prato ou município favorito.'),
        ],
        trechos=[
            (1, 8, 'Biblioteca e importações', r"""
O arquivo usa três tipos do domínio: o critério de medalha, o nível e o progresso de um critério.
"""),
            (9, 62, 'A experiência', r"""
A experiência guarda o identificador, a data e a hora do acontecido, a data de criação, o prato e o município (com os nomes, que vêm de junções com as tabelas do catálogo), o caminho relativo da foto, a nota e a anotação. As datas são guardadas no banco como texto no formato ISO 8601 e convertidas com \code{DateTime.parse}. O \code{title} monta o título mostrado no diário: ``Queijada em São Cristóvão'' quando há prato e município, só um deles quando falta o outro.
"""),
            (63, 94, 'O rascunho e a validação', r"""
\code{ExperienceDraft} é o que o formulário edita; o \code{id} nulo indica uma experiência nova. O \code{problems} devolve, em português, o que impede salvar: falta de prato e de município (regra BR-11) ou uma nota fora de 1 a 5 (regra BR-12). Uma lista vazia significa rascunho válido. Os \code{if} dentro da lista só acrescentam as mensagens que se aplicam.
"""),
            (95, 102, 'O perfil', r"""
O perfil local guarda o apelido e, futuramente, uma foto. Não há conta nem servidor (regra BR-28).
"""),
            (103, 140, 'Carimbos e medalhas', r"""
\code{StampView} é um carimbo como o passaporte o mostra: tipo, título e se está desbloqueado. \code{AchievementView} é uma medalha com nome, descrição, critério, progresso atual e se está desbloqueada.
"""),
            (141, 174, 'O resumo do passaporte', r"""
\code{PassportView} reúne o apelido, o XP, o nível, quantos pratos foram provados entre os publicados, quantos municípios foram visitados, os carimbos, as medalhas e o total de experiências. Os dois \emph{getters} contam os carimbos e as medalhas desbloqueados.
"""),
            (175, 194, 'O resultado de salvar', r"""
\code{UnlockedReward} é uma recompensa pronta para aparecer na animação de celebração: o tipo (carimbo de prato, carimbo de município ou medalha) e o título. \code{SaveResult} traz o identificador da experiência salva, as recompensas e o XP ganho; o \code{hasRewards} diz se há algo para celebrar.
"""),
            (195, 203, 'O favorito', r"""
\code{FavouriteItem} é um prato ou um município da lista de favoritos, com o nome já resolvido para exibição.
"""),
        ],
    ),
]

REPOS = [
    File(
        path='lib/data/repositories/catalogue_repository.dart',
        title='data/repositories/catalogue_repository.dart',
        objective=r"""
O repositório do catálogo faz todas as leituras do conteúdo publicado: categorias, listas de pratos com busca e filtros, páginas de prato, de município e de festividade, estabelecimentos, referências, os destaques do dia e os fatos que o motor de recompensas precisa. Ele só lê: o catálogo é gravado pelo importador.
""",
        components=[
            (r'\code{DishFilter}', 'Classe', 'Busca e filtros da lista de sabores.'),
            (r'\code{categories()}', 'Método', 'Categorias que têm pratos publicados.'),
            (r'\code{dishes()}', 'Método', 'Lista de pratos com busca e filtros.'),
            (r'\code{dish()}', 'Método', 'Tudo da página de um prato.'),
            (r'\code{municipalities()}, \code{municipality()}', 'Métodos', 'Lista e página de municípios.'),
            (r'\code{festivities()}, \code{festivity()}', 'Métodos', 'Lista e página de festividades.'),
            (r'\code{establishments()}, \code{references()}', 'Métodos', 'Estabelecimentos verificados e todas as fontes.'),
            (r'\code{featured()}', 'Método', 'Prato e município do dia.'),
            (r'\code{loadFacts()}', 'Método', 'Fatos do catálogo para as recompensas.'),
        ],
        trechos=[
            (1, 6, 'Importações', r"""
O repositório usa o \code{sqflite}, o motor de recompensas (para o identificador dos carimbos e os fatos do catálogo), a normalização da busca e os modelos.
"""),
            (7, 31, 'Os filtros da lista de sabores', r"""
\code{DishFilter} guarda o texto da busca, as categorias escolhidas, o município, e os interruptores ``só provados'' e ``só favoritos''. O comentário cita a regra BR-32: filtros de tipos diferentes se somam (E), e opções do mesmo tipo se alternam (OU); escolher duas categorias mostra os pratos de uma ou de outra. O \code{isEmpty} diz se nenhum filtro está ativo.
"""),
            (32, 42, 'Trechos de SQL reutilizados', r"""
O repositório recebe a conexão no construtor. As duas constantes são trechos de SQL usados em várias consultas: \code{_triedSql} vale 1 quando existe alguma experiência com o prato, e \code{_favouriteSql}, quando o prato está nos favoritos. O \code{EXISTS} para na primeira linha encontrada, o que é mais rápido que contar todas.
"""),
            (43, 52, 'Categorias', r"""
O \code{categories} devolve só as categorias que têm pelo menos um prato publicado, na ordem definida no catálogo. Assim, a tela de filtros não oferece uma categoria vazia.
"""),
            (53, 84, 'Busca e filtros', r"""
O \code{dishes} monta a cláusula \code{WHERE} aos pedaços. Sempre entra a condição de prato publicado. A busca é normalizada e procurada tanto no nome quanto nos ingredientes, com \code{LIKE} e o curinga \texttt{\%} dos dois lados, o que encontra o texto em qualquer posição: buscar ``coco'' acha a cocada e os pratos que levam coco. Para as categorias, é montada uma lista de pontos de interrogação, um para cada categoria escolhida, usada no \code{IN}. O município, os provados e os favoritos acrescentam as suas condições. Os valores nunca são colados no texto do SQL: vão na lista \code{args}, e o \code{sqflite} os passa separados, o que impede que um texto digitado altere a consulta.
"""),
            (85, 109, 'Montar os itens da lista', r"""
O \code{_dishItems} executa a consulta da lista com a cláusula recebida. Além dos campos do prato, calcula na própria consulta se ele foi provado, se é favorito e os nomes das suas categorias, juntados por \code{group_concat}. O \code{_dishItem} converte cada linha num \code{DishListItem}: os valores 0 e 1 do SQLite viram \code{bool}, e os nomes das categorias são separados de volta numa lista.
"""),
            (110, 164, 'A página do prato: consultas', r"""
O \code{dish} busca o prato publicado; se não existir, devolve \code{null}, e a tela mostra uma mensagem. Em seguida faz uma consulta para cada parte da página: categorias, ingredientes, municípios com a nota e a referência da ligação, festividades publicadas com a sua referência, estabelecimentos verificados (\code{is_demo = 0}), citações com o trecho, quantas experiências a pessoa registrou e se o prato é favorito. Nas junções com \code{bibliographic_reference}, o \code{r.*} traz todas as colunas da referência na mesma linha.
"""),
            (165, 190, 'A página do prato: montagem', r"""
As linhas viram objetos dos modelos. Como cada linha de município e de festividade já traz as colunas da referência, \code{BibliographicReference.fromMap} pode ser chamado com a mesma linha. As festividades usam apelidos de coluna (\code{festivity_id}, \code{festivity_name}) porque a referência também tem colunas \code{id} e \code{name}.
"""),
            (191, 219, 'Lista de municípios', r"""
O \code{municipalities} aceita uma busca pelo nome e a opção de mostrar só os municípios com conteúdo. Para cada município, a consulta conta os pratos publicados ligados a ele e verifica se há alguma experiência lá. A expressão \texttt{\$\{...\}} dentro do texto insere a cláusula \code{WHERE} só quando há condições.
"""),
            (220, 269, 'A página do município', r"""
O \code{municipality} reúne o município, os pratos ligados a ele (reaproveitando \code{_dishItems}), as festividades publicadas, os estabelecimentos verificados, as citações, quantas experiências a pessoa registrou ali e se o carimbo do município já foi desbloqueado. O identificador do carimbo vem do motor de recompensas, para não ser escrito em dois lugares.
"""),
            (270, 315, 'Festividades', r"""
O \code{festivities} lista as festividades publicadas, com busca opcional. O \code{festivity} monta a página de uma festividade: os municípios, os pratos ligados e as citações.
"""),
            (316, 333, 'Estabelecimentos e referências', r"""
O \code{establishments} lista só estabelecimentos reais (\code{is_demo = 0}), com o nome do município. O \code{references} devolve todas as fontes do catálogo, ordenadas por autor e ano, para a tela \emph{Referências}.
"""),
            (334, 354, 'Destaques do dia', r"""
O \code{featured} escolhe o prato do dia e o município do dia. A escolha não é sorteada: a semente é o número de dias desde 1º de janeiro de 2026, e o resto da divisão pelo tamanho da lista dá a posição. Assim, o destaque muda todo dia, mas é o mesmo durante o dia inteiro e em todas as aberturas. O município do dia é escolhido só entre os que têm conteúdo. O retorno é um \emph{record}, um par de valores do Dart 3. O \code{facts} apenas repassa para \code{loadFacts}.
"""),
            (355, 389, 'Fatos para as recompensas', r"""
O \code{loadFacts} é estático e recebe um \code{DatabaseExecutor}, para poder rodar dentro da transação de salvar uma experiência. Ele lê os pratos publicados, os agrupa por categoria e por ingrediente (só os publicados) e define a coleção inicial: se a chave \code{collection:colecao-inicial} existir em \code{app_meta}, é a lista gravada ali; senão, todos os pratos publicados. Nesta versão a chave não existe, então a medalha \emph{Sergipano de carteirinha} vale para todos os pratos do guia.
"""),
            (390, 405, 'Auxiliares', r"""
O \code{_isFavourite} conta as linhas de favorito de um item. O \code{_citation} converte uma linha com as colunas da referência e o trecho numa \code{Citation}.
"""),
        ],
    ),
    File(
        path='lib/data/repositories/experience_repository.dart',
        title='data/repositories/experience_repository.dart',
        objective=r"""
O repositório do diário lista, encontra, salva e apaga experiências. Salvar uma experiência e conceder as recompensas que ela gera acontecem numa única transação (regra BR-15): se algo falhar no meio, nada é gravado, e o diário e o passaporte nunca ficam em desacordo.

Uma decisão de projeto aparece no comentário da classe: apagar uma experiência não tira os pontos, os carimbos nem as medalhas que ela rendeu. O carimbo é uma lembrança, e retirá-lo convidaria a apagar e registrar de novo para ganhar outra vez; como as chaves do livro de pontos são únicas, registrar de novo não rende nada.
""",
        components=[
            (r'\code{list()}, \code{find()}', 'Métodos', 'Experiências, das mais recentes para as mais antigas, e uma experiência.'),
            (r'\code{save()}', 'Método', 'Valida, grava e concede as recompensas.'),
            (r'\code{delete()}', 'Método', 'Apaga a experiência e a foto que ninguém mais usa.'),
            (r'\code{_grantRewards()}', 'Método', 'Avalia e grava as recompensas dentro da transação.'),
            (r'\code{loadProgress()}', 'Método', 'As descobertas a partir das experiências gravadas.'),
        ],
        trechos=[
            (1, 10, 'Importações', r"""
O repositório usa o \code{jsonDecode} para ler os critérios das medalhas, o \code{sqflite}, o domínio das recompensas, os modelos, os serviços do aparelho e o repositório do catálogo.
"""),
            (11, 28, 'A classe e a consulta base', r"""
O repositório recebe o banco, o serviço de fotos e o aviso de mudança. A constante \code{_select} é a consulta base das experiências, com os nomes do prato e do município. O \code{LEFT JOIN} mantém a experiência mesmo quando ela não tem prato ou não tem município.
"""),
            (29, 54, 'Listar e encontrar', r"""
O \code{list} aceita filtrar por município ou por prato e ordena da experiência mais recente para a mais antiga; o identificador desempata experiências na mesma data. O \code{find} busca uma experiência pelo identificador.
"""),
            (55, 75, 'Salvar: validação e valores', r"""
O \code{save} começa pela validação do rascunho; se houver problemas, lança um \code{ArgumentError} com as mensagens em português, que o formulário mostra. Dentro da transação, monta os valores da linha: a data e a hora em ISO 8601, a foto, a nota, a anotação (vazia vira nula) e o tipo \code{free}, o registro livre que funciona em qualquer lugar (regra BR-17).
"""),
            (76, 106, 'Salvar: inserir ou atualizar', r"""
Sem identificador, a experiência é inserida, com a data de criação. Com identificador, a linha antiga é lida para descobrir se a foto foi trocada; se a experiência sumiu enquanto o formulário estava aberto, uma mensagem explica. Depois da atualização, as recompensas são avaliadas ainda dentro da transação. Só depois que a transação termina a foto substituída é apagada, se nenhuma outra experiência a usar, e o aviso de mudança faz as telas abertas se atualizarem.
"""),
            (107, 139, 'Apagar', r"""
O \code{delete} lê o caminho da foto antes de apagar a linha. A foto só é apagada se nenhuma outra experiência a usar (regra BR-16), conferido pelo \code{_deletePhotoIfUnused}. As recompensas ficam, como explica o comentário da classe.
"""),
            (140, 169, 'Recompensas: os fatos', r"""
O \code{_grantRewards} roda dentro da transação, recebendo o \code{Transaction}. Ele carrega os fatos do catálogo, as descobertas sem contar a própria experiência (o estado ``antes''), as concessões já feitas, os carimbos e as medalhas já desbloqueados e as regras das medalhas, com os critérios lidos do JSON guardado no banco.
"""),
            (170, 182, 'Recompensas: avaliação', r"""
O motor recebe tudo isso e a experiência resumida em \code{ExperienceChange}. Como o motor é Dart puro, a regra de recompensas é a mesma testada nos testes de unidade.
"""),
            (183, 225, 'Recompensas: gravação', r"""
Cada concessão vai para o livro de pontos com a experiência que a gerou. Cada carimbo novo é procurado na tabela de carimbos (um prato retirado do catálogo pode não ter carimbo), gravado como desbloqueado e acrescentado à lista de recompensas com o título. As medalhas seguem o mesmo caminho. O \code{ConflictAlgorithm.ignore} faz o banco ignorar, em vez de falhar, uma recompensa que por algum motivo já exista: as chaves únicas são a segunda proteção da regra BR-23. O resultado leva o identificador da experiência, as recompensas e o XP ganho, que a tela usa na animação de celebração.
"""),
            (226, 252, 'As descobertas', r"""
O \code{loadProgress} lê todas as experiências, menos a indicada em \code{excludingExperience}, e monta os conjuntos de pratos, de municípios e de pratos com foto. É estático para servir tanto à transação de salvar quanto ao passaporte.
"""),
            (253, 260, 'Texto em branco', r"""
O \code{_blankToNull} tira os espaços das pontas da anotação e guarda \code{null} quando não sobra nada, para que uma anotação só com espaços não apareça como anotação vazia.
"""),
        ],
    ),
    File(
        path='lib/data/repositories/user_repositories.dart',
        title='data/repositories/user_repositories.dart',
        objective=r"""
O arquivo reúne quatro repositórios pequenos dos dados da pessoa: o passaporte, os favoritos, o perfil e o \emph{Apagar meus dados}.
""",
        components=[
            (r'\code{PassportRepository}', 'Classe', 'XP, nível, carimbos e medalhas com progresso.'),
            (r'\code{FavouritesRepository}', 'Classe', 'Marcar e listar favoritos.'),
            (r'\code{ProfileRepository}', 'Classe', 'Apelido e se a apresentação já foi vista.'),
            (r'\code{UserDataRepository}', 'Classe', 'Apaga todos os dados da pessoa.'),
        ],
        trechos=[
            (1, 13, 'Importações', r"""
Os repositórios usam o domínio das recompensas e dos níveis, os modelos, o esquema (para a lista das tabelas da pessoa), os serviços do aparelho e os outros dois repositórios.
"""),
            (14, 32, 'Passaporte: XP e totais', r"""
O \code{load} do passaporte carrega os fatos do catálogo e as descobertas. O comentário registra a regra: o XP total é a soma do livro de pontos, calculada na hora com \code{SUM}, e não um contador guardado. O \code{COALESCE} transforma o resultado nulo de uma tabela vazia em 0.
"""),
            (33, 46, 'Passaporte: carimbos', r"""
Os carimbos de prato vêm da tabela de carimbos, com a marca de desbloqueado calculada pelo \code{LEFT JOIN} com os desbloqueios. Aparecem os carimbos dos pratos publicados e também os já desbloqueados de pratos retirados, para que nenhuma conquista suma. Os carimbos de município ligam o identificador guardado como texto ao código do IBGE com \code{CAST}.
"""),
            (47, 70, 'Passaporte: medalhas', r"""
Para cada medalha, o critério é lido do JSON e o progresso é calculado pelo motor. Uma medalha indisponível só aparece se já tiver sido ganha, como diz o comentário: uma conquista continua visível mesmo que o catálogo mude.
"""),
            (71, 96, 'Passaporte: montagem', r"""
O resumo leva o apelido (ou o padrão), o XP, o nível calculado pela tabela de níveis, os pratos provados entre os publicados, os municípios visitados, os carimbos, as medalhas e o total de experiências. O \code{_stamp} converte uma linha num \code{StampView}.
"""),
            (97, 140, 'Favoritos', r"""
O \code{toggle} tenta apagar o favorito; se nada foi apagado, ele não existia e é inserido. O retorno diz se o item ficou favorito. O \code{list} junta os favoritos aos nomes dos pratos e dos municípios; o \code{COALESCE} pega o nome que existir. Itens sem nome, como um prato que saiu do catálogo, são filtrados.
"""),
            (141, 161, 'Perfil', r"""
O perfil tem o apelido padrão ``Viajante'' e um limite de 30 caracteres. Sem linha no banco, o \code{load} devolve o perfil padrão, então a tela inicial sempre tem um nome para a saudação.
"""),
            (162, 186, 'Salvar o apelido', r"""
O apelido é limpo de espaços nas pontas; vazio, volta ao padrão; longo demais, é cortado. A gravação tenta atualizar a linha 1 e, se ela não existe, insere. O aviso de mudança faz a saudação da tela inicial mudar na hora.
"""),
            (187, 205, 'A apresentação', r"""
Se a apresentação já foi vista fica guardado na tabela \code{app_meta}, com a chave \code{onboarding_done} e o valor \code{'1'}. Essa chave não faz parte das tabelas da pessoa, então apagar os dados não faz a apresentação voltar.
"""),
            (206, 224, 'Apagar meus dados', r"""
O \code{deleteAll} cumpre a regra BR-30: apaga, numa transação, todas as tabelas da pessoa, na ordem da lista do esquema, e depois a pasta de fotos. O catálogo fica intacto. O aviso de mudança faz todas as telas abertas voltarem ao estado inicial.
"""),
        ],
    ),
]

SECTIONS = [
    Section(
        title='Modelos e repositórios',
        label='sec:repositorios',
        intro=r"""
Os repositórios são a ponte entre as telas e o banco de dados: eles fazem as consultas SQL, convertem as linhas em objetos dos modelos e gravam as alterações. As telas nunca escrevem SQL. Essa separação segue o padrão MVVM recomendado no guia de arquitetura do Flutter: a tela desenha, o \emph{view model} guarda o estado da tela e o repositório cuida dos dados.

\begin{figure}[H]
\centering
\begin{tikzpicture}[node distance=0.55cm,
  box/.style={draw=teal, rounded corners=1pt, fill=white, align=center, font=\footnotesize, inner sep=4pt, minimum height=0.9cm},
  arr/.style={-{Stealth[length=5pt]}, thick, color=black!65}]
  \node[box] (view) {Tela\\[-1pt]{\scriptsize widgets}};
  \node[box, right=of view] (vm) {\emph{View model}\\[-1pt]{\scriptsize estado da tela}};
  \node[box, right=of vm] (repo) {Repositório\\[-1pt]{\scriptsize SQL e modelos}};
  \node[box, right=of repo] (db) {SQLite};
  \draw[arr] (view) -- (vm);
  \draw[arr] (vm) -- (repo);
  \draw[arr] (repo) -- (db);
\end{tikzpicture}
\caption{As camadas do aplicativo (MVVM).}
\label{fig:mvvm}
\end{figure}
""",
        files=MODELS + REPOS,
    ),
]
