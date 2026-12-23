import re,glob
s=open(glob.glob('/home/user/outil_usp/TEXTE*.xhtml')[0],encoding='utf8').read()
hs=s.find('<head'); he=s.find('</head>')+7
head=s[hs:he]
print(len(head), re.findall(r'<link[^>]*>',head)[:5])
# find eli-container divs / articles
for a in ('Article 218','Article 219','Article 220','Article 221','Article 149','ANNEXE XVIII','ANNEXE III<','ANNEXE XV<','ANNEXE XVII<','ANNEXE II<','ANNEXE XIV<'):
    for m in re.finditer(re.escape(a),s):
        ctx=s[max(0,m.start()-160):m.start()+30].replace('\n',' ')
        if 'title' in ctx: print(a,m.start(),re.sub(r'\s+',' ',ctx)[-140:])
