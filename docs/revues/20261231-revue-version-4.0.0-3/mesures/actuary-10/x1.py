import openpyxl,csv,os
b='/tmp/claude-0/s/692414190370/scratchpad/actA/'; os.makedirs(b+'x1',exist_ok=True)
D=[(float(r['xt']),float(r['yt'])) for r in csv.DictReader(open(b+'depot/tests/donnees/donnees_ln.csv'))]
def w(n,h,col0,c0=1,r0=1,hide=False,title=None):
    wb=openpyxl.Workbook();s=wb.active
    for j,v in enumerate(h): s.cell(r0,c0+j,v)
    for i,(x,y) in enumerate(D):
        for j,v in enumerate((col0[i],x,y)): s.cell(r0+1+i,c0+j,v)
    if hide: s.column_dimensions['A'].hidden=True
    wb.save(b+'x1/'+n+'.xlsx')
Y=list(range(2015,2023))
w('annee',('annee','xt','yt'),Y); w('espace',(' ','xt','yt'),Y); w('sansentete',(None,'xt','yt'),Y)
w('decale_colB',('annee','xt','yt'),Y,c0=2); w('masquee',('annee','xt','yt'),Y,hide=True); w('entete_nombre',(2024,'xt','yt'),Y)
