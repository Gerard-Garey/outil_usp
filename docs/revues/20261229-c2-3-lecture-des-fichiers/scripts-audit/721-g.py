S=[(1,104.2,112),(2,118.41,120),(3,102.25,125),(4,99.1,130),(5,121.3,135),(6,109.34,141),(7,132.4,147),(8,131.22,153)]
def cell(v):
    if isinstance(v,str):
        ps=v.split("\n"); return '<table:table-cell office:value-type="string">'+''.join('<text:p>%s</text:p>'%p.replace("\t","<text:tab/>") for p in ps)+'</table:table-cell>'
    return '<table:table-cell office:value-type="float" office:value="%s"><text:p>%s</text:p></table:table-cell>'%(v,v)
def tab(n,rows): return '<table:table table:name="%s">'%n+''.join('<table:table-row>'+''.join(map(cell,r))+'</table:table-row>' for r in rows)+'</table:table>'
H='<?xml version="1.0" encoding="UTF-8"?><office:document xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" office:version="1.3" office:mimetype="application/vnd.oasis.opendocument.spreadsheet"><office:body><office:spreadsheet>'
F='</office:spreadsheet></office:body></office:document>'
def w(n,*t): open("lo/%s.fods"%n,"w").write(H+''.join(t)+F)
base=[["t","xt","yt","note"]]+[[*r,"n"] for r in S]
def m(i,j,v):
    b=[list(r) for r in base]; b[i][j]=v; return b
w("temoin",tab("D",base)); w("note2",tab("D",m(1,3,"deux\nlignes"))); w("tab",tab("D",m(1,3,"a\tb")))
w("autre",tab("D",base),tab("Notes",[["l1\nl2\tz"]])); w("titre",tab("D",m(0,3,"note\ninterne"))); w("xt_fin",tab("D",m(0,1,"xt\n"))); w("coupe",tab("D",m(0,1,"x\nt")))
w("cr",tab("D",m(1,3,"a&#13;b")))
