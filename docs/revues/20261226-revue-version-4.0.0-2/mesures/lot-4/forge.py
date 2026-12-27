import zipfile, sys, struct, zlib
W="/tmp/claude-0/s/343136038069/scratchpad/etape7/4/"
CT='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>'
RELS='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
WB='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Donnees" sheetId="1" r:id="rId1"/></sheets></workbook>'
WR='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>'
xt=[104.2,102.5,110.1,120.3,125.7,130.2,128.9,140.4]; yt=[71.3,64.2,80.1,77.7,95.2,88.1,99.3,91.4]
def feuille(xt=xt,yt=yt,apres=''):
    r='<row r="1"><c r="A1" t="inlineStr"><is><t>t</t></is></c><c r="B1" t="inlineStr"><is><t>xt</t></is></c><c r="C1" t="inlineStr"><is><t>yt</t></is></c></row>'
    for i,(a,b) in enumerate(zip(xt,yt)):
        r+='<row r="%d"><c r="A%d"><v>%d</v></c><c r="B%d"><v>%s</v></c><c r="C%d"><v>%s</v></c></row>'%(i+2,i+2,i+1,i+2,a,i+2,b)
    return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>'+r+'</sheetData>'+apres+'</worksheet>'
def ecrire(nom, parts, comp=zipfile.ZIP_DEFLATED):
    with zipfile.ZipFile(W+nom,'w',comp) as z:
        for n,c in parts: z.writestr(n,c)
base=[('[Content_Types].xml',CT),('_rels/.rels',RELS),('xl/workbook.xml',WB),('xl/_rels/workbook.xml.rels',WR),('xl/worksheets/sheet1.xml',feuille())]
if __name__=='__main__':
    ecrire('base.xlsx',base)
    ecrire('stored.xlsx',base,zipfile.ZIP_STORED)
    # 1. octet altere dans une entree stockee (CRC faux)
    b=open(W+'stored.xlsx','rb').read(); i=b.index(b'<v>104.2</v>'); b2=b[:i+3]+b'9'+b[i+4:]
    open(W+'crc_stored.xlsx','wb').write(b2)
    # 2. entree dupliquee
    import warnings; warnings.simplefilter('ignore')
    ecrire('dup_feuille.xlsx',base+[('xl/worksheets/sheet1.xml',feuille(xt=[999]+xt[1:]))])
    ecrire('dup_casse.xlsx',base+[('xl/worksheets/Sheet1.xml',feuille(xt=[999]+xt[1:]))])
    # 3. alteration d'un octet dans le flux deflate : recherche exhaustive des bits qui donnent un XML lisible
    b=open(W+'base.xlsx','rb').read()
    with zipfile.ZipFile(W+'base.xlsx') as z: inf=z.getinfo('xl/worksheets/sheet1.xml')
    h=inf.header_offset; nl,el=struct.unpack('<HH',b[h+26:h+30]); d0=h+30+nl+el; n=inf.compress_size
    orig=feuille().encode(); k=0; res=[]
    for p in range(n):
        for bit in range(8):
            c=bytearray(b[d0:d0+n]); c[p]^=1<<bit
            try: x=zlib.decompressobj(-15).decompress(bytes(c))
            except Exception: continue
            if len(x)==len(orig) and x!=orig:
                res.append((p,bit,sum(u!=v for u,v in zip(x,orig))))
    print('flux', n, 'octets ; bits donnant une sortie de meme longueur, differente:', len(res))
    j=0
    for p,bit,nd in res:
        c=bytearray(b); c[d0+p]^=1<<bit
        open(W+'crc_def_%03d.xlsx'%j,'wb').write(bytes(c)); j+=1
