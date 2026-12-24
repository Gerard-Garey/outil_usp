import re,base64,hashlib,html,json,sys
from html.parser import HTMLParser
BLOCK={'p','div','td','tr','table','li','ul','ol','hr','body','h1','h2','h3','dl','dt','dd'}
def parse(f):
    items=[]; imgs=[]
    class P(HTMLParser):
        buf='';cls='';stk=[]
        def flush(s):
            t=re.sub(r'\s+',' ',s.buf.replace('\u00a0',' ')).strip()
            if t: items.append((s.cls,t))
            s.buf=''
        def handle_starttag(s,t,a):
            a=dict(a)
            if t in BLOCK: s.flush(); s.cls=''
            if t=='p': s.cls=a.get('class','')
            if t=='img':
                src=a['src']; mime,b=src.split(',',1) if src.startswith('data:') else (src,'')
                d=base64.b64decode(re.sub(r'\s','',b)) if b else b''
                k=len(imgs); imgs.append((mime,d,a.get('width'),a.get('height')))
                s.buf+=f' ⟦IMG{k}⟧ '
        def handle_startendtag(s,t,a): s.handle_starttag(t,a); (t in BLOCK) and s.flush()
        def handle_endtag(s,t):
            if t in BLOCK: s.flush()
        def handle_data(s,d): s.buf+=d
        def handle_comment(s,d): pass
    p=P(convert_charrefs=True); src=open(f,encoding='utf8').read()
    p.feed(src); p.close(); p.flush()
    return items,imgs
