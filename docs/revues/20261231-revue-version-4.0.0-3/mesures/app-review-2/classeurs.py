# classeurs.py <dossier des donnees du depot> <sortie> : classeurs a lignes / colonnes masquees (openpyxl)
import csv, sys, openpyxl
from openpyxl.utils import get_column_letter as L
src, out = sys.argv[1:]
def lire(f): 
    r = list(csv.reader(open(f"{src}/{f}")))
    return [r[0]] + [[float(v) if v not in ("", "NA") else None for v in l] for l in r[1:]]
def ecrire(nom, t, lignes=(), cols=(), feuilles=1, extra=None, largeur0=()):
    wb = openpyxl.Workbook(); ws = wb.active; ws.title = "Donnees"
    for l in t: ws.append(l)
    for i in lignes: ws.row_dimensions[i].hidden = True
    for c in cols: ws.column_dimensions[c].hidden = True
    if extra: extra(ws)
    for k in range(1, feuilles): wb.create_sheet(f"Notes {k}")["A1"] = "note"
    wb.save(f"{out}/{nom}.xlsx")
ln = lire("donnees_ln.csv"); mw = lire("triangle_mw.csv"); tz = lire("triangle_mw_trapeze.csv")
anc = [ln[0], [1, 90.0, 60.0], [2, 95.0, 88.0]] + [[l[0] + 2] + l[1:] for l in ln[1:]]
ecrire("ln_ligne", anc, lignes=(2, 3)); ecrire("ln_ligne_2f", anc, lignes=(2, 3), feuilles=2)
ecrire("ln_col_yt", ln, cols=("C",)); ecrire("ln_col_t", ln, cols=("A",))
ecrire("ln_col_notes", [ln[0] + ["notes"]] + [l + ["n"] for l in ln[1:]], cols=("D",))
ecrire("ln_ok", ln); ecrire("ln_ok_2f", ln, feuilles=2)
def filt(ws):
    ws.auto_filter.ref = f"A1:C{len(anc)}"; ws.auto_filter.add_filter_column(0, [str(k) for k in range(3, 11)])
    for i in (2, 3): ws.row_dimensions[i].hidden = True
ecrire("ln_filtre", anc, extra=filt)
ecrire("mw_ligne", mw, lignes=(3,)); ecrire("mw_col", mw, cols=("C",)); ecrire("mw_col_i", mw, cols=("A",))
ecrire("tz_lignes", tz, lignes=(2, 3)); ecrire("mw_ok", mw); ecrire("tz_ok", tz); ecrire("tz_ok_2f", tz, feuilles=2)
