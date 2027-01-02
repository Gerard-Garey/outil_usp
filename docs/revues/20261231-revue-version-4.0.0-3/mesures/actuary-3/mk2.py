import csv, sys
from openpyxl import Workbook
src, dest = sys.argv[1], sys.argv[2]
rows = list(csv.reader(open(src)))
wb = Workbook(); ws = wb.active; ws.title = "Triangle"
ws.append(rows[0])
for r in rows[1:]: ws.append([float(c) if c != "" else None for c in r])
ws.column_dimensions['H'].hidden = True; ws.column_dimensions['I'].hidden = True   # j6 et j7
wb.save(dest + "/tri_colonnes_masquees.xlsx")
