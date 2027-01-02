import openpyxl,xlsxwriter,csv,re,zipfile,subprocess,os
from openpyxl.worksheet.formula import ArrayFormula
b='/tmp/claude-0/s/692004940939/scratchpad/mes/'; o=b+'x3/'
D=[(float(r['xt']),float(r['yt'])) for r in csv.DictReader(open('/tmp/claude-0/s/692004940939/scratchpad/clone-doc/tests/donnees/donnees_ln.csv'))]
# 1 openpyxl : sources E:G, matrice A2:C9
wb=openpyxl.Workbook();s=wb.active
for j,h in enumerate(('t','xt','yt')): s.cell(1,1+j,h)
s2=wb.create_sheet('src')
for i,(x,y) in enumerate(D):
    for j,v in enumerate((2015+i,x,y)): s2.cell(1+i,1+j,v)
s['A2']=ArrayFormula('A2:C9','=src!A1:C8'); wb.save(o+'1_openpyxl.xlsx')
# 2 LibreOffice le calcule
subprocess.run(['soffice','--headless','-env:UserInstallation=file://'+b+'lo','--convert-to','xlsx:Calc MS Excel 2007 XML','--outdir',o+'lo',o+'1_openpyxl.xlsx'],capture_output=True,timeout=110)
os.rename(o+'lo/1_openpyxl.xlsx',o+'2_libreoffice.xlsx')
# 3 openpyxl reecrit le classeur calcule
openpyxl.load_workbook(o+'2_libreoffice.xlsx').save(o+'3_lo_puis_openpyxl.xlsx')
# 4,5 xlsxwriter
def xw(n,dyn,val,rng='A2:C9'):
    w=xlsxwriter.Workbook(o+n);s=w.add_worksheet();q=w.add_worksheet('src')
    for j,h in enumerate(('t','xt','yt')): s.write(0,j,h)
    for i,(x,y) in enumerate(D):
        for j,v in enumerate((2015+i,x,y)): q.write(i,j,v)
    (s.write_dynamic_array_formula if dyn else s.write_array_formula)(rng,'=src!A1:C8',None,val); w.close()
xw('4_xlsxwriter_matrice.xlsx',False,2015); xw('5_xlsxwriter_dyn.xlsx',True,2015); xw('6_xlsxwriter_dyn_ancre.xlsx',True,2015,'A2')
# matrice sur la derniere colonne/ligne seulement : 7 lignes de nombres + matrice verticale A8:C9
def mixte(n):
    w=xlsxwriter.Workbook(o+n);s=w.add_worksheet();q=w.add_worksheet('src')
    for j,h in enumerate(('t','xt','yt')): s.write(0,j,h)
    for i,(x,y) in enumerate(D):
        for j,v in enumerate((2015+i,x,y)):
            q.write(i,j,v)
            if i<6: s.write(1+i,j,v)
    for j,c in enumerate('ABC'): s.write_array_formula(f'{c}8:{c}9',f'=src!{c}7:{c}8',None,(2021,)[0] if j==0 else D[6][j-1])
    w.close()
mixte('7_xlsxwriter_mixte.xlsx')
# forges a partir du classeur LibreOffice
z=zipfile.ZipFile(o+'2_libreoffice.xlsx'); S=z.read('xl/worksheets/sheet1.xml').decode()
print(re.findall(r'<row r="(?:2|9)".*?</row>',S,re.S))
def forge(n,T):
    with zipfile.ZipFile(o+n,'w',zipfile.ZIP_DEFLATED) as w:
        for i in z.namelist(): w.writestr(i, T if i=='xl/worksheets/sheet1.xml' else z.read(i))
r9=re.search(r'<row r="9".*?</row>',S,re.S).group(0)
forge('8_forge_ligne_absente.xlsx',S.replace(r9,''))
forge('9_forge_ligne_sans_valeur.xlsx',S.replace(r9,re.sub(r'<v>[^<]*</v>','',r9)))
r5=re.search(r'<row r="5".*?</row>',S,re.S).group(0)
forge('10_forge_ligne_milieu.xlsx',S.replace(r5,re.sub(r'<v>[^<]*</v>','',r5)))
