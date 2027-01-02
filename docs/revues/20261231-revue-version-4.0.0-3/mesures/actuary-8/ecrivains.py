# classeurs ecrits par des bibliotheques, formules non calculees
import openpyxl, xlsxwriter, csv, os, sys, shutil
B="/tmp/claude-0/s/250433500012/scratchpad/act3/"; D=B+"depot/tests/donnees/"; O=B+"py/"; s=sys.argv[1]
def rows(f): 
    r=list(csv.reader(open(D+f))); return [r[0]]+[[None if c=="" else float(c) for c in l] for l in r[1:]]
ln=rows("donnees_ln.csv"); tz=rows("triangle_mw_trapeze.csv")
# classeur juste, enregistre par LibreOffice (formules calculees), puis reecrit par openpyxl
wb=openpyxl.load_workbook(B+"lo/x/s_a_sans_v.xlsx"); wb.save(O+s+"_lo_reecrit.xlsx")
wb=openpyxl.load_workbook(B+"lo/x/r_a_sans_v.xlsx"); wb.save(O+s+"_lo_reserve_reecrit.xlsx")
wb=openpyxl.Workbook(); ws=wb.active
for l in ln: ws.append(l)
ws["E1"]="note"
for i in range(2,10): ws["E%d"%i]="=C%d/B%d"%(i,i)
wb.save(O+s+"_note.xlsx")
if s=="lxml":
    for nom,L,F in (("xw_series",ln,{(8,0):"=A8+1",(8,1):"=100+31.22",(8,2):"=80+1"}),("xw_trapeze_sous",tz,{})):
        w=xlsxwriter.Workbook(O+nom+".xlsx"); ws=w.add_worksheet()
        for i,l in enumerate(L):
            for j,v in enumerate(l):
                if (i,j) in F: ws.write_formula(i,j,F[(i,j)])
                elif v is not None: ws.write(i,j,v)
        w.close()
