cd /tmp/claude-0/s/250433500012/scratchpad/veille/legi
B=https://echanges.dila.gouv.fr/OPENDATA/LEGI
echo "debut increments $(date -u +%FT%T)"
for f in $(grep -o 'href="LEGI_[^"]*tar.gz"' ../pages/legilist.html | cut -d'"' -f2 | sort -u); do
 c=$(curl -sS --retry 2 -o $f -w '%{http_code}' $B/$f); gzip -t $f && echo "$f $c $(stat -c %s $f) $(md5sum $f|cut -c1-32)"; done
echo "fin increments $(date -u +%FT%T)"
F=$(grep -o 'href="Freemium[^"]*tar.gz"' ../pages/legilist.html | cut -d'"' -f2)
c=$(curl -sS --retry 2 -o $F -w '%{http_code}' $B/$F); echo "$F $c $(stat -c %s $F)"; md5sum $F
echo "fin stock $(date -u +%FT%T)"
