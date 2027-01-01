import csv,sys,os,re,zipfile,openpyxl,xlsxwriter
o=sys.argv[1]; D='depot/tests/donnees/'
def lire(f): return [[(float(v) if k and v not in('','NA') else (None if k else v)) for v in l] for k,l in enumerate(csv.reader(open(f)))]
S=lire(D+'donnees_ln.csv'); T=lire(D+'triangle_mw.csv'); Z=lire(D+'triangle_mw_trapeze.csv')
def op(nom,l,maj):
    wb=openpyxl.Workbook(); ws=wb.active
    for r in l: ws.append(r)
    for k,v in maj.items(): ws[k]=v
    wb.save(f'{o}/{nom}_op.xlsx')
def xw(nom,l,maj,val=0):
    w=xlsxwriter.Workbook(f'{o}/{nom}_xw.xlsx'); s=w.add_worksheet()
    for i,r in enumerate(l):
        for j,v in enumerate(r):
            if v is not None: s.write(i,j,v)
    for k,v in maj.items():
        s.write_formula(k,v,None,val) if str(v).startswith('=') else s.write(k,v)
    w.close()
def both(n,l,m): op(n,l,m); xw(n,l,m)
both('serie_an',S,{'A9':'=A8+1','B9':f'={S[8][1]}*1','C9':f'={S[8][2]}*1'})
both('serie_annee_seule',S,{'A9':'=A8+1'})
both('serie_y_seul',S,{'C9':f'={S[8][2]}*1'})
both('serie_notes',S,{'D1':'note',**{f'D{i}':f'=C{i}/B{i}' for i in range(2,10)}})
both('serie_reserve_vide',S,{'A10':'=IF(Z1="","",1)','B10':'=IF(Z1="","",1)','C10':'=IF(Z1="","",1)'})
both('serie_ref_cellule_vide',S,{'D1':'note','D2':'=Z99'})
both('tri_col',T,{'I1':'="j7"','I2':f'={T[1][8]}*1'})
both('tri_montant',T,{'I2':f'={T[1][8]}*1'})
both('tri_projection',T,{'I3':'=H3*1.01','I4':'=H4*1.01'})
both('tri_projections_toutes',T,{f'{chr(65+c)}{r}':f'={chr(64+c)}{r}*1.01' for r in range(3,10) for c in range(11-r,9)})
both('trap_ligne',Z,{'A9':f'={Z[8][0]}*1','B9':f'={Z[8][1]}*1'})
both('trap_projection',Z,{f'{chr(65+c)}9':f'={chr(64+c)}9*1.01' for c in range(2,7)})
xw('serie_valeur_vide',S,{'B9':f'={S[8][1]}*1','C9':f'={S[8][2]}*1'},'')
# melange : A = xlsxwriter zero en C8 (perime), C9 sans valeur qui depend de C8
xw('melange',S,{'C8':f'={S[7][2]}*1','C9':f'=C8*{S[8][2]/S[7][2]!r}'})
p=f'{o}/melange_xw.xlsx'; q=f'{o}/melange_C9sans.xlsx'
with zipfile.ZipFile(p) as a, zipfile.ZipFile(q,'w') as b:
    for n in a.namelist():
        d=a.read(n)
        if n.endswith('sheet1.xml'): d,k=re.subn(rb'(<c r="C9"[^>]*><f>[^<]*</f>)<v>0</v>',rb'\1',d); assert k==1
        b.writestr(n,d)
os.remove(p)
