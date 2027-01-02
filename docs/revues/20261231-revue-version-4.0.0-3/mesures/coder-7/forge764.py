import csv,sys,os,openpyxl,xlsxwriter
o=sys.argv[1]; D='tests/donnees/'
def lire(f): 
    return [[(float(v) if k and v not in('','NA') else (None if k else v)) for v in l] for k,l in enumerate(csv.reader(open(f)))]
S=lire(D+'donnees_ln.csv'); T=lire(D+'triangle_mw.csv')
def ec(nom,l,maj={}):
    wb=openpyxl.Workbook(); ws=wb.active
    for r in l: ws.append(r)
    for k,v in maj.items(): ws[k]=v
    wb.save(f'{o}/{nom}.xlsx')
    w=xlsxwriter.Workbook(f'{o}/{nom}_xw.xlsx'); s=w.add_worksheet()
    for i,r in enumerate(l):
        for j,v in enumerate(r):
            if v is not None: s.write(i,j,v)
    for k,v in maj.items(): s.write(k,v)
    w.close()
ec('serie_valeurs',S)
ec('serie_derniere_annee',S,{'A9':'=A8+1','B9':f'={S[8][1]}*1','C9':f'={S[8][2]}*1'})
ec('serie_notes',S,{'D1':'note',**{f'D{i}':f'=C{i}/B{i}' for i in range(2,10)}})
ec('triangle_derniere_col',T,{'I2':f'={T[1][8]}*1'})
ec('triangle_projection',T,{'I3':'=H3*1.01'})
