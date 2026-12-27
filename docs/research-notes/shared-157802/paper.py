"""Build the English reading edition with NumPy, Pillow, ReportLab and pdfLaTeX."""
from hashlib import sha256
from io import BytesIO
from pathlib import Path
from urllib.parse import urljoin
import os
import re
import subprocess
import tempfile
import zipfile

import numpy as np
from PIL import Image
from reportlab.lib.colors import HexColor
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen.canvas import Canvas

HERE = Path(__file__).resolve().parent
WEB = "https://github.com/agolkjaoi/no-three-in-line-lean/blob/main/docs/research-notes/shared-157802/"


def figure(dst):
    """Density and rank of cell centers in the corrected sweep."""
    with zipfile.ZipFile(HERE / "ntl_157802_full_replay_20261225.zip") as archive:
        raw = archive.read("extended/candidate.npz")
    if sha256(raw).hexdigest() != "eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049":
        raise ValueError("Unexpected table")
    with np.load(BytesIO(raw), allow_pickle=False) as data:
        density = data["G"] / 10**12
        # The center lies on the rising diagonal. Use twice each clock value.
        t, u, s = (data[k][:-1, :-1] + data[k][1:, 1:] for k in "TUS")
        late = t >= 2 * 978_000_000_000
        perm = np.lexsort((np.where(late, s, u).ravel(), late.ravel()))
        rank = np.argsort(perm).reshape(late.shape) / (len(perm) - 1)
    pdf = Canvas(str(dst), pagesize=(480, 259), invariant=1)
    pdf.setTitle("Density and sweep order")
    pdf.setAuthor("agolkjaoi")

    def ramp(a, stops):
        rgb = np.array([list(bytes.fromhex(v)) for v in stops])
        x = np.linspace(0, 1, len(stops))
        data = np.stack([np.interp(a, x, ch) for ch in rgb.T], axis=2)
        return ImageReader(Image.fromarray(np.rint(data).astype(np.uint8)))

    for x, a, title, labels, colors in (
        (8, density/9, "A    Initial density", ("0", "9"), ["f6f5f0", "98cdc2", "1a928c", "055068", "14233f"]),
        (256, rank, "B    Processing order", ("First", "Last"), ["17304c", "487c9a", "85bab9", "f4d18c", "ba521d"]),
    ):
        pdf.setFillColor(HexColor("#12364e"))
        pdf.setFont("Helvetica-Bold", 11)
        pdf.drawString(x, 243, title)
        pdf.drawImage(ramp(a.T[::-1], colors), x, 26, 210, 210)
        pdf.setLineWidth(0.45)
        pdf.setStrokeColor(HexColor("#98aab1"))
        pdf.rect(x, 26, 210, 210)
        pdf.setFont("Helvetica", 10)
        pdf.drawString(x, 7, labels[0])
        pdf.drawRightString(x + 210, 7, labels[1])
        pdf.drawImage(ramp(np.linspace(0, 1, 320)[None, :], colors), x + 32, 9, 146, 6)
    pdf.save()


def plain(s):
    return re.sub(r"([%_&#])", r"\\\1", s).replace("≤", r"$\le$").replace("≥", r"$\ge$")


def inline(text):
    """Convert links, inline mathematics and emphasis in these notes."""
    out = []
    tokens = r"\$[^$]*\$|`[^`]+`|\*\*.+?\*\*|\[[^]]+\]\([^)]+\)"
    start = 0
    for match in re.finditer(tokens, text):
        out.append(plain(text[start:match.start()]))
        start = match.end()
        tok = match.group()
        if tok[0] == "$":
            # GitHub's $`...`$ form protects TeX from Markdown formatting.
            if tok.startswith("$`") and tok.endswith("`$"):
                tok = "$" + tok[2:-2] + "$"
            out.append(tok)
        elif tok[0] == "`":
            out.append(r"{\small\texttt{" + plain(tok[1:-1]) + "}}")
        elif tok[0] == "[":
            label, dest = tok[1:-1].split("](", 1)
            if not dest.startswith("https://"):
                dest = urljoin(WEB, dest)
            if dest.endswith("/"):
                dest = dest.replace("/blob/main/", "/tree/main/")
            url = dest.replace("#", r"\#").replace("%", r"\%")
            out.append(r"\href{" + url + "}{" + inline(label) + "}")
        else:
            out.append(r"\textbf{" + inline(tok[2:-2]) + "}")
    out.append(plain(text[start:]))
    return "".join(out)


def display_math(lines):
    """Keep the four Part II auxiliary bounds on two rows in the PDF."""
    starts = (r"0<\kappa<", r"0<3\theta<", "0<2s<", r"0<\chi<")
    if len(lines) == 4 and all(line.replace(" ", "").startswith(start)
                               for line, start in zip(lines, starts)):
        lines[0] = r"\begin{gathered}" + lines[0]
        lines[1] = lines[1].rstrip().removesuffix(r"\quad") + r"\\"
        lines[3] += r"\end{gathered}"
    # GitHub can stack tagged equations vertically. In print, restore the
    # equation tags and the operators with their usual TeX spacing.
    tex = re.sub(r"\\qquad\\text\{\(([A-Za-z0-9']+)\)\}\Z", r"\\tag{\1}", "\n".join(lines))
    return re.sub(r"\\mathrm\{(Var|sgn)\}(?:\\,)?", r"\\operatorname{\1}", tex)


def section(title, file):
    blocks = (HERE / file).read_text(encoding="utf8").splitlines()
    commands = [r"\division{" + title + "}"]
    display_end = None
    items, table = False, False
    for line in blocks[3:] + [""]:
        if table and not line.startswith("|"):
            commands.append(r"\bottomrule\end{tabular}\end{center}")
            table = False
        marker = line.strip()
        if display_end is not None:
            if marker == display_end:
                commands.append(display_math(equation))
                commands.append(r"\end{equation*}")
                display_end = None
            else:
                equation.append(line)
        elif marker in ("$$", "```math", "~~~math"):
            commands.append(r"\begin{equation*}")
            equation = []
            display_end = marker.removesuffix("math")
        elif line.startswith(("- ", "* ")):
            if not items:
                commands.append(r"\begin{itemize}")
            items = True
            commands.append(r"\item " + inline(line[2:]))
        elif line.startswith("|"):
            if not table:
                commands.append(r"\begin{center}\small\begin{tabular}{@{}lll@{}}\toprule")
                table = True
            if line.startswith("|---"):
                commands.append(r"\midrule")
            else:
                commands.append(" & ".join(inline(cell.strip()) for cell in line[1:-1].split("|")) + r"\\")
        else:
            if items:
                commands.append(r"\end{itemize}")
                items = False
            if line in ("## 6. Passing a bound down the tree", "## 9. Retained mass and the sweep lemma"):
                commands.append(r"\clearpage")
            if line.startswith("## "):
                commands.append(r"\section{" + inline(line[3:]) + "}")
            elif line.startswith("### "):
                commands.append(r"\subsection{" + inline(line[4:]) + "}")
            elif line.startswith(("~~~", "```")):
                raise ValueError(line)
            else:
                commands.append(inline(line))
    if display_end is not None:
        raise ValueError(file)
    return "\n".join(commands)


def sweep():
    raw = (HERE / "source/theory/layered.tex").read_text(encoding="utf8")
    text = raw[raw.index(r"\begin{lemma}[Sweep]"):raw.index(r"\topic{How the finite tests")].strip()
    return r"""\division{The compensated sweep}
This is the sweep lemma used at the end of Part II. We reproduce its proof
from \href{""" + WEB + r"""source/theory/layered.tex\#L253-L337}{the earlier paper on correlated thinning},
retaining its equation numbers. The method extends
\href{https://arxiv.org/abs/2612.12629v1}{Prellberg's compensated sweep} to the
larger masses produced by the filter.

Here \(i,v,w\) denote sites, \(L=\log n\), \(h\) is the height of a primitive
direction, \(A_\ell\) is the total initial mass on a line and \(R_i\) is the
sum of the products of the two initial masses in each unordered pair of
earlier sites collinear with \(i\).

""" + text.replace(r"\pg{Retirement and the use of the two lemmas}", r"\pg{Retirement}")

FRONT = r"""\documentclass[a4paper,11pt]{article}
\usepackage[T1]{fontenc}
\usepackage[margin=24mm,top=23mm,bottom=23mm,headheight=16pt,headsep=7mm]{geometry}
\usepackage{amsmath,amsthm,graphicx,booktabs,xcolor,newtxtext,newtxmath,microtype,fancyhdr,enumitem,titlesec,needspace}
\usepackage[colorlinks=true,bookmarksnumbered=true]{hyperref}
\definecolor{ink}{HTML}{13344B}
\definecolor{sea}{HTML}{006761}
\hypersetup{allcolors=sea,pdftitle={Shared moduli and two clocks for the no-three-in-line problem},pdfauthor={agolkjaoi},pdfsubject={Unrefereed AI-generated research draft. English edition.}}
\pagestyle{fancy}\fancyhf{}
\fancyhead[L]{\small\sffamily\color{ink}\textbf{No three in line}\quad / \quad Shared moduli and two clocks}
\fancyhead[R]{\small\sffamily\color{sea}English edition\quad 26 Dec 2026}
\fancyfoot[L]{\small\sffamily\color{ink}agolkjaoi\quad / \quad AI-generated research draft\quad / \quad Unrefereed}
\fancyfoot[R]{\sffamily\bfseries\color{sea}\thepage}
\setlength{\parindent}{0pt}\setlength{\parskip}{4pt plus 1pt minus 1pt}
\setlength{\emergencystretch}{1.8em}
\setlist[itemize]{leftmargin=1.4em,nosep,topsep=2pt,itemsep=3pt}
\raggedbottom
\widowpenalty=6000 \clubpenalty=6000
\setcounter{secnumdepth}{0}
\titleformat{\section}{\large\sffamily\bfseries\color{ink}}{}{0pt}{}
\titleformat{\subsection}{\normalsize\sffamily\bfseries\color{sea}}{}{0pt}{}
\titlespacing*{\section}{0pt}{9pt}{3pt}
\titlespacing*{\subsection}{0pt}{7pt}{2pt}
\newtheorem{lemma}{Lemma}
\newcommand{\E}{\mathbb E}
\newcommand{\diffMeasure}{\,\mathrm d}
\newcommand{\topic}[1]{\par\needspace{4\baselineskip}\textbf{\color{sea}#1.}\enspace}
\newcommand{\pg}[1]{\clearpage\section{#1}}
\newcounter{division}
\newcommand{\division}[1]{\clearpage\stepcounter{division}
\pdfbookmark[0]{Part \Roman{division}. #1}{part\arabic{division}}\label{part\arabic{division}}
{\color{sea}\sffamily\bfseries\small PART \Roman{division}}\par
{\LARGE\color{ink}\bfseries #1\par}\vspace{3pt}}
\newcommand{\entry}[2]{\hyperref[part#1]{#2}\dotfill\pageref{part#1}\par}
\begin{document}
\pdfbookmark[0]{Claim and reading guide}{start}
{\color{sea}\sffamily\bfseries\small DISCRETE GEOMETRY\qquad RESEARCH DRAFT OF 25 DECEMBER 2026}\par
\vspace{5pt}
{\fontsize{24}{27}\selectfont\bfseries\color{ink}Shared moduli and two clocks\\for the no-three-in-line problem\par}
\vspace{6pt}
Let $F(n)$ be the largest size of a subset of the $n\times n$ square grid with no three collinear points. We propose the following bound, conditional on the filtering and sweep arguments and the validity of the numerical enclosures.
\[
 \liminf_{n\to\infty}\frac{F(n)}{n}
 \ \ge\ \frac{4039731200025609}{2560000000000000}\ >\ 1.57802.
\]
In particular, the proposed bound gives at least $\lceil1.57802n\rceil$ points for every sufficiently large $n$. We give no effective starting size. A complete replay checked all 15,074,340 terminal bounds for the corrected table. The proof remains unrefereed and outside the Lean formalization.
\begin{center}\includegraphics[width=.91\linewidth]{fields.pdf}\end{center}
{\small\textbf{The corrected input.} A shows the density on the $160\times160$ cells. B ranks their centers using the two clocks, with the origin at lower left. The picture samples the order. The verifier covers entire triangles, including the boundaries between roles.\par}
\vspace{6pt}
{\sffamily\bfseries\color{sea}Reading guide}\par
\entry{1}{I.\quad Construction and finite certificate}
\entry{2}{II.\quad Filtering with shared moduli}
\entry{3}{III.\quad The compensated sweep}
\entry{4}{IV.\quad Enclosing the angular cost}
\entry{5}{V.\quad Directions near the axes}
\smallskip
{\small Each part retains its own section and equation numbers. The
\href{WEBREADME.md\#reproduce-the-checks}{reproduction guide},
\href{WEBAUDIT.md}{audit} and \href{WEBREADME.md\#attribution}{attribution}
accompany this edition. OpenAI Codex translated and assembled the English text.\par}
""".replace("WEB", WEB)


def parameters():
    """Print the same integer width data used by the verifier."""
    with zipfile.ZipFile(HERE / "ntl_157802_full_replay_20261225.zip") as archive:
        with np.load(BytesIO(archive.read("extended/candidate.npz")), allow_pickle=False) as a:
            widths = list(map(int, a["W"]))
    assert len(widths) == 21 and max(widths) == 436260144642 and min(widths) == 50000
    lines = [r"""\section{8. Input reference for the corrected table}
Part I uses roles 0 through 20. Part II numbers the modulus labels from 1 to 9.
The same density is called $g$ in Part I and $f$ in Part II.
Each row below gives the exponents as integers in units of $10^{-12}$.
For instance, the first four roles share one modulus and use four different
widths. The largest sum $a_{C_i}+w_i$ is $0.872520289284$.

\begin{center}\small
\begin{tabular}{@{}rrcrrr@{}}
\toprule
Role $i$ & Label $C_i$ & Clock & $10^{12}a_{C_i}$ & $10^{12}w_i$ & $10^{12}\alpha_i$\\
\midrule"""]
    for i, w in enumerate(widths):
        label = i // 4 + 1 if i < 16 else i - 11
        a = widths[i - i % 4] if i < 16 else w
        clock = "$U$" if i < 18 else "$S$"
        if i in (4, 8, 12, 16, 18):
            lines.append(r"\addlinespace[3pt]")
        lines.append(f"{i} & {label} & {clock} & {a} & {w} & {10**12-a-w}" + r"\\")
    lines.append(r"""\bottomrule
\end{tabular}\end{center}
The site exponent $\alpha_i=1-a_{C_i}-w_i$ sets the risk allowance in Part II.
The filter increases the initial mass of a passing site by a factor of order
$n^{1-\alpha_i}$. That is why the sweep in Part III uses a threshold that depends
on the site. The \href{""" + WEB + r"""independent/parameters.py}{parameter checker}
reads the widths directly from the archived array and checks the discount matrices
and phase offsets using rational arithmetic.""")
    return "\n".join(lines)


def paper():
    return "\n".join([
        FRONT,
        section("Construction and finite certificate", "PROOF.md"),
        r"""\subsection{Reproducing the certificate}
From the \href{""" + WEB + r"""README.md\#reproduce-the-checks}{project directory},
run the following commands separately. The first needs only Python 3.10 or newer.
The other two use Linux or WSL, NumPy and GNU C++17 with OpenMP and
signed 128-bit integers. Keep assertions enabled.
\begin{center}
\small\begin{tabular}{@{}ll@{}}
\toprule
Command & What it checks\\
\midrule
\texttt{python3 -B -S replay.py records} & Hashes, subdivision trees and saved reports\\
\texttt{python3 -B replay.py quick} & Table, integer tests and 120 selected leaves\\
\texttt{WORKERS=10 python3 -B replay.py full} & Every terminal in the corrected cover\\
\bottomrule
\end{tabular}\end{center}
The full replay should exit with status zero and report
\texttt{AUDITED ALL SHARDS FOR RANGE 0 23949}. The
\href{""" + WEB + r"""independent/README.md}{second evaluator} uses floating point at
sampled locations. Only the full replay recomputes every terminal upper bound.
""",
        section("Filtering with shared moduli", "FILTER_LEMMA.md"),
        sweep(),
        section("Enclosing the angular cost", "ENCLOSURES.md"),
        parameters(),
        section("Directions near the axes", "AXIS_PROOF.md"),
        r"\end{document}",
    ])


def main():
    with tempfile.TemporaryDirectory() as tmp:
        dst = Path(tmp)
        figure(dst / "fields.pdf")
        (dst / "paper.tex").write_text(paper(), encoding="utf8")
        env = dict(os.environ, SOURCE_DATE_EPOCH="1798243200", FORCE_SOURCE_DATE="1")
        for _ in range(3):
            result = subprocess.run(["pdflatex", "-no-shell-escape", "-interaction=nonstopmode",
                                     "-halt-on-error", "paper.tex"], cwd=dst, env=env,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            if result.returncode:
                print(result.stdout.decode("utf8", errors="replace")[-1700:])
                result.check_returncode()
        log = (dst / "paper.log").read_text(encoding="utf8", errors="replace")
        for m in re.finditer(r"(?m)^(?:Overfull|.*Warning|Missing character).*", log):
            print(m.group())
        (HERE / "shared-157802.pdf").write_bytes((dst / "paper.pdf").read_bytes())


if __name__ == "__main__":
    main()
