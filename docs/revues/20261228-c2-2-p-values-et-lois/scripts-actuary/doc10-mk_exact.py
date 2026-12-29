# Loi exacte de S, comptage entier independant (recurrence K(n,k)=K(n,k-1)+K(n-1,k)-K(n-1,k-n)) 
from fractions import Fraction
import itertools, math
def K(n):
    a=[1]
    for m in range(2,n+1):
        M=m*(m-1)//2; b=[0]*(M+1)
        for k in range(M+1):
            b[k]=(b[k-1] if k else 0)+(a[k] if k<len(a) else 0)-(a[k-m] if 0<=k-m<len(a) else 0)
        a=b
    return a
# controle par enumeration n=6,7
for n in (6,7):
    c=[0]*(n*(n-1)//2+1)
    for p in itertools.permutations(range(n)):
        c[sum(p[i]>p[j] for i in range(n) for j in range(i+1,n))]+=1
    assert c==K(n)
import sys
print("n,S,p")
for n in (8,12,13,14,15,17,20,25,30,37,40,48,49):
    a=K(n); assert sum(a)==math.factorial(n); N=n*(n-1)//2
    for S in range(N%2,N+1,2):
        inv_lo=(N-S)//2
        t=sum(a[:inv_lo+1]); p=Fraction(2*t if S>0 else math.factorial(n),math.factorial(n))
        p=min(p,Fraction(1))
        print(f"{n},{S},{float(p)!r}")
