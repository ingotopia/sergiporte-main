from build import Section

SECTION = Section(
    title='Alcance e limitações',
    label='sec:limites',
    intro=r"""
Esta seção registra o que ainda não foi verificado ou que é provisório, para que ninguém confunda o estado atual com um projeto concluído.

\begin{itemize}
\item \textbf{O código ainda não foi compilado nem executado.} O SDK do Flutter não pôde ser baixado no ambiente em que o incremento 1 foi escrito. Por isso \code{flutter analyze}, \code{flutter test} e \code{flutter build} não foram executados, e o aplicativo não foi aberto num celular. A sintaxe de todos os arquivos Dart foi verificada com um analisador sintático, e a matemática das coreografias e do mosaico foi conferida numericamente na prévia em JavaScript, mas erros de tipo, avisos do analisador e o comportamento real só aparecerão ao rodar o Flutter. Esse é o primeiro passo do próximo incremento.
\item \textbf{As pastas das plataformas não estão no repositório.} \code{android/} e \code{ios/} são geradas com \code{flutter create .}; por isso permissões, ícone do aplicativo e outras configurações nativas ainda não existem.
\item \textbf{A fonte dos títulos é provisória.} A fonte do cartaz da Casa Baru não foi identificada; a Lexend Exa ocupa o lugar e pode ser trocada em \code{AppTypography.displayFamily} e no \code{pubspec.yaml}.
\item \textbf{O tema é provisório.} Faltam as cores de sucesso, aviso, borda e desabilitado, e o vermelho escuro faz provisoriamente o papel de cor de erro.
\item \textbf{Pequenas inconsistências registradas.} O comentário de \code{star_geometry.dart} fala em estrelas dos cantos com 59\% do tamanho da central, enquanto as constantes dão cerca de 57\%. O nome do último teste de \code{five_stars_widgets_test.dart} cita o caso do símbolo sem rótulo, que o teste não verifica.
\item \textbf{O restante do aplicativo está planejado, não implementado.} Telas do guia e do passaporte, banco de dados, câmera, mapas e check-in estão descritos nos documentos da pasta \code{docs/}, com o caminho até o produto mínimo viável em \code{docs/roadmap.md}.
\end{itemize}
""",
)
