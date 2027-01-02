import csv, openpyxl, os
D="/tmp/claude-0/s/250433500012/scratchpad/aud7b/tests/donnees/"; O="/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/f_sanslxml/"
def rows(f): 
    r=list(csv.reader(open(D+f))); return [r[0]]+[[None if c=="" else float(c) for c in l] for l in r[1:]]
ln=rows("donnees_ln.csv"); tz=rows("triangle_mw_trapeze.csv"); mw=rows("triangle_mw.csv")
def ecrire(nom, L, pre=None):
    wb=openpyxl.Workbook(); ws=wb.active
    for l in L: ws.append(l)
    if pre: pre(ws, wb)
    wb.save(O+nom)
ecrire("temoin_ln.xlsx", ln); ecrire("temoin_tz.xlsx", tz)
# derniere annee en formules, jamais recalculee par un tableur (openpyxl n'ecrit pas de valeur)
def f1(ws,wb): ws["A9"]="=A8+1"; ws["B9"]="=100+31.22"; ws["C9"]="=%r*1"%ln[8][2]
ecrire("formule_derniere_annee.xlsx", ln, f1)
def f2(ws,wb): ws["B9"]="=100+31.22"; ws["C9"]="=%r*1"%ln[8][2]
ecrire("formule_derniere_sans_t.xlsx", [l[1:] for l in ln], lambda ws,wb: (ws.__setitem__("A9","=100+31.22"), ws.__setitem__("B9","=%r*1"%ln[8][2])))
ecrire("formule_t_saisi.xlsx", ln, f2)
def f3(ws,wb):
    for r in range(2,10): ws["B%d"%r]="=%r*1"%ln[r-1][1]
ecrire("formule_xt_seul.xlsx", ln, f3)
sans_i=[l[1:] for l in tz]
def f4(ws,wb): ws["A9"]="=%r*1"%sans_i[8][0]
ecrire("tz_formule_derniere_sans_i.xlsx", sans_i, f4)
ecrire("tz_formule_derniere_avec_i.xlsx", tz, lambda ws,wb:(ws.__setitem__("A9","=A8+1"), ws.__setitem__("B9","=%r*1"%tz[8][1])))
# deux dernieres
def f5(ws,wb):
    for r in (8,9): ws["A%d"%r]="=A%d+1"%(r-1); ws["B%d"%r]="=%r*1"%ln[r-1][1]; ws["C%d"%r]="=%r*1"%ln[r-1][2]
ecrire("formule_2_dernieres.xlsx", ln, f5)
# toutes en formules
def f6(ws,wb):
    for r in range(2,10):
        ws["A%d"%r]="=%d"%(r-1); ws["B%d"%r]="=%r*1"%ln[r-1][1]; ws["C%d"%r]="=%r*1"%ln[r-1][2]
ecrire("formule_toutes.xlsx", ln, f6)
# cellules fusionnees : openpyxl
ecrire("fusion.xlsx", ln, lambda ws,wb: ws.merge_cells("B3:B4"))
# ligne de total
s=[None]+[sum(l[k] for l in tz[1:] if l[k] is not None) for k in range(1,7)]
ecrire("tz_total_i_vide.xlsx", tz+[s]); ecrire("tz_total_sans_i.xlsx", [l[1:] for l in tz]+[s[1:]])
s8=[sum(l[k] for l in mw[1:] if l[k] is not None) for k in range(1,9)]
ecrire("mw_total_sans_i.xlsx", [l[1:] for l in mw]+[s8])
ecrire("mw_total_i.xlsx", mw+[["Total"]+s8])
ecrire("ln_total_sans_t.xlsx", [l[1:] for l in ln]+[[sum(l[1] for l in ln[1:]), sum(l[2] for l in ln[1:])]])
ecrire("ln_total_t_vide.xlsx", ln+[[None, sum(l[1] for l in ln[1:]), sum(l[2] for l in ln[1:])]])
