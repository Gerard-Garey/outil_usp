q(){ for i in 1 2 3; do t=$(date -u +%H:%M:%S); r=$(curl -sS --max-time 100 -w '\nHTTP %{http_code}' -H 'Accept: text/csv' --data-urlencode "query=PREFIX cdm:<http://publications.europa.eu/ontology/cdm#> PREFIX xsd:<http://www.w3.org/2001/XMLSchema#> $2" https://publications.europa.eu/webapi/rdf/sparql 2>&1); echo "## $1 $t"; echo "$r"|tr -d '\r'; case "$r" in *"HTTP 200") break;; esac; sleep 5; done; }
X(){ echo "VALUES ?x {'$1'^^xsd:string}"; }
A="32009L0138 32015R0035 32015R0498 32015R2013 32016R0467 32016R2283 32017R0669 32017R1542 32018R1221 32019R0981 32019R1865 32020R0442 32020R0988 32021R0526 32021R1256 32024R2765 32026R0269 32025L0002"
V=$(for a in $A; do printf "'%s'^^xsd:string " $a; done)
q "force+entree" "SELECT DISTINCT ?x ?f ?e ?v WHERE {VALUES ?x {$V} ?t cdm:resource_legal_id_celex ?x. OPTIONAL{?t cdm:resource_legal_in-force ?f} OPTIONAL{?t cdm:resource_legal_date_entry-into-force ?e} OPTIONAL{?t cdm:resource_legal_date_end-of-validity ?v}}"
q "amende tous" "SELECT DISTINCT ?x ?c ?d WHERE {VALUES ?x {$V} ?t cdm:resource_legal_id_celex ?x. ?a cdm:resource_legal_amends_resource_legal ?t; cdm:resource_legal_id_celex ?c. OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?x ?d"
q "consolidations" "SELECT DISTINCT ?x ?c WHERE {VALUES ?x {$V} ?t cdm:resource_legal_id_celex ?x. ?a cdm:act_consolidated_consolidates_resource_legal ?t; cdm:resource_legal_id_celex ?c.} ORDER BY ?x ?c"
q "corrige (lien)" "SELECT DISTINCT ?x ?c ?d WHERE {VALUES ?x {$V} ?t cdm:resource_legal_id_celex ?x. ?a cdm:resource_legal_corrects_resource_legal ?t; cdm:resource_legal_id_celex ?c. OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?x ?c"
# rectificatifs par CELEX exact, R(01)..R(20)
R=$(for a in $A; do for i in $(seq -w 1 20); do printf "'%sR(%s)'^^xsd:string " $a $i; done; done)
q "rectificatifs par celex exact" "SELECT DISTINCT ?c ?d WHERE {VALUES ?c {$R} ?a cdm:resource_legal_id_celex ?c. OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?c"
