from build import File, Section

SECTION = Section(
    title='Banco de dados local, catálogo e serviços do aparelho',
    label='sec:dados',
    intro=r"""
O Sergiporte funciona sem internet. Tudo o que ele mostra e guarda fica num banco de dados SQLite dentro do celular, acessado pelo pacote \code{sqflite}. O banco tem dois tipos de tabela:

\begin{itemize}
\item \textbf{tabelas do catálogo}: referências, municípios, categorias, pratos, festividades, estabelecimentos, carimbos e medalhas. São preenchidas a partir dos arquivos \code{assets/data/*.json}, que acompanham o aplicativo, e a pessoa nunca as edita;
\item \textbf{tabelas da pessoa}: perfil, experiências do diário, favoritos, carimbos e medalhas desbloqueados e o livro de pontos. Nenhuma importação do catálogo toca nelas.
\end{itemize}

Esta seção documenta os quatro arquivos de \code{lib/data/services/}: o esquema do banco, a abertura do banco, o importador do catálogo e os serviços que conversam com o aparelho (pasta de fotos, câmera e galeria, navegador).

\begin{figure}[H]
\centering
\begin{tikzpicture}[node distance=0.55cm,
  box/.style={draw=teal, rounded corners=1pt, fill=white, align=center, font=\footnotesize, inner sep=4pt, minimum height=0.9cm},
  arr/.style={-{Stealth[length=5pt]}, thick, color=black!65}]
  \node[box] (json) {\texttt{assets/data/*.json}\\[-1pt]{\scriptsize catálogo empacotado}};
  \node[box, right=of json] (imp) {\texttt{SeedImporter}\\[-1pt]{\scriptsize só se a versão mudou}};
  \node[box, right=of imp] (db) {SQLite\\[-1pt]{\scriptsize \texttt{sergiporte.db}}};
  \node[box, right=of db] (repo) {Repositórios\\[-1pt]{\scriptsize consultas e gravações}};
  \draw[arr] (json) -- (imp);
  \draw[arr] (imp) -- (db);
  \draw[arr] (repo) -- (db);
\end{tikzpicture}
\caption{Do arquivo do catálogo ao banco de dados.}
\label{fig:catalogo}
\end{figure}
""",
    files=[
        File(
            path='lib/data/services/database_schema.dart',
            title='data/services/database_schema.dart',
            objective=r"""
O arquivo define o esquema do banco: os comandos SQL que criam as 26 tabelas e os índices, o número da versão do esquema e a lista das tabelas da pessoa. O desenho segue o documento \code{docs/database_design.md}. Muitas regras de negócio ficam garantidas pelo próprio banco, com restrições \code{CHECK}, chaves únicas e chaves estrangeiras, de modo que nem um erro no código consegue gravar um dado inválido.
""",
            trechos=[
                (1, 9, 'Versão do esquema', r"""
O comentário explica a divisão entre tabelas do catálogo e da pessoa e a regra de evolução: o número em \code{version} fica gravado no próprio arquivo do banco (\code{PRAGMA user_version}), e uma mudança futura no esquema entra como uma migração numerada, sem editar os comandos de criação. Assim, quem já tem o aplicativo instalado recebe a mudança sem perder os dados.
"""),
                (10, 17, 'Tabela técnica', r"""
A lista \code{create} guarda os comandos na ordem em que devem rodar. Cada comando é uma \code{String} com três aspas, que permite várias linhas. A tabela \code{app_meta} é um dicionário de chave e valor: guarda, por exemplo, a versão do catálogo importado e se a apresentação já foi vista.
"""),
                (18, 31, 'Referências bibliográficas', r"""
Cada referência tem identificador, autores, título, ano, veículo, DOI, endereço, data de acesso e observação. O DOI é único: a mesma obra não entra duas vezes. A restrição \code{CHECK} só aceita os cinco tipos de fonte da regra BR-08 (artigo revisado por pares, documento institucional, livro, trabalho acadêmico e outra), e o banco recusa qualquer outro valor.
"""),
                (32, 50, 'Municípios', r"""
A chave do município é o código do IBGE, que o \code{CHECK} limita à faixa de Sergipe (códigos que começam com 28). O nome é único e tem uma segunda versão normalizada para a busca (\code{name_search}). Há campos para microrregião, mesorregião, coordenadas e os quatro textos (resumo, história, cultura e gastronomia). O \code{content_status} começa como \code{pending} e só vira \code{published} quando há texto com fonte; é ele que decide entre mostrar o texto ou o aviso de conteúdo em preparação. O índice criado em seguida acelera a busca pelo nome normalizado.
"""),
                (51, 74, 'Categorias e pratos', r"""
A categoria tem nome único, descrição e ordem de exibição. O prato tem nome, nome normalizado, resumo obrigatório, história, preparo, nota de alérgenos, abrangência regional e dados da foto. Dois \code{CHECK} protegem regras do conteúdo: a abrangência só pode ser \code{characteristic}, \code{shared} ou \code{unknown} (regra BR-02), e a situação pode ser \code{withdrawn}, usada quando um prato sai do catálogo sem ser apagado, porque o diário pode ter registros dele.
"""),
                (75, 101, 'Ligações dos pratos', r"""
Três tabelas ligam o prato a outras coisas. \code{dish_category} liga prato e categoria; a chave primária composta impede a mesma ligação duas vezes. \code{dish_ingredient} guarda os ingredientes citados nas fontes, também com uma versão normalizada para a busca e para a medalha de ingrediente. \code{dish_municipality} liga o prato a um município e exige a referência que sustenta a ligação (regra BR-03). O \code{ON DELETE CASCADE} apaga as ligações junto com o prato. Os índices aceleram as buscas no sentido inverso, como ``pratos desta categoria''.
"""),
                (102, 115, 'Fontes de pratos e municípios', r"""
As tabelas \code{dish_reference} e \code{municipality_reference} ligam cada prato e cada município às suas referências. O campo \code{locator} guarda o trecho da fonte que sustenta o conteúdo, como ``p.~391'', mostrado ao lado da referência no aplicativo.
"""),
                (116, 144, 'Festividades', r"""
A festividade tem nome, descrição, período e situação. Ela se liga a municípios (\code{festivity_municipality}), a pratos (\code{dish_festivity}, que exige a referência da ligação) e às suas próprias fontes (\code{festivity_reference}).
"""),
                (145, 168, 'Estabelecimentos', r"""
O estabelecimento tem duas colunas obrigatórias que traduzem a regra BR-04: \code{verified_on}, a data da verificação, e \code{verification_note}, como ela foi feita. Sem elas, o banco recusa o registro. A coluna \code{is_demo} existe para separar dados de demonstração (regra BR-05), que o catálogo real nunca usa. A tabela \code{establishment_dish} liga o estabelecimento aos pratos que ele vende, cada um com a sua data de verificação. Nesta versão, nenhum estabelecimento foi verificado, e as tabelas ficam vazias.
"""),
                (169, 198, 'Carimbos, medalhas e desafios', r"""
A tabela \code{stamp} guarda os carimbos possíveis: um para cada município e um para cada prato publicado, gerados pelo importador; o tipo \code{geo} fica reservado ao check-in. A tabela \code{achievement} guarda as medalhas, com o critério em formato JSON (Seção~\ref{arq:lib-domain-gamification-achievement-criterion-dart}). A tabela \code{challenge} prepara os desafios temporários do enunciado, que ainda não têm telas.
"""),
                (199, 207, 'Perfil', r"""
O perfil é uma tabela de uma linha só: o \code{CHECK (id = 1)} impede uma segunda linha. Guarda o apelido e as datas de criação e alteração.
"""),
                (208, 232, 'Experiências', r"""
A tabela \code{experience} é o diário. A experiência pode apontar para um prato, um município e um estabelecimento; o \code{ON DELETE RESTRICT} impede apagar do catálogo algo que tenha registros. Guarda a data e a hora, o caminho relativo da foto, a nota e a anotação. O \code{CHECK} da nota aceita só inteiros de 1 a 5 (regra BR-12), e o primeiro \code{CHECK} do fim da tabela exige um prato ou um município (regra BR-11). As colunas de check-in e o segundo \code{CHECK} preparam o registro validado por localização: ele só pode existir com estabelecimento e distância medida. Os três índices aceleram as consultas por prato, por município e por data.
"""),
                (233, 258, 'Favoritos e desbloqueios', r"""
O favorito é identificado pelo tipo e pelo identificador do item, de modo que o mesmo item não é favoritado duas vezes. \code{unlocked_stamp} e \code{unlocked_achievement} guardam o que a pessoa desbloqueou e quando; o carimbo lembra a experiência que o gerou, mas o \code{ON DELETE SET NULL} mantém o carimbo se a experiência for apagada. \code{challenge_progress} guardará o progresso dos desafios, com o \code{CHECK} de que o progresso nunca passa da meta.
"""),
                (259, 269, 'O livro de pontos', r"""
A tabela \code{reward_event} é o livro de pontos: cada linha é uma concessão de XP. O total de XP da pessoa é a soma dessa tabela, e não um número guardado à parte, o que evita que o total e os registros discordem. A restrição \code{UNIQUE (rule, subject_key)} é a garantia final da regra BR-23: o banco recusa a mesma recompensa duas vezes, mesmo que o código tente. Como no carimbo, o \code{ON DELETE SET NULL} preserva os pontos quando a experiência é apagada.
"""),
                (270, 284, 'Migrações e tabelas da pessoa', r"""
O mapa \code{migrations} começa vazio, porque o esquema ainda está na versão 1; a chave é a versão de destino. A lista \code{userTables} reúne as tabelas da pessoa numa ordem que respeita as chaves estrangeiras: primeiro as que apontam para experiências, depois as experiências e por fim o perfil. É essa lista que o \emph{Apagar meus dados} usa (Seção~\ref{arq:lib-data-repositories-user-repositories-dart}).
"""),
            ],
        ),
        File(
            path='lib/data/services/database_service.dart',
            title='data/services/database_service.dart',
            objective=r"""
O arquivo abre o banco de dados. Na primeira abertura, ele cria todas as tabelas; nas seguintes, aplica as migrações que faltarem. Ele também liga as chaves estrangeiras, que o SQLite deixa desligadas por padrão.
""",
            params=[
                (r'\code{factory}', r'\code{DatabaseFactory?}', r'Fábrica do SQLite; padrão: a do celular. Os testes passam a do computador.'),
                (r'\code{path}', r'\code{String?}', r'Caminho do arquivo; padrão: \code{sergiporte.db} na pasta de bancos do aplicativo.'),
                ('retorno', r'\code{Future<Database>}', 'A conexão aberta.'),
            ],
            trechos=[
                (1, 18, 'Configuração', r"""
O pacote \code{path} é importado com o prefixo \code{p}, para que suas funções apareçam como \code{p.join}. O construtor guarda a fábrica e o caminho; o operador \code{??} usa a fábrica padrão do \code{sqflite} quando nenhuma é passada. O nome do arquivo fica numa constante.
"""),
                (19, 27, 'Abrir e ligar as chaves estrangeiras', r"""
O caminho do banco é o informado ou, por padrão, a junção da pasta de bancos do aplicativo com o nome do arquivo. O \code{openDatabase} recebe a versão do esquema e três funções. A \code{onConfigure} roda em toda abertura e liga as chaves estrangeiras com \code{PRAGMA foreign_keys = ON}; sem isso, o SQLite ignoraria os \code{REFERENCES} e os \code{ON DELETE} do esquema.
"""),
                (28, 34, 'Criar o banco', r"""
A \code{onCreate} só roda quando o arquivo ainda não existe. Ela junta todos os comandos de criação num \code{Batch}, que os envia ao banco de uma vez e numa única transação; o \code{noResult: true} dispensa os resultados, que não são usados.
"""),
                (35, 45, 'Aplicar migrações', r"""
A \code{onUpgrade} roda quando o arquivo existe com uma versão menor que a do código. O laço aplica, em ordem, as migrações de cada versão intermediária: de 1 para 3, por exemplo, roda as da versão 2 e depois as da 3. Uma versão sem migração usa uma lista vazia.
"""),
            ],
        ),
        File(
            path='lib/data/services/seed_importer.dart',
            title='data/services/seed_importer.dart',
            objective=r"""
O arquivo importa o catálogo dos arquivos JSON para o banco. A importação só acontece quando a versão em \code{catalogue.json} é diferente da gravada no banco, então a abertura normal do aplicativo não refaz o trabalho. Quando acontece, roda inteira numa transação: ou tudo entra, ou nada muda.

Três cuidados protegem o diário da pessoa. As linhas do catálogo são atualizadas no lugar, e não apagadas e recriadas, porque as experiências apontam para elas. As tabelas de ligação, que são só do catálogo, são reconstruídas do zero. E pratos ou festividades que saíram dos arquivos ficam marcados como \code{withdrawn}, em vez de apagados.
""",
            components=[
                (r'\code{AssetTextLoader}', 'Tipo', 'Função que lê um arquivo de texto do catálogo.'),
                (r'\code{CatalogueSeed}', 'Classe', 'O catálogo lido dos arquivos JSON.'),
                (r'\code{SeedImporter.read()}', 'Método', 'Lê os oito arquivos.'),
                (r'\code{importIfNeeded()}', 'Método', 'Importa só se a versão mudou.'),
                (r'\code{importSeed()}', 'Método', 'Grava o catálogo no banco.'),
                (r'\code{_upsert()}', 'Método', 'Atualiza a linha ou, se não existir, insere.'),
            ],
            trechos=[
                (1, 10, 'Importações e leitor de arquivos', r"""
O \code{dart:convert} traz o \code{jsonDecode}. O tipo \code{AssetTextLoader} descreve uma função que recebe o nome de um arquivo e devolve o texto dele. No aplicativo, essa função é o \code{rootBundle.loadString}, que lê os arquivos empacotados; nos testes, é uma leitura comum do disco.
"""),
                (11, 33, 'O catálogo lido', r"""
\code{CatalogueSeed} guarda a versão e uma lista de mapas para cada arquivo. Cada mapa é um objeto do JSON, como um prato com seus campos.
"""),
                (34, 48, 'O importador', r"""
O comentário resume as regras da importação. O importador recebe o leitor de arquivos e conhece a pasta do catálogo.
"""),
                (49, 63, 'Ler os arquivos', r"""
O \code{read} lê o \code{catalogue.json}, pega a versão e lê os outros sete arquivos com o método auxiliar \code{_list}.
"""),
                (64, 80, 'Importar só quando a versão muda', r"""
O \code{importIfNeeded} compara a versão dos arquivos com a gravada na tabela \code{app_meta}. Se forem iguais, devolve \code{false} sem tocar no banco. Se forem diferentes, ou se não houver versão gravada (primeira abertura), roda \code{importSeed} dentro de uma transação. Por isso, quem atualiza o catálogo precisa aumentar o número em \code{catalogue.json}: sem isso, os aparelhos que já têm o aplicativo não reimportam.
"""),
                (81, 99, 'Referências', r"""
O \code{importSeed} recebe um \code{DatabaseExecutor}, que pode ser o banco ou uma transação, e grava primeiro as referências, porque as demais tabelas apontam para elas. Cada referência é gravada com \code{_upsert}.
"""),
                (100, 131, 'Municípios e seus carimbos', r"""
As fontes dos municípios são apagadas e regravadas a partir dos arquivos. Cada município é atualizado ou inserido, com o nome normalizado calculado na hora; a situação padrão é \code{pending}. Depois vêm as suas referências, com o trecho de cada uma, e o carimbo do município, cujo identificador é \code{municipality:} seguido do código do IBGE. Todos os 75 municípios ganham carimbo, mesmo os que ainda não têm texto, porque uma visita a qualquer município pode ser registrada.
"""),
                (132, 154, 'Categorias e limpeza das ligações', r"""
As categorias são atualizadas ou inseridas. Em seguida, as oito tabelas de ligação são esvaziadas, como diz o comentário: elas pertencem só ao catálogo e são reconstruídas a partir dos arquivos, o que garante que uma ligação retirada do JSON desapareça do banco.
"""),
                (155, 172, 'Pratos', r"""
Antes de percorrer os pratos, todos são marcados como \code{withdrawn}. Cada prato que está nos arquivos é então atualizado ou inserido com a sua situação real; os que não estão continuam retirados. Assim, um prato retirado do catálogo some das listas, mas as experiências que apontam para ele continuam válidas.
"""),
                (173, 210, 'Ligações e carimbo do prato', r"""
Para cada prato, entram as categorias, os ingredientes (com o nome normalizado), os municípios com a nota e a referência da ligação, e as referências com o trecho. O \code{ConflictAlgorithm.ignore} dos ingredientes ignora um ingrediente repetido em vez de interromper a importação. Só um prato publicado ganha carimbo, com o identificador \code{dish:} seguido do identificador do prato.
"""),
                (211, 247, 'Festividades', r"""
As festividades seguem o mesmo caminho dos pratos: todas são marcadas como retiradas e as dos arquivos voltam com a sua situação, os seus municípios e as suas fontes. As ligações entre pratos e festividades são declaradas nos pratos, mas só são gravadas depois desse laço, como explica o comentário, porque a chave estrangeira exige que a festividade já exista.
"""),
                (248, 272, 'Estabelecimentos', r"""
Os estabelecimentos entram com a data e a nota de verificação, que o banco exige, e com \code{is_demo} sempre 0: o importador nunca grava dados de demonstração no catálogo real. Cada prato vendido entra com a sua própria data de verificação.
"""),
                (273, 288, 'Medalhas e versão', r"""
As medalhas entram com o critério convertido de volta para texto JSON por \code{jsonEncode}. Por fim, a versão do catálogo e a data da importação são gravadas em \code{app_meta}. Como tudo roda na mesma transação, a versão nova só fica gravada se a importação inteira der certo.
"""),
                (289, 307, 'Leitura e gravação auxiliares', r"""
O \code{_list} lê e decodifica um arquivo. O \code{_upsert} tenta atualizar a linha e, se nenhuma linha foi atualizada, insere. O comentário explica por que não se usa o comando \code{UPSERT} do SQL: ele não existe nas versões mais antigas do SQLite que acompanham o Android. Também não se usa \code{INSERT OR REPLACE}, que apaga a linha antiga e quebraria as experiências que apontam para ela.
"""),
                (308, 329, 'Conversões seguras', r"""
Os três métodos finais transformam um valor do JSON numa lista do tipo esperado. Se o valor não for uma lista, devolvem uma lista vazia; se for, mantêm só os itens do tipo certo, com \code{whereType}. Assim, um campo ausente ou mal escrito num arquivo não derruba a importação.
"""),
            ],
        ),
        File(
            path='lib/data/services/device_services.dart',
            title='data/services/device_services.dart',
            objective=r"""
O arquivo reúne os serviços que conversam com o aparelho e com o sistema: o aviso de que os dados da pessoa mudaram, a pasta onde as fotos são guardadas, o seletor de fotos da câmera e da galeria e a abertura de links no navegador. Ficar tudo aqui, atrás de classes simples, permite que os testes troquem cada serviço por um falso.
""",
            components=[
                (r'\code{UserDataChanges}', 'Classe', 'Avisa as telas quando os dados da pessoa mudam.'),
                (r'\code{PhotoStorageService}', 'Classe', 'Copia, encontra e apaga as fotos das experiências.'),
                (r'\code{PhotoSource}', 'Enumeração', 'Câmera ou galeria.'),
                (r'\code{PhotoPicker}', 'Classe', 'Abre a câmera ou a galeria.'),
                (r'\code{ExternalLinks}', 'Classe', 'Abre um endereço no navegador.'),
            ],
            trechos=[
                (1, 14, 'Aviso de mudança', r"""
\code{UserDataChanges} estende \code{ChangeNotifier}, a classe do Flutter que mantém uma lista de ouvintes. Quando uma experiência é salva, um favorito muda ou os dados são apagados, o repositório chama \code{markChanged}, que avisa todos os ouvintes. Os \emph{view models} das telas abertas escutam esse aviso e recarregam os dados (Seção~\ref{arq:lib-ui-viewmodels-load-view-model-dart}). Com isso, todas as telas mostram o mesmo estado sem um armazenamento global que qualquer parte pudesse alterar.
"""),
                (15, 39, 'A pasta das fotos', r"""
O serviço de fotos recebe a função que informa a pasta de documentos do aplicativo; por padrão, \code{getApplicationDocumentsDirectory}, do \code{path_provider}. O \code{initialise} descobre essa pasta uma vez, na inicialização. O \emph{getter} \code{_rootPath} lança um erro claro se alguém usar o serviço antes disso.
"""),
                (40, 51, 'Guardar uma foto', r"""
O \code{importPhoto} copia a foto escolhida para a subpasta \code{photos} e devolve o caminho \emph{relativo} a ela (regra BR-13). O banco guarda o caminho relativo porque o caminho absoluto da pasta do aplicativo pode mudar, por exemplo numa restauração de backup. O nome do arquivo usa o instante atual em microssegundos, o que evita dois arquivos com o mesmo nome, e mantém a extensão original (ou \code{.jpg}).
"""),
                (52, 69, 'Encontrar e apagar fotos', r"""
O \code{fileFor} transforma um caminho relativo guardado no banco no arquivo de verdade. O \code{delete} apaga uma foto, se ela existir (regra BR-16), e o \code{deleteAll} apaga a pasta inteira, usado pelo \emph{Apagar meus dados}.
"""),
                (70, 92, 'Câmera e galeria', r"""
A enumeração \code{PhotoSource} diz de onde vem a foto. O \code{PhotoPicker} usa o pacote \code{image_picker}: o \code{pick} abre a câmera ou a galeria e devolve o caminho da imagem escolhida, ou \code{null} se a pessoa cancelar. A foto é reduzida para no máximo 1600 pixels de lado e comprimida com qualidade 85, o que economiza espaço sem perda visível na tela do celular. Como diz o comentário, o sistema só pede permissão para a câmera ou para as fotos neste momento (regra BR-29), e não ao abrir o aplicativo.
"""),
                (93, 108, 'Abrir links', r"""
O \code{ExternalLinks.open} transforma o texto num endereço com \code{Uri.tryParse}, que devolve \code{null} em vez de lançar erro quando o texto não é um endereço válido. O \code{launchUrl}, do \code{url_launcher}, abre o endereço num aplicativo externo, normalmente o navegador. Qualquer exceção vira \code{false}, e quem chamou mostra uma mensagem (Seção~\ref{arq:lib-app-routes-dart}).
"""),
            ],
        ),
    ],
)
