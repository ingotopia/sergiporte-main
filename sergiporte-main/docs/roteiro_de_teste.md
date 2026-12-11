# Roteiro de teste do Sergiporte

Este roteiro é para quem vai testar o app num celular Android. São cerca de
20 minutos. Anote o que não acontecer como descrito em **Resultado esperado**.

## Antes de começar

1. Receba o arquivo `app-release.apk` e copie para o celular.
2. Toque no arquivo. Se o Android pedir, permita **instalar apps de fontes
   desconhecidas** para o aplicativo que está abrindo o arquivo.
3. O Android pode avisar que o app é de desenvolvedor desconhecido: é esperado,
   porque esta versão de teste não passou pela Play Store. Confirme a instalação.
4. Abra o **Sergiporte**.

## Passo a passo

| # | O que fazer | Resultado esperado |
|---|---|---|
| 1 | Abrir o app pela primeira vez | Cinco estrelas se juntam e formam o símbolo; depois aparece a apresentação "Descubra Sergipe" |
| 2 | Tocar em **Avançar** até a última página e em **Começar** | Três páginas; ao final, a tela **Início** com "Olá, Viajante!" |
| 3 | Na **Início**, ver os destaques | Um sabor e um município em destaque |
| 4 | Ir em **Explorar** › **Sabores** | Lista com 36 sabores |
| 5 | Buscar `queijada`; depois buscar o ingrediente `coco` | A busca encontra a queijada; com "coco", aparecem pratos que levam coco |
| 6 | Abrir **Queijada** | Faixa vermelha com o nome, "Característico de Sergipe, segundo as fontes", ingredientes citados, municípios, festividade e referências com a página de cada fonte |
| 7 | Tocar numa referência | Abre o artigo no navegador (precisa de internet) |
| 8 | Tocar no coração do prato | O coração fica cheio; o prato aparece em **Perfil** › **Favoritos** |
| 9 | Em **Explorar** › **Municípios**, ver a lista e abrir **Lagarto** | Onze municípios (as dez maiores cidades de Sergipe e Indiaroba); Lagarto tem texto sobre a comida da cidade, com as fontes |
| 10 | Abrir um município sem conteúdo, como **Itabaiana** | Aviso honesto de que o conteúdo está em preparação, sem texto inventado |
| 11 | Buscar `indiaroba` em **Explorar** › **Municípios** | O resumo diz "1 município encontrado" |
| 12 | Abrir **Explorar** › **Tradições** | Três festividades; abrir uma mostra os pratos ligados a ela |
| 13 | Num prato, tocar em **Registrar experiência**, escolher um município, dar uma nota, adicionar uma foto (câmera ou galeria) e **Salvar experiência** | O app pede permissão para a câmera ou a galeria; depois de salvar, aparece a animação do carimbo com os pontos ganhos |
| 14 | Abrir **Passaporte** | Nível, pontos (XP), carimbos do prato e do município e as medalhas |
| 15 | No **Passaporte**, abrir o **Diário de experiências** | O registro aparece com a foto; dá para abrir, editar e apagar |
| 16 | Registrar de novo o **mesmo** prato | Salva, mas não dá de novo os pontos de "primeira vez" |
| 17 | Registrar um prato de outra categoria e de outro município | Novo carimbo de município e novos pontos |
| 18 | Em **Perfil**, mudar o apelido | A saudação da Início muda |
| 19 | Fechar o app (tirar da lista de recentes) e abrir de novo | Não mostra mais a apresentação; o diário, os favoritos e o passaporte continuam lá |
| 20 | Ligar o modo avião e navegar | Tudo funciona, menos abrir as referências no navegador |
| 21 | Em **Perfil**, **Apagar meus dados** › **Apagar tudo** | Diário, fotos, favoritos e passaporte voltam a zero; o catálogo continua |

## Como relatar um problema

Para cada problema, anote:

* o número do passo;
* o que você esperava e o que aconteceu;
* o modelo do celular e a versão do Android (em Configurações › Sobre o telefone);
* se puder, um print da tela.

## O que esta versão ainda não tem

* **Mapa e check-in por localização:** fora desta versão.
* **Estabelecimentos:** fora desta versão; a aba saiu de **Explorar**.
* **Municípios:** o guia traz só as dez cidades mais populosas (Censo 2022 do
  IBGE) e Indiaroba, e não os 75 municípios. Cinco têm texto: Aracaju,
  Indiaroba, Lagarto, Nossa Senhora da Glória e São Cristóvão. As outras seis
  mostram o aviso de conteúdo em preparação.
* **Fotos dos pratos:** nenhuma ainda, porque o app só mostra fotos com autor e
  licença.
