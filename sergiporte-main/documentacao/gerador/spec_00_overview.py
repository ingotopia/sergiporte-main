from build import Section

SECTION = Section(
    title='Visão geral do código',
    label='sec:visao',
    intro=r"""
O Sergiporte é um aplicativo em Flutter que reúne um guia gastronômico e cultural de Sergipe, com pratos, municípios, estabelecimentos e festividades sustentados por referências, e um passaporte digital, no qual a pessoa registra as experiências que viveu e coleciona carimbos, medalhas e níveis. O projeto é o trabalho final da disciplina Programação para Dispositivos Móveis do Bacharelado em Sistemas de Informação do IFS, Campus Lagarto.

Esta documentação percorre todo o código do \textbf{incremento 1}, arquivo por arquivo e trecho por trecho. O incremento 1 implementa a base visual e de movimento do aplicativo:

\begin{itemize}
\item a \textbf{linguagem de animação das cinco estrelas}: seis movimentos (Reunir, Ciranda, Pulso, Carimbar, Celebrar e Constelação) em que cada estrela se move individualmente e, juntas, elas formam o símbolo do Sergiporte, desenhados em Dart, sem GIF nem vídeo;
\item a \textbf{abertura animada}, que espera a inicialização do aplicativo sem nunca atrasá-lo;
\item o \textbf{tema provisório}, com a paleta da marca e as duas fontes embutidas no aplicativo;
\item o \textbf{mosaico} gerado por código e o \textbf{logotipo} em texto;
\item uma \textbf{galeria de animações}, que ocupa o lugar da tela inicial enquanto ela não existe;
\item \textbf{testes automatizados} de unidade e de widget.
\end{itemize}

As telas do guia e do passaporte, o banco de dados e os mapas ainda não fazem parte do código; o planejamento deles está nos documentos da pasta \code{docs/} do projeto.

\subsection{Organização das pastas}

O código fica em \code{lib/}, os testes em \code{test/} e os recursos em \code{assets/}. Dentro de \code{lib/}, a pasta \code{app/} liga o aplicativo, \code{core/} guarda o que não depende de telas (tema e animações) e \code{ui/} guarda os widgets e as telas.

{\small
\begin{verbatim}
sergiporte/
  pubspec.yaml                   configuração do pacote, fontes e abertura nativa
  analysis_options.yaml          regras de análise estática
  lib/
    main.dart                    ponto de entrada
    app/
      app.dart                   widget raiz
      routes.dart                transição entre telas
    core/
      theme/                     cores, tipografia e tema
      animations/
        motion_tokens.dart       durações e linha do tempo
        five_stars/              geometria, poses, coreografias e pintor das estrelas
        mosaic/                  gerador e pintor do mosaico
    ui/
      widgets/                   símbolo, reprodutor, indicador, logotipo e mosaico
      screens/
        splash/                  abertura animada
        dev/                     galeria de animações
  test/                          testes de unidade e de widget
  assets/                        fontes e imagens da marca
\end{verbatim}
}

\subsection{Como ler esta documentação}

Cada subseção das Seções~\ref{sec:config} a \ref{sec:testes} documenta um arquivo. Ela começa pelo objetivo do arquivo, segue, quando ajuda, com tabelas de parâmetros e de componentes, e termina com o \textbf{código comentado, trecho a trecho}. Os trechos aparecem na ordem do arquivo, com a numeração original das linhas, e a explicação vem antes de cada um. Juntos, os trechos de um arquivo contêm todas as suas linhas, sem omissões nem repetições: esta documentação reproduz os %%NFILES%% arquivos de código e configuração do incremento, com %%NLINES%% linhas, em %%NTRECHOS%% trechos. O texto dos trechos é lido diretamente dos arquivos do projeto no momento da compilação, de modo que não há diferença entre o código documentado e o código entregue.

Seguindo o enunciado, os nomes no código, os comentários do código e a documentação técnica do repositório estão em inglês britânico, e os textos que a pessoa vê no aplicativo estão em português. Esta documentação explica o código em português.

\subsection{Como executar o projeto}

O projeto pede o Flutter 3.24 ou mais recente, no canal estável. As pastas das plataformas são geradas na própria máquina, e os comandos abaixo são executados na raiz do projeto:

{\small
\begin{verbatim}
flutter create --project-name sergiporte --org br.edu.ifs.lagarto --platforms android,ios .
flutter pub get
dart run flutter_native_splash:create
flutter analyze
flutter test
flutter run
\end{verbatim}
}

O comando \code{flutter create .} apenas acrescenta as pastas que faltam e mantém os arquivos existentes. O passo a passo completo, para Windows, está em \code{docs/installation.md}.
""",
)
