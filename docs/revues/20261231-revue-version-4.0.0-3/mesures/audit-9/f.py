import zipfile,os,sys
out='/tmp/claude-0/s/250433500012/scratchpad/audit-fin/x/';os.makedirs(out,exist_ok=True)
d=[l.strip().replace('"','').split(',') for l in open('/tmp/claude-0/s/250433500012/scratchpad/clone-audit/tests/donnees/donnees_ln.csv')]
NS='xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"'
def cell(r,c,v): 
    ref='ABCDEFG'[c]+str(r)
    return f'<c r="{ref}" t="inlineStr"><is><t>{v}</t></is></c>' if r==1 else f'<c r="{ref}"><v>{v}</v></c>'
def sheet(rows,mod={},rowatt={},cols='',extra=''):
    s=''
    for i,row in enumerate(rows,1):
        s+=f'<row r="{i}"{rowatt.get(i,"")}>'+''.join(mod.get('ABCDEFG'[j]+str(i),cell(i,j,v)) for j,v in enumerate(row))+'</row>'
    return f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<worksheet {NS}>{cols}<sheetData>{s}{extra}</sheetData></worksheet>'
def wb(n,sheets,states=None):
    states=states or ['']*len(sheets)
    with zipfile.ZipFile(out+n+'.xlsx','w',zipfile.ZIP_DEFLATED) as z:
        z.writestr('[Content_Types].xml','<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'+''.join(f'<Override PartName="/xl/worksheets/sheet{i+1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>' for i in range(len(sheets)))+'</Types>')
        z.writestr('_rels/.rels','<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>')
        z.writestr('xl/workbook.xml',f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<workbook {NS}><sheets>'+''.join(f'<sheet name="F{i+1}" sheetId="{i+1}"{states[i]} r:id="rId{i+1}"/>' for i in range(len(sheets)))+'</sheets></workbook>')
        z.writestr('xl/_rels/workbook.xml.rels','<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'+''.join(f'<Relationship Id="rId{i+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i+1}.xml"/>' for i in range(len(sheets)))+'</Relationships>')
        for i,s in enumerate(sheets): z.writestr(f'xl/worksheets/sheet{i+1}.xml',s)
F=lambda r:f'<c r="{r}"><f>A1</f></c>'
sans_t=[r[1:] for r in d]
an=[(['annee'] if i==0 else [str(2014+i)])+r[1:] for i,r in enumerate(d)]
an9=an+[['9999','','']]
wb('01_temoin',[sheet(d)])
wb('02_annee',[sheet(an)])
wb('03_annee_formule_avec_v',[sheet(an,{f'A{k}':f'<c r="A{k}"><f>A{k-1}+1</f><v>{2013+k}</v></c>' for k in range(3,10)})])
wb('04_annee_formule_sans_v',[sheet(an,{f'A{k}':F(f'A{k}') for k in range(3,10)})])
wb('05_annee_formule_str_vide',[sheet(an,{f'A{k}':f'<c r="A{k}" t="str"><f>A1</f><v></v></c>' for k in range(2,10)})])
wb('06_annee_masquee_formule',[sheet(an,{'A5':F('A5')},cols='<cols><col min="1" max="1" width="9" hidden="1"/></cols>')])
wb('07_annee_masquee',[sheet(an,cols='<cols><col min="1" max="1" width="9" hidden="1"/></cols>')])
wb('08_entete_formule',[sheet(d,{'B1':F('B1')})])
wb('09_entete_t_formule_sans_v',[sheet(d,{'A1':F('A1')})])
wb('10_f1_formule_f2_donnees',[sheet([['x']],{'A1':F('A1')}),sheet(d)])
wb('11_f1_masquee_formule',[sheet([['x']],{'A1':F('A1')}),sheet(d)],[' state="hidden"',''])
wb('12_f1_donnees_f2_formule',[sheet(d),sheet([['x']],{'A1':F('A1')})])
wb('13_total_formule_avec_v',[sheet(d+[['9','',''] ],{'A10':'<c r="A10" t="inlineStr"><is><t>Total</t></is></c>','B10':'<c r="B10"><f>SUM(B2:B9)</f><v>900</v></c>','C10':'<c r="C10"><f>SUM(C2:C9)</f><v>600</v></c>'})])
wb('14_annee_total',[sheet(an+[['x','y','z']],{'A10':'<c r="A10" t="inlineStr"><is><t>Total</t></is></c>','B10':'<c r="B10"><f>SUM(B2:B9)</f><v>900</v></c>','C10':'<c r="C10"><f>SUM(C2:C9)</f><v>600</v></c>'})])
wb('15_ligne_formule_seule_row_hidden',[sheet(d+[['9','','']],{'A10':F('A10'),'B10':'','C10':''},rowatt={10:' hidden="1"'})])
wb('16_array_ligne',[sheet(d,{'A9':'<c r="A9"><f t="array" ref="A9:C9">A8:C8</f><v>8</v></c>','B9':'<c r="B9"/>','C9':'<c r="C9"/>'})])
wb('17_formule_bool_err',[sheet(d,{'B9':'<c r="B9" t="str"><f>A1</f><v></v></c>'})])
wb('18_formule_v_blanc',[sheet(d,{'B9':'<c r="B9"><f>A1</f><v> </v></c>'})])
import shutil
m={f'{c}8':f'<c r="{c}8"><f t="array" ref="{c}8:{c}9">{c}1</f><v>{d[7]["ABC".index(c)]}</v></c>' for c in 'ABC'}
m.update({f'{c}9':f'<c r="{c}9"/>' for c in 'ABC'})
wb('19_array_vertical',[sheet(d,m)])
