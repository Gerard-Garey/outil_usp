# python3 -I crop769.py dossier : page 3 a 100 dpi, bandeaux des premiers badges, avant au-dessus d'apres ;
# contraste du fond imprime derriere le texte blanc du premier badge "OK".
import sys, glob
from PIL import Image
d = sys.argv[1]
def page(v, i):
    return Image.open(sorted(glob.glob(f"{d}/pg_{v}-*.png"))[i-1]).convert("RGB")
def lum(c):
    def f(x):
        x /= 255; return x/12.92 if x <= 0.03928 else ((x+0.055)/1.055)**2.4
    return 0.2126*f(c[0]) + 0.7152*f(c[1]) + 0.0722*f(c[2])
z = 100/72
box = tuple(int(v*z) for v in (195, 150, 245, 210))
cr = []
for v in ("avant", "apres"):
    im = page(v, 3).crop(box); cr.append(im)
    cols = sorted(im.getcolors(1<<20), reverse=True)
    fonces = [(n, c) for n, c in cols if c != (255,255,255)][:3]
    print(v, "couleurs non blanches dominantes :", fonces)
    c = fonces[0][1]; print(v, "contraste sur blanc de la couleur dominante : %.2f" % (1.05/(lum(c)+0.05)))
w, h = cr[0].size
out = Image.new("RGB", (w*2+10, h), (0,0,0)); out.paste(cr[0], (0,0)); out.paste(cr[1], (w+10,0))
out.resize((out.width*6, h*6), Image.NEAREST).save(f"{d}/badges_avant_apres.png")
