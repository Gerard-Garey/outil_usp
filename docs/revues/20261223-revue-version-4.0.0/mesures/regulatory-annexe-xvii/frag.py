import re,glob,os,sys
s=open(glob.glob('/home/user/outil_usp/TEXTE*.xhtml')[0],encoding='utf8').read()
out='/tmp/claude-0/s/684373063455/scratchpad/reg/html/'
def fr(name,a,b):
    x=s[a:b]
    open(out+name+'.html','w',encoding='utf8').write('<!DOCTYPE html><html><head><meta charset="utf-8"><style>body{font-family:serif;font-size:17px;width:980px;margin:12px;line-height:1.3} table{border-collapse:collapse} td{vertical-align:top;padding:2px 5px} table.borderOj td, .oj-table td{border:1px solid #999} .grid-container{display:grid;grid-template-columns:max-content auto;column-gap:8px} p{margin:5px 0}</style></head><body>'+x+'</body></html>')
def st(a): 
    return a
i=lambda t,frm=0: s.index(t,frm)
fr('art218-220', i('id="art_218"')-30, i('id="art_221"')-30)
fr('annexe2', 4982743-60, 4994237-60)
fr('annexe14', 6832215-60, 6837601-60)
a=6859960-60; b=7995021-60
x=s[a:b]
# section headings
for m in re.finditer(r'class="title-gr-seq-level-\d"[^>]*>(.*?)</p>',x,flags=re.S):
    print(m.start()+a, re.sub(r'<[^>]+>|\s+',' ',m.group(1)).strip()[:120])
fr('annexe17',a,b)
