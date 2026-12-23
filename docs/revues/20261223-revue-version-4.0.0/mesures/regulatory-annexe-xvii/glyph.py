import subprocess
# binarise and dump via convert to PGM, no external libs
raw=subprocess.run(['convert','D13.jpg','-colorspace','gray','-depth','8','pgm:-'],capture_output=True).stdout
import re
m=re.match(rb'P5\s+(\d+)\s+(\d+)\s+(\d+)\s',raw); w,h=int(m[1]),int(m[2]); d=raw[m.end():]
px=lambda x,y: d[y*w+x]<128
def comps(x0,x1,y0,y1,gap=1):
    cols=[any(px(x,y) for y in range(y0,y1)) for x in range(x0,x1)]
    out=[];s=None
    for k,c in enumerate(cols+[False]):
        if c and s is None: s=k
        if not c and s is not None:
            ys=[y for y in range(y0,y1) for x in range(x0+s,x0+k) if px(x,y)]
            out.append((x0+s,x0+k-1,min(ys),max(ys)));s=None
    return out
print(w,h)
print('borne superieure :',comps(300,392,20,56))
print('denominateur I-j-1 :',comps(120,300,100,160))
print('C(i,j) :',comps(415,480,80,130))
print('i=0 :',comps(300,392,125,160))
for y in range(22,56): print(''.join('#' if px(x,y) else '.' for x in range(306,392)))
