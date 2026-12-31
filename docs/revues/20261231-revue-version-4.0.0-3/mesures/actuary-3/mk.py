import csv, sys
from openpyxl import Workbook
src, dest = sys.argv[1], sys.argv[2]
rows = list(csv.reader(open(src)))[1:]
# 1. deux annees plus anciennes, lignes masquees (2 et 3), puis le jeu de controle
wb = Workbook(); ws = wb.active; ws.title = "Donnees"
ws.append(["t", "xt", "yt"])
ws.append([-1, 95.0, 85.0]); ws.append([0, 99.0, 60.0])
for r in rows: ws.append([int(r[0]), float(r[1]), float(r[2])])
ws.row_dimensions[2].hidden = True; ws.row_dimensions[3].hidden = True
wb.save(dest + "/masque_lignes.xlsx")
# 2. filtre automatique : 8 lignes d'un autre segment masquees, sans colonne t
wb = Workbook(); ws = wb.active; ws.title = "Donnees"
ws.append(["segment", "xt", "yt"])
for r in rows: ws.append(["B", float(r[1]) * 3, float(r[2]) * 1.7])
for r in rows: ws.append(["A", float(r[1]), float(r[2])])
ws.auto_filter.ref = "A1:C17"
ws.auto_filter.add_filter_column(0, ["A"])
for k in range(2, 10): ws.row_dimensions[k].hidden = True
wb.save(dest + "/masque_filtre.xlsx")
# 3. temoin : le jeu de controle seul
wb = Workbook(); ws = wb.active; ws.title = "Donnees"
ws.append(["t", "xt", "yt"])
for r in rows: ws.append([int(r[0]), float(r[1]), float(r[2])])
wb.save(dest + "/temoin.xlsx")
