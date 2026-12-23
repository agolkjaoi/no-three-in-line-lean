"""Build the illustrative figure only. Requires ReportLab and the prepared basis."""
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor

root = Path(__file__).resolve().parent
basis = root.parent / "layered-15716" / "base" / "r2040000_500.dat"
k, *raw = map(int, basis.read_text().split())
assert k == 160
h, times = raw[:k*k], raw[k*k:]
mask = list(map(int, (root / "late" / "mask.dat").read_text().split()))
paper = Canvas(str(root / "regions.pdf"), pagesize=(450, 166), invariant=1)
paper.setTitle("Regions used by the double filter")
paper.setAuthor("agolkjaoi")
navy, pale, blank = "#173851", "#d8e4eb", "#f6f8fa"
teal, orange = "#008477", "#c35319"

def color(i, j, panel):
    if h[i*k+j] == 0:
        return blank
    start = (k+1)*i + j
    a, b, c, d = (times[start+q] for q in (0,1,k+1,k+2))
    if panel == 0 and a+d < 2*915000:
        if i+j+1 < 66:
            return orange
        if i+j+1 < 76:
            return teal
    if panel == 1 and mask[i*k+j]:
        return teal
    if panel == 2 and 52 <= min(i,j) <= max(i,j) <= 153 and 1450000 <= min(a,b,c,d) < 1950000:
        return orange
    return pale

for panel, (title, desc) in enumerate([
        ("First layer", "A in orange, B in teal"),
        ("Extra filtering", "4,592 cells in 60 new layers"),
        ("Density increase", "7,794 cells at +0.0066%")]):
    x = 10+150*panel
    paper.setFillColor(HexColor(navy))
    paper.setFont("Helvetica-Bold", 10)
    paper.drawCentredString(x+65, 155, title)
    paper.setFont("Helvetica", 8)
    paper.drawCentredString(x+65, 4, desc)
    for j in range(k):
        row = [color(i,j,panel) for i in range(k)]
        i = 0
        while i < k:
            r = i+1
            while r < k and row[r] == row[i]:
                r += 1
            paper.setFillColor(HexColor(row[i]))
            paper.rect(x+130*i/k, 17+130*j/k, 130*(r-i)/k+.05, 130/k+.05, stroke=0, fill=1)
            i = r
    paper.setStrokeColor(HexColor("#9eb2c2"))
    paper.setLineWidth(.5)
    paper.rect(x,17,130,130,stroke=1,fill=0)
paper.showPage()
paper.save()
