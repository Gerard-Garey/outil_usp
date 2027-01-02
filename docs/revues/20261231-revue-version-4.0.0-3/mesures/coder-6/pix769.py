# python3 -I pix769.py prefixe : compte, sur toutes les pages rendues, les pixels des couleurs des badges
import sys, glob
from PIL import Image
cibles = {"OK #1E8449": (30,132,73), "ALERTE #B9770E": (185,119,14), "ECHEC #922B21": (146,43,33),
          "INFO #5D6D7E": (93,109,126), "gris 171": (171,171,171)}
def proche(a, b): return all(abs(x-y) <= 3 for x, y in zip(a, b))
tot = {k: 0 for k in cibles}; pages = sorted(glob.glob(sys.argv[1] + "*.png"))
for f in pages:
    for n, c in Image.open(f).convert("RGB").getcolors(1 << 24):
        for k, v in cibles.items():
            if proche(c, v): tot[k] += n
print(len(pages), "pages ;", tot)
