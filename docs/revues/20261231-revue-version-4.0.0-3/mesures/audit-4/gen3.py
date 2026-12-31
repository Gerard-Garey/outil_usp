import csv, xlsxwriter
D="/tmp/claude-0/s/250433500012/scratchpad/aud7b/tests/donnees/"; O="/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/g/"
def rows(f):
    r=list(csv.reader(open(D+f))); return [r[0]]+[[None if c=="" else float(c) for c in l] for l in r[1:]]
ln=rows("donnees_ln.csv"); tz=rows("triangle_mw_trapeze.csv"); mw=rows("triangle_mw.csv")
def ecrire(nom, L, fx=None, opts={}):
    wb=xlsxwriter.Workbook(O+nom,opts); ws=wb.add_worksheet()
    for r,l in enumerate(L):
        for c,v in enumerate(l):
            if v is not None: ws.write(r,c,v)
    if fx: fx(ws,wb)
    wb.close()
ecrire("xw_formule_derniere.xlsx", ln, lambda ws,wb:(ws.write_formula("B9","=100+31.22"),ws.write_formula("C9","=117")))
ecrire("xw_formule_yt.xlsx", ln, lambda ws,wb:ws.write_formula("C9","=117"))
ecrire("xw_formule_toute_derniere.xlsx", ln, lambda ws,wb:(ws.write_formula("A9","=A8+1"),ws.write_formula("B9","=100+31.22"),ws.write_formula("C9","=117")))
ecrire("xw_tz_j0_derniere.xlsx", tz, lambda ws,wb:ws.write_formula("B9","=300"))
ecrire("xw_tz_diag.xlsx", tz, lambda ws,wb:ws.write_formula("G4","=300"))
ecrire("xw_mw_diag.xlsx", mw, lambda ws,wb:[ws.write_formula(9-j,j,"=1") for j in range(1,9)])
ecrire("xw_tz_vides_blancs.xlsx", tz, lambda ws,wb:[ws.write_formula(r,c,'=""',None,'') for r in range(1,9) for c in range(1,7) if tz[r][c] is None])
ecrire("xw_mw_zeros_sous_diag.xlsx", mw, lambda ws,wb:[ws.write(r,c,0) for r in range(1,9) for c in range(1,9) if mw[r][c] is None])
ecrire("xw_tz_zeros_sous_diag.xlsx", tz, lambda ws,wb:[ws.write(r,c,0) for r in range(1,9) for c in range(1,7) if tz[r][c] is None])
