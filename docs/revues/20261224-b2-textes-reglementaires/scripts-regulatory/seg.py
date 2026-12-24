import re,pickle,hashlib,sys,difflib
T='/tmp/claude-0/s/356055783059/scratchpad/regulatory-b2'
def load(n): return pickle.load(open(f'{T}/{n}.pkl','rb'))
def seg(items):
    """dict cle -> liste (classe,texte) ; cles : 'art N', 'ann X' puis 'ann X/titre section'"""
    out={};key='debut';ann=None
    for c,t in items:
        if c.startswith('title-article'):
            m=re.match(r'Article (\d+(?:er)?(?: ?\w{1,8})?)$',t.replace('premier','1')) 
            key='art '+(re.sub('^Article ','',t))
            ann=None
        elif c=='title-annex-1': ann=re.sub('^ANNEXE ','',t); key='ann '+ann
        elif c.startswith('title-division') and ann is None: key='division '+t
        elif c=='title-gr-seq-level-1' and ann: key=f'ann {ann}/{t}'
        k=key
        out.setdefault(k,[]).append((c,t))
    return out
