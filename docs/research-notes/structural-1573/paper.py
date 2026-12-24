"""Build the illustrated summary with Python, ReportLab and Pillow. No network access."""
from pathlib import Path
import csv
from math import log2
from PIL import Image
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import ImageReader
from reportlab.pdfbase.pdfmetrics import stringWidth
from reportlab.pdfgen.canvas import Canvas

here = Path(__file__).resolve().parent
W, H = A4
left, right = 48, W - 48
width = right - left
ink, grey, teal, pale, orange = "#102C40", "#465F70", "#006B68", "#DDEBE9", "#AE481E"
regular, bold, serif, title = "Helvetica", "Helvetica-Bold", "Times-Roman", "Times-Bold"
url = "https://github.com/agolkjaoi/no-three-in-line-lean/blob/main/docs/research-notes/structural-1573/"
pdf = Canvas(str(here / "structural-1573.pdf"), pagesize=A4, invariant=1)
pdf.setTitle("Eight layers for the no-three-in-line problem")
pdf.setAuthor("agolkjaoi")
pdf.setSubject("Unrefereed AI-generated research note on a proposed 1.573008 bound")


def label(x, y, text, font=regular, size=11, color=ink, align="left"):
    L = stringWidth(text, font, size)
    a = x - (L if align == "right" else L/2 if align == "center" else 0)
    assert 0 < a and a + L < W and 0 < y < H, (text, a, L)
    pdf.setFillColor(HexColor(color))
    pdf.setFont(font, size)
    pdf.drawString(a, H-y, text)


def para(x, y, body, length=width, font=serif, size=12.3, leading=16):
    row = ""
    for word in body.split():
        if stringWidth((row + " " + word).strip(), font, size) > length:
            label(x, y, row, font, size)
            y += leading
            row = ""
        row = (row + " " + word).strip()
    label(x, y, row, font, size)
    return y


def rule(y, x=left, r=right, color=pale):
    pdf.setStrokeColor(HexColor(color))
    pdf.setLineWidth(.75)
    pdf.line(x, H-y, r, H-y)


def page(number, name):
    pdf.bookmarkPage(name)
    pdf.addOutlineEntry(name, name)
    label(left, 39, "DISCRETE GEOMETRY     /     NO THREE IN LINE", bold, 9, teal)
    label(right, 39, "24 December 2026", regular, 9, grey, "right")
    rule(50)
    label(left, 88, name, title, 24)
    rule(790)
    label(left, 807, "agolkjaoi    /    AI-generated, unrefereed research note", regular, 9, grey)
    label(right, 807, f"{number}   /   3", bold, 9, teal, "right")
    for x, text, target in [(left, "Read the proof", "PROOF.md"), (left+115, "Reproduce the calculations", "README.md"),
                            (left+289, "Inspect the cell records", "evidence/verified.log")]:
        label(x, 769, text, bold, 10, teal)
        pdf.linkURL(url+target, (x, H-773, x+stringWidth(text, bold, 10), H-757), relative=0)


def square(x, top, side, pixels):
    im = Image.new("RGB", (160, 160), "white")
    pix = im.load()
    for (i, j), color in pixels.items():
        pix[i, 159-j] = tuple(bytes.fromhex(color.lstrip("#")))
    im = im.resize((960, 960), Image.Resampling.NEAREST)
    pdf.drawImage(ImageReader(im), x, H-top-side, side, side)
    pdf.setStrokeColor(HexColor("#97ACB6"))
    pdf.rect(x, H-top-side, side, side, fill=0, stroke=1)
    for a in [0, 80, 160]:
        label(x+side*a/160, top+side+14, str(a), regular, 8, grey, "center")
    for a in [80, 160]:
        label(x-5, top+side*(1-a/160)+2, str(a), regular, 8, grey, "right")


def swatch(x, y, color):
    pdf.setFillColor(HexColor(color))
    pdf.rect(x, H-y-1, 11, 9, fill=1, stroke=0)


def table(y, headings, rows, xs, step=24):
    for i, head in enumerate(headings):
        label(xs[i], y, head, bold, 9, teal, "left" if i == 0 else "right")
    rule(y+8)
    for row in rows:
        y += step
        for i, val in enumerate(row):
            label(xs[i], y, val, regular, 10.4, ink, "left" if i == 0 else "right")
        rule(y+7)
    return y


with (here/"transfer/density.csv").open() as f:
    base = [list(map(float, row)) for row in csv.reader(f)]
with (here/"evidence/verified.log").open() as f:
    data = [list(map(int, line.split()[:10])) for line in f]
assert len(data) == 10954 and all(row[2] == 0 for row in data)
bands = range(55, 126, 10)
palette = ["#F3F6F8", "#D8EAE5", "#9FCEC3", "#55A69A", "#197975", "#154D61", "#132C42"]
density, added = {}, {}
for i in range(160):
    for j in range(160):
        active = [b for b in bands if 50 <= min(i,j) < b and max(i,j) < 154]
        v = base[i][j] + sum(160**2/(50000*(104**2-(154-b)**2)) for b in active)
        if v > 0:
            density[i,j] = palette[sum(v >= t for t in [.5,1,1.5,2,3,5])]
        if active:
            added[i,j] = ["#FAE5C7","#F8D4AA","#F5BE87","#F3A569","#E78B4C","#CE6B32","#AF4B22","#843419"][len(active)-1]

page(1, "Eight layers for the no-three-in-line problem")
assert para(left, 117, "How many points of an n by n grid can we choose with no three on a line? Let F(n) denote the maximum. The eight-layer construction gives the following proposed bound.") <= 151
label(left, 182, "lim inf   F(n) / n", serif, 19)
label(204, 182, "at least", regular, 12, grey)
label(262, 182, "1.5730082776565784...", title, 24, teal)
rule(201)
assert para(left, 225, "This gives at least 1.573008 times n points for all sufficiently large n, subject to the probabilistic reduction in Sections 2-10 of the correlated thinning paper. The calculations below cover the continuum hypotheses of that reduction. The probability argument remains outside Lean.") < 296
label(left+18, 309, "Final density", bold, 12)
label(325, 309, "Where the density increased", bold, 12)
square(left+18, 323, 215, density)
square(325, 323, 215, added)
assert para(left+18, 574, "Darker cells carry more mass. The final density ranges from zero to 9.143, rounded up.", 216, regular, 9.7, 13) < 620
assert para(325, 574, "Deeper orange marks more overlapping regions. White cells receive no increment.", 216, regular, 9.7, 13) < 620
label(left, 646, "The gain from local order", title, 17)
assert para(left, 670, "The first three layers use different orders. This changes the risks at early points while leaving their completed chords available to every later point. Eight nested regions each add 0.00002 to the mass. Returning the early layers to increasing coordinate sum blocks this same test even at 1.572998, with all eight exponents free to change.") < 748
pdf.showPage()

page(2, "What the continuous cover verifies")
assert para(left, 118, "Every primitive line must have load below 2. Every positive-density pivot must have score below 1. Rational line integration gives a maximum load below 1.999981. For the score, the following bounds include the thinning cost.") < 186
table(195, ["Pivot region","Score upper bound","Unresolved"], [
    ["First layer","< 0.999913","0"], ["Second layer","< 0.999901","0"],
    ["Third layer","< 0.999930","0"], ["All later layers","0.999999999","0"]], [left,390,right])
label(left, 343, "Where finer triangles were needed", title, 17)
color = ["#EBF3F0","#CFE6DF","#94CABB","#539F93","#157772","#175267","#E3843E","#A7431E"]
resolution = {}
for i,j,fail,upper,D,*_ in data:
    resolution[i,j] = resolution[j,i] = color[int(log2(D))-1]
square(65, 368, 241, resolution)
label(338, 375, "Finest split in each cell", bold, 11)
for k in range(8):
    y=400+20*k
    swatch(338, y, color[k])
    den = 2**(k+1)
    label(358,y,"1 / "+str(den),regular,10)
    count = sum(r[4] == den for r in data)
    label(right,y,f"{count:,} cell" + ("s" if count != 1 else ""),regular,10,ink,"right")
rule(554,338,right)
assert para(338,574,"The counts use one representative per transpose pair. The map reflects them across the diagonal. White marks cells outside the late check.",right-338,regular,9.5,13) < 627
assert para(left, 661, "The late solver covered 10,954 cells. It accepted 7,523,838 triangles and excluded 1,001 lying entirely in the early region. The largest accepted upper bound occurred in four cells. Subdivision stops when a bound passes, so that number does not estimate the true maximum risk.") < 744
pdf.showPage()

page(3, "Why the early order matters")
assert para(left, 118, "Keep the same density shape, labels and late order. In each early layer visit points by increasing coordinate sum. Choose a comparison vector a, one exponent per label. At mass 1.572998 the following eight witnesses all exceed the score budget, even with the safety term set to zero.") < 187
label(left, 201, "One witness per label", title, 17)
points = ["(51.5, 24.5)", "(65.75, 14.25)", "(82, 5)", "(95.860886, 2.860886)",
          "(76.626061, 23)", "(96, 16.213060)", "(96, 24.072291)", "(147, 48)"]
from fractions import Fraction as F
A = F(402690119080084075584587,256000000000000000000000)
rows = []
for i, p in enumerate(points):
    j,n,lower,price = map(int,(here/f"evidence/obs{i}.log").read_text().split())
    ppb = int(price+(F("1.572998")/A)**2*lower-10**9)
    assert j==i+1 and ppb>0
    rows.append((str(j),p,f"{price/2e9:.5f}",f"{ppb:,}"))
table(229, ["Label","Pivot in cell coordinates","Exponent","Excess in ppb"], rows, [left,278,397,right], 24)
assert para(left, 450, "Excess is a lower bound in parts per billion, rounded down. Rows 1 and 2 use limits from smaller coordinate sums. The zero in row 8 is a comparison value only.",width,regular,10,14) < 493
label(left, 515, "One comparison rules out every admissible vector", title, 16.8)
assert para(left, 540, "For a proposed replacement vector, take the largest increase h over a and choose a label where it occurs. The increase is positive because the last exponent must be positive. At that label the cost rises by 2h. Each chord coefficient decreases by at most h and was initially above two thirds. The score therefore stays above 1. Section 6 of the proof gives the inequality.") < 628
rule(637)
label(left, 664, "Scope and credit", bold, 11, teal)
assert para(left, 685, "The comparison concerns one family of certificates. Other densities and orders remain open. The proof uses Thomas Prellberg's sweep and Alswek123's clock and sector method. The maintainer supplied the AI-assisted draft and data. OpenAI Codex extended the checks and prepared this note. There has been no independent human review.",width,regular,10.3,14) < 749
pdf.showPage()
pdf.save()
