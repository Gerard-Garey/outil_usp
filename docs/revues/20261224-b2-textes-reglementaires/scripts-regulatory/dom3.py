import sys; sys.argv=[sys.argv[0],sys.argv[1]]; exec(open(sys.argv[1]+'/dom2.py').read())
import collections
rat=collections.Counter(); mx=0
P='art (19|116|117|147|148|149|209|210|211|218|219|220|338|356)|ann (I|II|XIV|XVII|XVIII)(/.*)?'
for k in A:
    if re.fullmatch(P,k):
        f=lambda l:[v[:3] if v[0]=='IMG' else v for v in l]
        x,y=f(A[k]),f(B[k]); 
        if x!=y: print(k[:60],'DIFF'); 
        if x!=y and '/D' in k or 'F. T' in k: [print('   ',l) for l in difflib.unified_diff(list(map(str,x)),list(map(str,y)),lineterm='',n=3)]
        if 'XVII/' in k or k=='art 149':
          for u,v in zip([z for z in A[k] if z[0]=='IMG'],[z for z in B[k] if z[0]=='IMG']):
            r=(round(int(u[3])/int(v[3]),2)); rat['1' if u==v else 'redim']+=1
            a1=int(u[3])/int(u[4]);a2=int(v[3])/int(v[4]); mx=max(mx,abs(a1/a2-1))
print(rat,mx)
sp=[ (n,sorted({v[2] for v in s if v[0]=='<' and v[1]=='span'})) for n,s in((k,A[k]) for k in A if k.startswith('ann XVII/'))]
print(sp)
