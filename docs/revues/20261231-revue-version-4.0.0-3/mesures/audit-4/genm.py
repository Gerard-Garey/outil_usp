import csv
D="/tmp/claude-0/s/250433500012/scratchpad/aud7b/tests/donnees/donnees_ln.csv"
L=[l for l in csv.reader(open(D))]
def cel(v, cov=False, span=0):
    n="table:covered-table-cell" if cov else "table:table-cell"
    s=' table:number-rows-spanned="%d" table:number-columns-spanned="1"'%span if span else ""
    try: float(v); return '<%s%s office:value-type="float" office:value="%s"><text:p>%s</text:p></%s>'%(n,s,v,v,n)
    except ValueError: return '<%s%s office:value-type="string"><text:p>%s</text:p></%s>'%(n,s,v,n)
def fods(nom, lignes):
    x='''<?xml version="1.0" encoding="UTF-8"?><office:document xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" office:version="1.2" office:mimetype="application/vnd.oasis.opendocument.spreadsheet"><office:body><office:spreadsheet><table:table table:name="F">'''
    x+="".join("<table:table-row>"+"".join(l)+"</table:table-row>" for l in lignes)
    x+="</table:table></office:spreadsheet></office:body></office:document>"
    open("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/m/"+nom,"w").write(x)
R=[[cel(v) for v in l] for l in L]
# neuvieme ligne (t=9, valeurs etrangeres) couverte par la fusion verticale des lignes 9 et 10, contenu garde
R2=[r for r in R]; R2[8]=[cel(v,span=2) for v in L[8]]; R2.append([cel(v,cov=True) for v in ["9","60","70"]])
fods("fusion_lignes.fods", R2)
