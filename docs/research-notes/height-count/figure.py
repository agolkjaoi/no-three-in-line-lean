"""Build the vector illustration for the English note with ReportLab."""
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor

points = [[(4, 1), (2, 2), (0, 3)], [(2, 0), (3, 2), (4, 4)]]
ink, pale, red, blue, grid = [HexColor(s) for s in
                             ("#143652", "#8EABAD", "#A43B22", "#00635E", "#D9E6E9")]
c = Canvas("height-figure.pdf", pagesize=(460, 116), invariant=1)
c.setTitle("A change of height on a five by five grid")
c.setAuthor("agolkjaoi")
for j, label in enumerate(("Six points at height 1", "Two triples at height 2", "Four points after deletion")):
    c.saveState()
    c.translate(76 + j*154, 65)
    c.setLineWidth(0.7)
    c.setStrokeColor(grid)
    for i in range(-2, 3):
        c.line(i*21, -42, i*21, 42)
        c.line(-42, i*21, 42, i*21)
    c.setFillColor(pale)
    for i in range(-2, 3):
        for k in range(-2, 3):
            c.circle(i*21, k*21, 1.5, stroke=0, fill=1)
    for line, color in zip(points, (blue, red)):
        sites = [((x-2)*21, (y-2)*21) for x,y in line]
        if j == 1:
            c.setStrokeColor(color)
            c.setLineWidth(2)
            c.line(*sites[0], *sites[2])
        for i, site in enumerate(sites):
            if j == 2 and i == 1:
                c.setStrokeColor(red)
                c.setLineWidth(1.5)
                x,y = site
                c.line(x-3.2, y-3.2, x+3.2, y+3.2)
                c.line(x-3.2, y+3.2, x+3.2, y-3.2)
            else:
                c.setFillColor(color if j == 1 else ink)
                c.circle(*site, 4.1, stroke=0, fill=1)
    c.setFont("Helvetica-Bold", 9.6)
    c.setFillColor(ink)
    c.drawCentredString(0, -61, label)
    c.restoreState()
c.showPage()
c.save()
