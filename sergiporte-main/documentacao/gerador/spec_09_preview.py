from build import Section

SECTION = Section(
    title='Prévia interativa das animações',
    label='sec:previa',
    intro=r"""
O arquivo \code{docs/animation_preview.html} é uma ferramenta de apoio, e não parte do aplicativo. Ele é uma página web autossuficiente, com HTML, CSS e JavaScript no mesmo arquivo, que reproduz a abertura e os seis movimentos no navegador. Ela serve para mostrar e revisar as animações sem precisar do Flutter, por exemplo numa apresentação ou numa conversa com quem ajuda no desenho da marca.

A prévia reproduz a mesma matemática do código Dart: as coreografias, o gerador de Park e Miller e a linha do tempo da abertura foram reescritos em JavaScript com os mesmos números. O teste da sequência do gerador (Seção~\ref{arq:test-core-animations-mosaic-layout-test-dart}) usa os mesmos valores calculados pela prévia, o que garante que o mosaico seja igual nos dois lados. Ainda assim, a prévia não é o Flutter: ela mostra o que o código descreve, mas não substitui rodar o aplicativo num celular.

A tabela resume as partes do arquivo, na ordem em que aparecem.

{\small
\begin{longtable}{@{}L{\dimexpr 0.17\linewidth-0.68\tabcolsep\relax}L{\dimexpr 0.28\linewidth-1.12\tabcolsep\relax}L{\dimexpr 0.55\linewidth-2.20\tabcolsep\relax}@{}}
\toprule
\textbf{Linhas} & \textbf{Parte} & \textbf{O que faz} \\
\midrule
\endfirsthead
\toprule
\textbf{Linhas} & \textbf{Parte} & \textbf{O que faz} \\
\midrule
\endhead
\bottomrule
\endfoot
1--62 & Estilos gerais e cabeçalho & Cores da marca como variáveis de CSS, fontes, cabeçalho da página. A regra \code{prefers-reduced-motion} desliga as transições do CSS quando o sistema pede movimento reduzido. \\
63--86 & Abertura no celular & Uma moldura de celular com um \code{canvas}, a área de desenho do navegador, e os controles: repetir a abertura, tempo de carregamento simulado (imediato, 1,2\,s ou 4\,s), velocidade (normal ou um quarto) e a chave de movimento reduzido. O \code{canvas} tem uma descrição textual para leitores de tela. \\
87--129 & Seis movimentos & Um cartão para cada movimento, com o seu \code{canvas}, nome, duração, uso e botões para repetir o movimento ou escolher o nível da Constelação. \\
130--171 & Tipografia & Comparação entre a fonte provisória e o cartaz de referência, com a explicação de por que a fonte ainda não foi identificada. \\
172--203 & Código & Exemplos de como cada movimento é usado como widget no Flutter, com um botão para copiar o código. \\
204--306 & Núcleo de movimento & Espelho de \code{lib/core/animations} em JavaScript: as constantes da geometria, as seis coreografias, o desenho das estrelas (\code{paintStars}), o gerador \code{minstd}, a montagem e o desenho do mosaico. \\
308--327 & Linha do tempo da abertura & A função \code{splashAt} reproduz as regras da abertura (compressão, Ciranda de espera, movimento reduzido) para um instante e um tempo de carregamento dados. \\
328--394 & Desenho do celular e dos cartões & Converte o estado calculado em desenho nos \code{canvas}. \\
395--458 & Estado, controles e laço & Guarda as escolhas da pessoa, liga os botões e anima a página com \code{requestAnimationFrame}, a função do navegador que chama o desenho a cada quadro da tela. O laço para quando nada precisa se mover. A preferência inicial de movimento reduzido vem do sistema. \\
\end{longtable}
}

Para abrir a prévia, basta dar dois cliques no arquivo; ela funciona sem internet, porque as fontes estão incorporadas ao próprio arquivo.
""",
)
