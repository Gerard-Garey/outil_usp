import csv,zipfile,sys,re
D,O=sys.argv[1],sys.argv[2]
s=list(csv.reader(open(D+"/donnees_ln.csv"))); t=list(csv.reader(open(D+"/triangle_mw.csv")))
L="ABCDEFGHIJKLMNOP"
CT='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>'
R='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/%s" Target="%s"/></Relationships>'
W='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Donnees" sheetId="1" r:id="rId1"/></sheets></workbook>'
def cell(ref,v):
    if v=="": return ""
    if v.startswith("<"): return v.replace("REF",ref)
    try: float(v); return f'<c r="{ref}"><v>{v}</v></c>'
    except ValueError: return f'<c r="{ref}" t="inlineStr"><is><t>{v}</t></is></c>'
def ecrire(nom,rows,rattr={},cols="",fmt="",extra="",brut={}):
    b=""
    for i,r in enumerate(rows,1):
        a=rattr.get(i,"")
        b+=f'<row r="{i}"{" " if a else ""}{a}>'+"".join(cell(L[j]+str(i),v) for j,v in enumerate(r))+brut.get(i,"")+"</row>"
    x=('<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:x="urn:x" xmlns:x14ac="http://schemas.microsoft.com/office/spreadsheetml/2009/9/ac">'
       +fmt+(f"<cols>{cols}</cols>" if cols else "")+f"<sheetData>{b}</sheetData>"+extra+"</worksheet>")
    with zipfile.ZipFile(f"{O}/{nom}.xlsx","w",zipfile.ZIP_DEFLATED) as z:
        for n,c in (("[Content_Types].xml",CT),("_rels/.rels",R%("officeDocument","xl/workbook.xml")),("xl/workbook.xml",W),("xl/_rels/workbook.xml.rels",R%("worksheet","worksheets/sheet1.xml")),("xl/worksheets/sheet1.xml",x)): z.writestr(n,c)
anc=[s[0],["-1","95","85"],["0","99","60"]]+s[1:]
note=[r+[n] for r,n in zip(s,["note"]+["n%d"%k for k in range(1,9)])]
M={2:'hidden="1"',3:'hidden="1"'}
all_={i:'hidden="0"' for i in range(1,20)}
C=lambda a,lo=4,hi=4:f'<col min="{lo}" max="{hi}" {a}/>'
# lignes
ecrire("L00_temoin",s); ecrire("L00b_temoin_anc",anc)
ecrire("L01_h1",anc,M); ecrire("L02_true",anc,{2:'hidden="true"',3:'hidden="true"'})
ecrire("L03_apos",anc,{2:"hidden='1'"})
ecrire("L04_h0",s,all_); ecrire("L05_false",s,{i:'hidden="false"' for i in range(1,20)})
ecrire("L06_plan",anc,{2:'hidden="1" outlineLevel="1"',3:'hidden="1" outlineLevel="1"',4:'collapsed="1"'})
ecrire("L07_plan_ouvert",anc,{2:'outlineLevel="1"',3:'outlineLevel="1"'})
ecrire("L08_entete",s,{1:'hidden="1"'}); 
ecrire("L09_ht0_custom",anc,{2:'ht="0" customHeight="1"',3:'ht="0" customHeight="1"'})
ecrire("L10_ht0",anc,{2:'ht="0"',3:'ht="0"'}); ecrire("L11_ht0.0",anc,{2:'ht="0.0" customHeight="1"'})
ecrire("L12_ht0.75",anc,{2:'ht="0.75" customHeight="1"'})
Z='<sheetFormatPr defaultRowHeight="15" zeroHeight="1"/>'
ecrire("L13_zero",anc,fmt=Z); ecrire("L14_zero_h0",anc,{i:'hidden="0"' for i in range(1,20)},fmt=Z)
ecrire("L15_zero_ht",anc,{i:'ht="15" customHeight="1"' for i in range(1,20)},fmt=Z)
ecrire("L16_zero_h1",anc,M,fmt=Z)
ecrire("L17_dfht0_zero",anc,fmt='<sheetFormatPr defaultRowHeight="0" zeroHeight="1"/>')
ecrire("L17b_dfht0",anc,fmt='<sheetFormatPr defaultRowHeight="0" customHeight="1"/>')
ecrire("L18_vide_stylee",s+[["","",""]],{10:'hidden="1"'},brut={10:'<c r="A10" s="0"/><c r="B10" s="0"/>'})
ecrire("L19_blancs",s,{10:'hidden="1"'}) 
ecrire("L19_blancs",s+[["<c r=\"REF\" t=\"inlineStr\"><is><t> </t></is></c>"]],{10:'hidden="1"'})
ecrire("L20_formule_vide",s+[["<c r=\"REF\" t=\"str\"><f>A1</f><v></v></c>"]],{10:'hidden="1"'})
ecrire("L20b_formule_sans_v",s+[["<c r=\"REF\"><f>A1</f></c>"]],{10:'hidden="1"'})
ecrire("L21_texte_note",s+[["","","","total"]],{10:'hidden="1"'})
ecrire("L22_repete",anc,{2:'hidden="0" hidden="1"'}); ecrire("L23_prefixe",anc,{2:'x:hidden="1"'})
ecrire("L24_TRUE",anc,{2:'hidden="TRUE"'}); ecrire("L25_deux",anc,{2:'hidden="2"'}); ecrire("L26_vide",anc,{2:'hidden=""'}); ecrire("L27_Hidden",anc,{2:'Hidden="1"'})
ecrire("L28_dyDescent",s,{i:'spans="1:3" x14ac:dyDescent="0.25"' for i in range(1,20)})
ecrire("L29_ht_abc",anc,{2:'ht="abc"'}); ecrire("L30_ht_neg",anc,{2:'ht="-1" customHeight="1"'}); ecrire("L31_ref",anc,{2:'hidden="&#49;"'}); ecrire("L32_blanc",anc,{2:'hidden=" 1 "'})
# colonnes, series
ecrire("C00_note",note)
ecrire("C01_note_h1",note,cols=C('width="9" hidden="1"')); ecrire("C02_y_h1",s,cols=C('width="9" hidden="1"',3,3)); ecrire("C02b_t_h1",s,cols=C('width="9" hidden="true"',1,1))
ecrire("C03_w0_seul",s,cols=C('width="0" customWidth="1"',3,3)); ecrire("C03b_w0_sans_custom",s,cols=C('width="0"',3,3)); ecrire("C04_droite",s,cols=C('width="0" hidden="1" customWidth="1"',4,16384))
ecrire("C05_plage",s,cols=C('width="9" hidden="1"',2,16384)); ecrire("C06_h0",s,cols=C('width="9" hidden="0"',1,3)); ecrire("C06b_false",s,cols=C('width="9" hidden="false"',1,3))
DC='<sheetFormatPr defaultColWidth="0" defaultRowHeight="15"/>'
ecrire("C07_dcw0",s,fmt=DC); ecrire("C08_dcw0_col",s,fmt=DC,cols=C('width="9" customWidth="1"',1,3)); ecrire("C08b_dcw0_col_partiel",s,fmt=DC,cols=C('width="9" customWidth="1"',1,2))
ecrire("C09_plan",s,cols=C('width="9" hidden="1" outlineLevel="1"',2,2)); ecrire("C10_repete",s,cols=C('width="9" hidden="0" hidden="1"',2,2)); ecrire("C11_prefixe",s,cols=C('width="9" x:hidden="1"',2,2)); ecrire("C12_TRUE",s,cols=C('width="9" hidden="TRUE"',2,2))
ecrire("C13_minabs",s,cols='<col width="9" hidden="1"/>'); ecrire("C14_min>max",s,cols=C('width="9" hidden="1"',3,2)); ecrire("C15_chevauche",s,cols=C('width="9" hidden="1"',2,3)+C('width="9"',2,3))
ecrire("C16_sans_width",s,cols=C('hidden="1"',2,2))
# triangle
T=[r[:] for r in t]
ecrire("T00_temoin",T); ecrire("T01_j67",T,cols=C('width="9" hidden="1"',8,9)); ecrire("T02_droite",T,cols=C('width="0" hidden="1" customWidth="1"',10,16384))
ecrire("T03_i",T,cols=C('width="9" hidden="1"',1,1)); ecrire("T04_ligne",T,{9:'hidden="1"'}); ecrire("T05_entete",T,{1:'hidden="1"'})
ecrire("T06_col_entete_seul",[r+(["note"] if k==0 else [""]) for k,r in enumerate(T)],cols=C('width="9" hidden="1"',10,10))
ecrire("T07_l1",T,{2:'hidden="1"'})
ecrire("L33_collapsed_seul",anc,{2:'outlineLevel="1"',3:'outlineLevel="1"',4:'collapsed="1"'})
ecrire("L34_collapsed_dessus",anc,{1:'collapsed="1"',2:'outlineLevel="1"',3:'outlineLevel="1"'},fmt='<sheetPr><outlinePr summaryBelow="0"/></sheetPr>')
ecrire("C17_collapsed_seul",s,cols=C('width="9" outlineLevel="1"',2,2)+C('width="9" collapsed="1"',3,3))
ecrire("C18_controle",s,extra='<controls xmlns:xdr="urn:xdr"><anchor><from><xdr:col>1</xdr:col><xdr:row>1</xdr:row></from></anchor></controls>')
ecrire("C19_colprefixe",s,fmt='<x:cols><x:col min="3" max="3" hidden="1"/></x:cols>')
ecrire("C20_w0.0",s,cols=C('width="0.0"',3,3))
