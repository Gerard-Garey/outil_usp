# $1 nom, $2 fichier, $3 python expr, $4 test
rm -rf mu; cp -r depot mu; python3 - "$2" "$3" "$4" <<'P'
import sys
f='mu/'+sys.argv[1];s=open(f,encoding='utf8').read();a,b=sys.argv[2],sys.argv[3]
assert s.count(a)>=1,a; open(f,'w',encoding='utf8').write(s.replace(a,b,1))
P
echo "## $1"; (cd mu; timeout 560 Rscript tests/unitaires/$5 2>&1 | grep -aE "ECHEC|assertions :|Error" | cut -c1-230)
