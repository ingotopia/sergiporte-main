from build import File, Section

SECTION = Section(
    title='Regras do domínio: busca, datas, níveis e recompensas',
    label='sec:dominio',
    intro=r"""
A pasta \code{lib/domain/} guarda as regras do aplicativo que não dependem de telas nem de banco de dados: como comparar textos na busca, quantos pontos vale cada descoberta, quando uma medalha é ganha e em que nível a pessoa está. São funções e classes de Dart puro, sem Flutter e sem acesso a arquivos. Isso tem uma vantagem prática: cada regra é testada com testes de unidade simples e rápidos (Seção~\ref{sec:testes-inc2}). A seção também traz o formatador de datas de \code{lib/core/utils/}, usado pelas telas do diário.

O sistema de recompensas segue o enunciado (seção~7) e o documento \code{docs/gamification.md}:

{\small
\begin{longtable}{@{}L{\dimexpr 0.42\linewidth-1.68\tabcolsep\relax}L{\dimexpr 0.18\linewidth-0.72\tabcolsep\relax}L{\dimexpr 0.40\linewidth-1.60\tabcolsep\relax}@{}}
\toprule
\textbf{Descoberta} & \textbf{XP} & \textbf{Concedida uma vez por} \\
\midrule
\endfirsthead
\toprule
\textbf{Descoberta} & \textbf{XP} & \textbf{Concedida uma vez por} \\
\midrule
\endhead
\bottomrule
\endfoot
Primeira experiência com um prato & 10 & prato \\
Primeira foto de um prato & 5 & prato \\
Primeira experiência num município & 25 & município \\
Todos os pratos de uma categoria provados & 50 & categoria \\
\end{longtable}
}

Os níveis vêm do total de XP: 1, \emph{Aprendiz de sabores} (0); 2, \emph{Aventureiro gastronômico} (100); 3, \emph{Explorador sergipano} (250); 4, \emph{Mestre dos sabores} (500); 5, \emph{Embaixador de Sergipe} (1000).
""",
    files=[
        File(
            path='lib/domain/search/normalise.dart',
            title='domain/search/normalise.dart',
            objective=r"""
O arquivo define a função que prepara textos para a busca. O SQLite compara textos letra por letra, e a sua função \code{lower()} não remove acentos: sem tratamento, quem digitasse ``pirao'' não encontraria ``Pirão''. A solução é guardar cada nome pesquisável uma segunda vez, já normalizado, e normalizar a busca da pessoa do mesmo jeito antes de comparar.
""",
            params=[
                (r'\code{input}', r'\code{String}', 'Texto original, como ``Pé-de-moleque''.'),
                ('retorno', r'\code{String}', 'Texto em minúsculas, sem acentos e com espaços simples, como ``pe de moleque''.'),
            ],
            trechos=[
                (1, 6, 'O problema e a regra', r"""
O comentário cita a regra de negócio BR-31 e dá exemplos: ``PIRÃO'', ``pirão'' e ``pirao'' viram ``pirao'', e ``São Cristóvão'' vira ``sao cristovao''.
"""),
                (7, 12, 'Percorrer o texto', r"""
A função escreve o resultado num \code{StringBuffer}, que junta pedaços de texto sem criar uma nova \code{String} a cada letra. O texto é posto em minúsculas e percorrido por \emph{runes}, os códigos Unicode de cada caractere. Cada caractere é procurado na tabela \code{_folding}; se estiver lá, é trocado pela letra sem acento, e se não estiver, fica como está.
"""),
                (13, 25, 'Espaços', r"""
Espaços, tabulações e quebras de linha não são escritos na hora: a variável \code{pendingSpace} só lembra que há um espaço pendente, e só se o resultado já tiver alguma letra. O espaço é escrito antes da próxima letra. Com isso, uma sequência de espaços vira um espaço só, e os espaços do começo e do fim desaparecem.
"""),
                (26, 58, 'Tabela de letras', r"""
A tabela \code{const} liga cada letra acentuada do português, e algumas comuns em nomes, à letra simples correspondente; o ``ç'' vira ``c''. O hífen e os dois tipos de apóstrofo viram espaço, como explica o comentário: assim ``pé-de-moleque'' é encontrado por quem digita ``pe de moleque''.
"""),
            ],
        ),
        File(
            path='lib/core/utils/date_format.dart',
            title='core/utils/date_format.dart',
            objective=r"""
O arquivo formata datas e horas em português do Brasil, sem depender de um pacote externo. O diário usa esses formatos nas listas, nos detalhes e no agrupamento por mês.
""",
            trechos=[
                (1, 16, 'Nomes dos meses', r"""
A classe \code{abstract final} só agrupa funções estáticas. A lista dos meses fica em minúsculas, como se escreve em português no meio de uma frase.
"""),
                (17, 31, 'Os quatro formatos', r"""
Cada função tem no comentário um exemplo do resultado. \code{long} escreve a data por extenso; \code{short}, no formato dia/mês/ano; \code{time}, horas e minutos; e \code{monthYear}, o mês e o ano, usado nos títulos dos grupos do diário. Como \code{DateTime} numera os meses de 1 a 12 e as listas começam em 0, o índice é \code{month - 1}. A função auxiliar \code{_two} completa com zero à esquerda os números de um algarismo.
"""),
            ],
        ),
        File(
            path='lib/domain/gamification/level_table.dart',
            title='domain/gamification/level_table.dart',
            objective=r"""
O arquivo define os cinco níveis do passaporte e a função que descobre o nível de uma pessoa a partir do seu total de XP.
""",
            components=[
                (r'\code{Level}', 'Classe', 'Um nível: número, nome, XP mínimo e XP do próximo nível.'),
                (r'\code{progressFor()}', 'Método', 'Progresso dentro do nível, de 0 a 1.'),
                (r'\code{LevelTable.levels}', 'Constante', 'Os cinco níveis, em ordem.'),
                (r'\code{LevelTable.forXp()}', 'Função', 'O nível alcançado com um total de XP.'),
            ],
            trechos=[
                (1, 21, 'A classe Level', r"""
Um nível tem número (de 1 a 5, que é também o número de estrelas acesas no desenho da Constelação), nome e o XP mínimo. O campo \code{nextXp} é o XP mínimo do nível seguinte; no último nível ele é nulo, e o \emph{getter} \code{isLast} usa isso para dizer que não há nível acima.
"""),
                (22, 31, 'Progresso dentro do nível', r"""
O \code{progressFor} calcula quanto do caminho até o próximo nível já foi feito. Com 175 XP no nível 2 (de 100 a 250), por exemplo, o progresso é $(175-100)/(250-100) = 0{,}5$. O resultado é limitado ao intervalo de 0 a 1, e no último nível é sempre 1. É esse número que enche a barra de progresso do passaporte.
"""),
                (32, 54, 'A tabela de níveis', r"""
A lista constante traz os cinco níveis com os limites da regra BR-24. A função \code{forXp} percorre a lista em ordem e guarda o último nível cujo mínimo foi alcançado; como os níveis estão em ordem crescente, esse é o nível atual.
"""),
            ],
        ),
        File(
            path='lib/domain/gamification/achievement_criterion.dart',
            title='domain/gamification/achievement_criterion.dart',
            objective=r"""
O arquivo define o critério de uma medalha. Os critérios não ficam escritos no código das telas: eles são dados, lidos do arquivo \code{assets/data/achievements.json} e guardados no banco, como pede a regra BR-25. Assim, uma medalha nova pode entrar no catálogo sem mudar o código, desde que use um dos tipos conhecidos.
""",
            components=[
                (r'\code{AchievementCriterion}', 'Classe', 'Tipo do critério e seus parâmetros.'),
                (r'\code{fromJson()}', 'Construtor', 'Lê o critério do JSON.'),
                (r'\code{toJson()}', 'Método', 'Escreve o critério para guardar no banco.'),
            ],
            trechos=[
                (1, 13, 'Os tipos de critério', r"""
O comentário lista os sete tipos que o motor de recompensas entende: pratos diferentes; pratos diferentes de uma categoria; municípios diferentes; uma categoria completa; pratos feitos com um ingrediente; uma coleção completa; e check-in em municípios diferentes. O último depende do check-in por localização, que ainda não existe.
"""),
                (14, 31, 'Campos e leitura do JSON', r"""
O critério tem um tipo obrigatório e parâmetros opcionais: a quantidade (\code{count}, 1 por padrão), a categoria, o ingrediente e a coleção, usados conforme o tipo. O construtor \code{fromJson} lê cada campo do mapa; a quantidade é lida como \code{num} e convertida para inteiro, para aceitar tanto \code{3} quanto \code{3.0}.
"""),
                (32, 47, 'Nomes dos tipos', r"""
Os nomes dos tipos ficam em constantes, para que o motor e os testes usem sempre a mesma grafia; um erro de digitação vira erro de compilação, e não uma medalha que nunca é ganha.
"""),
                (48, 57, 'Escrita do JSON', r"""
O \code{toJson} faz o caminho inverso. Os \code{if} dentro do mapa só incluem os parâmetros que existem, de modo que o texto guardado no banco fica igual ao do arquivo de origem.
"""),
            ],
        ),
        File(
            path='lib/domain/gamification/reward_engine.dart',
            title='domain/gamification/reward_engine.dart',
            objective=r"""
O arquivo contém o motor de recompensas: dado o que a pessoa já descobriu e uma nova experiência, ele calcula quais pontos, carimbos e medalhas essa experiência rende. O motor é Dart puro: não lê o banco, não desenha nada e não guarda estado. Quem o usa (o repositório do diário, Seção~\ref{arq:lib-data-repositories-experience-repository-dart}) entrega os fatos e grava o resultado.

Duas regras guiam o motor. Uma recompensa nunca é concedida duas vezes (BR-23): o motor só propõe o que ainda não foi dado, e o banco, com chaves únicas, é a segunda proteção. E uma medalha que depende de dados que o catálogo ainda não tem não aparece nem é concedida.
""",
            components=[
                (r'\code{CatalogueFacts}', 'Classe', 'O que o catálogo publicado diz: pratos, categorias, ingredientes e coleções.'),
                (r'\code{ProgressState}', 'Classe', 'O que a pessoa já descobriu.'),
                (r'\code{ExperienceChange}', 'Classe', 'A parte de uma experiência que importa para as recompensas.'),
                (r'\code{RewardEvent}', 'Classe', 'Uma concessão de XP, com regra e assunto.'),
                (r'\code{AchievementRule}', 'Classe', 'Uma medalha e seu critério.'),
                (r'\code{CriterionProgress}', 'Classe', 'Progresso rumo a um critério.'),
                (r'\code{RewardOutcome}', 'Classe', 'As recompensas novas de uma experiência.'),
                (r'\code{RewardRules}', 'Classe', 'Nomes das regras e pontos de cada uma.'),
                (r'\code{RewardEngine}', 'Classe', 'O motor: disponibilidade, progresso e avaliação.'),
            ],
            trechos=[
                (1, 19, 'Os fatos do catálogo', r"""
\code{CatalogueFacts} resume o catálogo do ponto de vista das recompensas. A constante \code{empty} é um catálogo vazio, útil em testes e como valor inicial.
"""),
                (20, 40, 'Campos e categorias de um prato', r"""
São quatro conjuntos: os pratos publicados; os pratos de cada categoria; os pratos de cada ingrediente, com o nome do ingrediente já normalizado para a busca; e as coleções, listas fixas de pratos. O método \code{categoriesOf} devolve as categorias de um prato. A marca \code{sync*} faz dele um gerador: cada \code{yield} entrega um resultado, sem montar uma lista inteira.
"""),
                (41, 68, 'O estado das descobertas', r"""
\code{ProgressState} guarda o que a pessoa já descobriu: os pratos e os municípios com pelo menos uma experiência e os pratos com pelo menos uma foto. O método \code{including} devolve um novo estado com uma experiência a mais, sem alterar o original. Os \code{if} dentro dos conjuntos só acrescentam o que existe: uma experiência sem prato não acrescenta prato, e uma experiência sem foto não acrescenta prato fotografado.
"""),
                (69, 92, 'Experiência e concessão', r"""
\code{ExperienceChange} guarda só o que importa para as recompensas: o prato, o município e se há foto. \code{RewardEvent} é uma concessão de XP; o par regra e assunto (por exemplo, \code{first_taste} e \code{dish:queijada}) é único no livro de pontos. A função \code{grantKey} junta os dois num texto só, usado para saber rapidamente se uma concessão já foi feita.
"""),
                (93, 118, 'Medalha e progresso', r"""
\code{AchievementRule} liga o identificador de uma medalha ao seu critério. \code{CriterionProgress} guarda quanto já foi feito (\code{current}) e quanto é preciso (\code{target}). O critério está cumprido quando a meta é positiva e foi alcançada, e a fração, usada nas barras de progresso das medalhas, fica entre 0 e 1. Uma meta zero significa critério impossível, e a fração é 0.
"""),
                (119, 135, 'O resultado de uma avaliação', r"""
\code{RewardOutcome} reúne as concessões de XP, os carimbos novos e as medalhas novas. O \code{isEmpty} diz se a experiência não rendeu nada, e o \code{xp} soma os pontos de todas as concessões com \code{fold}, que percorre a lista acumulando um valor.
"""),
                (136, 148, 'A tabela de pontos', r"""
\code{RewardRules} guarda os nomes das quatro regras e quantos pontos cada uma vale, como na tabela do início desta seção. Mudar um valor aqui muda a regra em todo o aplicativo.
"""),
                (149, 165, 'O motor e os identificadores de carimbo', r"""
O \code{RewardEngine} recebe os fatos do catálogo no construtor e não muda depois. A constante \code{municipalityCount} guarda os 75 municípios de Sergipe, segundo o IBGE. As funções \code{dishStampId} e \code{municipalityStampId} montam os identificadores dos carimbos, como \code{dish:queijada} e \code{municipality:2803500}.
"""),
                (166, 190, 'Medalhas disponíveis', r"""
O \code{isAvailable} decide se uma medalha pode ser ganha com o catálogo atual. Uma medalha de pratos diferentes exige que existam pratos publicados suficientes; uma de categoria, que a categoria tenha pratos suficientes; uma de municípios, que a quantidade não passe de 75; uma de ingrediente, que haja pratos suficientes com ele; e uma de coleção, que todos os pratos da coleção estejam publicados. O caso \code{default} cobre o check-in, que ainda não existe, e qualquer tipo desconhecido: a medalha fica indisponível. Medalhas indisponíveis não aparecem no passaporte, então ninguém vê uma meta impossível.
"""),
                (191, 218, 'Progresso de um critério', r"""
O \code{progress} mede quanto falta para cada tipo de critério. Os conjuntos são cruzados com \code{intersection}: para ``pratos diferentes'', conta os pratos descobertos que estão publicados; para uma categoria, os descobertos que pertencem a ela; para um ingrediente, os descobertos feitos com ele. Uma coleção tem como meta o seu próprio tamanho. O cruzamento com os pratos publicados faz com que um prato retirado do catálogo deixe de contar para medalhas novas.
"""),
                (219, 238, 'Avaliar uma experiência', r"""
O \code{evaluate} é o coração do motor. Ele recebe o estado anterior, a experiência nova, as concessões já feitas, os carimbos e as medalhas já desbloqueados e a lista de medalhas. Primeiro calcula o estado depois da experiência. A função interna \code{grant} só acrescenta uma concessão se a chave dela ainda não estiver entre as já feitas.
"""),
                (239, 256, 'Recompensas do prato', r"""
Se a experiência tem um prato publicado, ela pode render a primeira experiência com o prato, a primeira foto (se houver foto) e o carimbo do prato, se ainda não existir. Depois, para cada categoria do prato, confere se todos os pratos dela foram descobertos; se sim, concede o bônus de categoria completa. Como a concessão é única por categoria, completar a mesma categoria de novo não rende nada.
"""),
                (257, 269, 'Recompensas do município', r"""
Se a experiência tem um município, ela pode render o bônus do primeiro registro naquele município e o carimbo dele. Um município conta mesmo sem prato, o que permite registrar uma visita sem escolher um sabor.
"""),
                (270, 282, 'Medalhas novas', r"""
Por fim, o motor percorre as medalhas. Pula as já desbloqueadas e as indisponíveis, e acrescenta as que o novo estado cumpre. O resultado traz as três listas.
"""),
                (283, 299, 'Funções auxiliares', r"""
\code{_hasCompleteCategory} diz se alguma categoria com pratos foi completada, usado pela medalha \emph{Guardião dos sabores}. \code{_ingredientDishes} devolve os pratos de um ingrediente; o nome é normalizado antes da consulta, porque as chaves do mapa também estão normalizadas, e assim ``Mangaba'' e ``mangaba'' dão o mesmo resultado.
"""),
            ],
        ),
    ],
)
