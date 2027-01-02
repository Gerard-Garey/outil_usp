import zipfile, csv, os, re
B="/tmp/claude-0/s/250433500012/scratchpad/act3/"; D=B+"depot/tests/donnees/"; O=B+"f/"
def rows(f): return [r for r in csv.reader(open(D+f))]
ln=rows("donnees_ln.csv"); tz=rows("triangle_mw_trapeze.csv"); mw=rows("triangle_mw.csv")
def col(k): return "ABCDEFGHIJKLMN"[k]
def c(ref,v):
    if v=="" : return ""
    try: float(v); return f'<c r="{ref}"><v>{v}</v></c>'
    except ValueError: return f'<c r="{ref}" t="inlineStr"><is><t>{v}</t></is></c>'
def feuille(L, rempl={}, fin=""):
    x=""
    for i,l in enumerate(L):
        x+=f'<row r="{i+1}">'+"".join(rempl.get(col(j)+str(i+1), c(col(j)+str(i+1),v)) for j,v in enumerate(l))+"</row>"
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>'+x+fin+'</sheetData></worksheet>'
def ecrire(nom, xml, calc=''):
    z=zipfile.ZipFile(O+nom+".xlsx","w",zipfile.ZIP_DEFLATED)
    z.writestr("[Content_Types].xml",'<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>')
    z.writestr("_rels/.rels",'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>')
    z.writestr("xl/workbook.xml",'<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="F" sheetId="1" r:id="rId1"/></sheets>'+calc+'</workbook>')
    z.writestr("xl/_rels/workbook.xml.rels",'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>')
    z.writestr("xl/worksheets/sheet1.xml",xml); z.close()
formes={"a_sans_v":('','%s'),"b_v_autoferme":('','%s<v/>'),"c_v_vide":('','%s<v></v>'),
 "d_str_sans_v":(' t="str"','%s'),"e_str_v_autoferme":(' t="str"','%s<v/>'),"f_str_v_vide":(' t="str"','%s<v></v>'),
 "g_n_sans_v":(' t="n"','%s'),"h_v_zero":('','%s<v>0</v>')}
x9,y9=ln[8][1],ln[8][2]
F={"A9":"A8+1","B9":f"{x9}*1","C9":f"{y9}*1"}
def cf(r,f,forme): t,m=formes[forme]; return f'<c r="{r}"{t}>'+m%f"<f>{f}</f>"+"</c>"
for k in formes:
    ecrire("s_"+k, feuille(ln,{r:cf(r,f,k) for r,f in F.items()}))
    # ligne de reserve : formules IF rendant "" a l'ouverture
    R="".join(cf(r,'IF(H1="","",1)',k) for r in ("A10","B10","C10"))
    ecrire("r_"+k, feuille(ln,fin=f'<row r="10">{R}</row>'))
    # colonne de notes : ratio
    L=[l+["note" if i==0 else ""] for i,l in enumerate(ln)]
    ecrire("n_"+k, feuille(L,fin="").replace('</row>','@') if False else feuille([l+(["note"] if i==0 else ["1"]) for i,l in enumerate(ln)],{f"D{i}":cf(f"D{i}",f"C{i}/B{i}",k) for i in range(2,10)}))
    # trapeze : derniere ligne, i saisi ou en formule
    ecrire("t_"+k, feuille(tz,{"A9":cf("A9","A8+1",k),"B9":cf("B9",f"{tz[8][1]}*1",k)}))
    ecrire("ti_"+k, feuille(tz,{"B9":cf("B9",f"{tz[8][1]}*1",k)}))
    # triangle carre : derniere colonne j7, en-tete et valeur
    ecrire("cj_"+k, feuille(mw,{"I1":cf("I1",'"j7"',k),"I2":cf("I2",f"{mw[1][8]}*1",k)}))
ecrire("p_partagee", feuille(ln,{"A9":'<c r="A9"><f t="shared" si="0"/></c>',"B9":'<c r="B9"><f t="shared" si="1"/></c>',"C9":'<c r="C9"><f t="shared" si="2"/></c>'}))
ecrire("p_f_vide", feuille(ln,fin='<row r="10"><c r="A10"><f></f></c></row>'))
ecrire("temoin", feuille(ln)); ecrire("temoin_tz", feuille(tz)); ecrire("temoin_mw", feuille(mw))
