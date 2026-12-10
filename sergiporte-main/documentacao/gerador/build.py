"""Builds the Portuguese technical documentation of Sergiporte (LaTeX).

The documentation walks through every source file, section by section
("trecho a trecho"). Each excerpt is included straight from a snapshot of the
source file with \\lstinputlisting, so the listing can never drift from the
code; this script checks that the excerpts of each file cover all its lines,
in order, without gaps or overlaps.

Usage: python3 build.py <project root> <output folder>
"""
from __future__ import annotations

import importlib.util
import shutil
import sys
from dataclasses import dataclass, field
from pathlib import Path

HERE = Path(__file__).resolve().parent

# Widest code line, in characters, that fits the listing width (footnotesize
# Latin Modern Mono beside the line numbers holds about 95); wider lines wrap.
LONG_LINE = 90


@dataclass
class File:
    path: str
    title: str
    objective: str
    trechos: list            # (first line, last line, title, text)
    lang: str = 'Dart'
    components: list | None = None   # (name, kind, responsibility)
    params: list | None = None       # (parameter, type, description)
    before: str = ''
    after: str = ''
    label: str = ''


@dataclass
class Section:
    title: str
    label: str
    intro: str
    files: list = field(default_factory=list)
    after: str = ''


# Non-ASCII characters that appear in the code, rendered by listings under
# pdfLaTeX (listings does not read multi-byte UTF-8 on its own).
LITERATE = {
    'á': r"\'a", 'à': r"\`a", 'â': r"\^a", 'ã': r"\~a", 'é': r"\'e", 'ê': r"\^e",
    'í': r"\'i", 'ó': r"\'o", 'ô': r"\^o", 'õ': r"\~o", 'ú': r"\'u", 'ü': r'\"u',
    'ç': r'\c{c}', 'Á': r"\'A", 'À': r"\`A", 'Â': r"\^A", 'Ã': r"\~A", 'É': r"\'E",
    'Ê': r"\^E", 'Í': r"\'I", 'Ó': r"\'O", 'Ô': r"\^O", 'Õ': r"\~O", 'Ú': r"\'U",
    'Ç': r'\c{C}', '·': r'\textperiodcentered{}', '…': r'\ldots{}', '–': r'--',
    '—': r'---', '’': r"'", '‘': r'`', '“': r'``', '”': r"''", '≤': r'$\le$',
    '≥': r'$\ge$', '×': r'$\times$', '→': r'$\to$', '•': r'\textbullet{}',
    'º': r'\textordmasculine{}', 'ª': r'\textordfeminine{}', '−': r'$-$',
    '°': r'\textdegree{}', 'π': r'$\pi$', '√': r'$\surd$', '›': r'\guilsinglright{}',
    '‹': r'\guilsinglleft{}', '§': r'\S{}', '✓': r'$\checkmark$',
    'ä': r'\"a', 'è': r'\`e', 'ë': r'\"e', 'ì': r'\`i', 'î': r'\^i', 'ï': r'\"i', 'ñ': r'\~n',
    'ò': r'\`o', 'ö': r'\"o', 'ù': r'\`u', 'û': r'\^u',
}


def load_sections() -> list[Section]:
    sections = []
    for spec in sorted(HERE.glob('spec_*.py')):
        module_spec = importlib.util.spec_from_file_location(spec.stem, spec)
        module = importlib.util.module_from_spec(module_spec)
        sys.modules[spec.stem] = module
        module_spec.loader.exec_module(module)
        sections.extend(getattr(module, 'SECTIONS', [module.SECTION] if hasattr(module, 'SECTION') else []))
    return sections


def check_coverage(project: Path, f: File) -> int:
    lines = (project / f.path).read_text(encoding='utf-8').splitlines()
    n = len(lines)
    expected = 1
    for first, last, _title, _text in f.trechos:
        if first != expected:
            raise SystemExit(f'{f.path}: excerpt starts at {first}, expected {expected}')
        if last < first:
            raise SystemExit(f'{f.path}: excerpt {first}-{last} is empty')
        expected = last + 1
    if expected != n + 1:
        raise SystemExit(f'{f.path}: excerpts end at {expected - 1}, file has {n} lines')
    return n


def tex_table(header: tuple, rows: list, widths: tuple) -> str:
    cols = ''.join(
        r'L{\dimexpr %.3f\linewidth-%.3f\tabcolsep\relax}' % (w, w * 2 * (len(widths) - 1))
        for w in widths)
    head = ' & '.join(r'\textbf{%s}' % h for h in header) + r' \\'
    body = '\n'.join(' & '.join(r) + r' \\' for r in rows)
    return (r'{\small' '\n' r'\begin{longtable}{@{}' + cols + '@{}}\n'
            r'\toprule' '\n' + head + '\n' r'\midrule' '\n' r'\endfirsthead' '\n'
            r'\toprule' '\n' + head + '\n' r'\midrule' '\n' r'\endhead' '\n'
            r'\bottomrule' '\n' r'\endfoot' '\n' + body + '\n'
            r'\end{longtable}' '\n}\n')


def render_file(project: Path, f: File, n: int) -> str:
    slug = f.label or 'arq:' + f.path.replace('/', '-').replace('_', '-').replace('.', '-')
    out = [r'\Needspace{10\baselineskip}',
           r'\subsection{%s}' % f.title.replace('_', r'\_'),
           r'\label{%s}' % slug,
           r'\arquivo{%s}{%d}' % (f.path, n), '',
           r'\subsubsection{Objetivo do arquivo}', f.objective.strip(), '']
    if f.params:
        out += [r'\subsubsection{Parâmetros de entrada e saída}',
                tex_table(('Parâmetro', 'Tipo', 'Descrição'), f.params, (0.25, 0.27, 0.48))]
    if f.components:
        out += [r'\subsubsection{Componentes do arquivo}',
                tex_table(('Componente', 'Tipo', 'Responsabilidade'), f.components, (0.33, 0.14, 0.53))]
    if f.before.strip():
        out += [f.before.strip(), '']
    out += [r'\subsubsection{Código comentado, trecho a trecho}', '']
    source_lines = (project / f.path).read_text(encoding='utf-8').split('\n')
    for first, last, title, text in f.trechos:
        # Line breaking makes listings noticeably slower, so it is switched on
        # only for excerpts with a line too long for the page.
        widest = max(len(line.expandtabs(2)) for line in source_lines[first - 1:last])
        wrap = ',breaklines=true' if widest > LONG_LINE else ''
        out += [r'\trecho{%d}{%d}{%s}' % (first, last, title), text.strip(),
                r'\lstinputlisting[language=%s,firstline=%d,lastline=%d,firstnumber=%d%s]{codigo/%s}'
                % (f.lang, first, last, first, wrap, f.path), '']
    if f.after.strip():
        out += [f.after.strip(), '']
    return '\n'.join(out)


def check_code_macros(text: str, where: str) -> None:
    """\\code{} uses \\nolinkurl, which cannot print accented letters."""
    import re
    for m in re.finditer(r'\\code\{([^}]*)\}', text):
        if any(ord(c) > 127 for c in m.group(1)) or '#' in m.group(1) or '\\' in m.group(1):
            raise SystemExit(f'{where}: \\code{{{m.group(1)}}} has characters \\code cannot print')


def split_code_spaces(text: str) -> str:
    """\\nolinkurl mishandles spaces (it once broke "flutter" across two lines),
    so an inline code span with spaces becomes one \\code per word, joined by a
    breakable typewriter space."""
    import re

    def words(m: 're.Match[str]') -> str:
        return r'\codesp'.join(r'\code{%s}' % w for w in m.group(1).split(' ') if w)
    return re.sub(r'\\code\{([^}]* [^}]*)\}', words, text)


def main() -> None:
    project = Path(sys.argv[1]).resolve()
    out_dir = Path(sys.argv[2]).resolve()
    sections = load_sections()
    used_chars: set[str] = set()
    body = []
    total_lines = 0
    total_trechos = 0
    files_done = []
    for s in sections:
        body += [r'\clearpage' if s is sections[0] else r'\Needspace{12\baselineskip}',
                 r'\section{%s}' % s.title, r'\label{%s}' % s.label, '', s.intro.strip(), '']
        for f in s.files:
            n = check_coverage(project, f)
            total_lines += n
            total_trechos += len(f.trechos)
            files_done.append(f.path)
            text = (project / f.path).read_text(encoding='utf-8')
            used_chars |= {c for c in text if ord(c) > 127}
            dest = out_dir / 'codigo' / f.path
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(project / f.path, dest)
            body.append(render_file(project, f, n))
        if s.after.strip():
            body += [s.after.strip(), '']
    body = [split_code_spaces(part) for part in body]
    check_code_macros('\n'.join(body), 'documentation body')
    unknown = sorted(c for c in used_chars if c not in LITERATE)
    if unknown:
        raise SystemExit('characters without a listings mapping: ' + ' '.join(f'{c} (U+{ord(c):04X})' for c in unknown))
    literate = ' '.join('{%s}{{%s}}1' % (c, LITERATE[c]) for c in sorted(used_chars))
    preamble = (HERE / 'preamble.tex').read_text(encoding='utf-8').replace('%%LITERATE%%', literate)
    ending = (HERE / 'ending.tex').read_text(encoding='utf-8')
    tex = preamble + '\n'.join(body) + '\n' + ending
    tex = (tex.replace('%%NFILES%%', str(len(files_done)))
              .replace('%%NLINES%%', f'{total_lines:,}'.replace(',', '.'))
              .replace('%%NTRECHOS%%', str(total_trechos)))
    (out_dir / 'documentacao_sergiporte.tex').write_text(tex, encoding='utf-8')
    # Every Dart file of lib/ and test/ must be documented.
    all_dart = sorted(str(p.relative_to(project)).replace('\\', '/')
                      for p in list((project / 'lib').rglob('*.dart')) + list((project / 'test').rglob('*.dart')))
    missing = [p for p in all_dart if p not in files_done]
    print(f'files: {len(files_done)}  lines: {total_lines}  excerpts: {total_trechos}')
    print('undocumented Dart files:', missing if missing else 'none')


if __name__ == '__main__':
    main()
