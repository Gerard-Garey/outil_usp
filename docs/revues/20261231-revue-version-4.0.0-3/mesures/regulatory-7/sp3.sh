q(){ t=$(date -u +%H:%M:%S); r=$(curl -sS --max-time 100 -w '\nHTTP %{http_code}' -H 'Accept: text/csv' --data-urlencode "query=PREFIX cdm:<http://publications.europa.eu/ontology/cdm#> PREFIX xsd:<http://www.w3.org/2001/XMLSchema#> $2" https://publications.europa.eu/webapi/rdf/sparql 2>&1); echo "## $1 $t"; echo "$r"|tr -d '\r'; sleep 2; }
for a in 32015R0035 32009L0138 32015R0498 32015R2013 32016R0467 32016R2283 32017R0669 32017R1542 32018R1221 32019R0981 32019R1865 32020R0442 32020R0988 32021R0526 32021R1256 32024R2765 32026R0269; do
R=$(for i in $(seq -w 1 20); do printf "'%sR(%s)'^^xsd:string " $a $i; done)
q "rectif exact $a" "SELECT DISTINCT ?c ?d WHERE {VALUES ?c {$R} ?a cdm:resource_legal_id_celex ?c. OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?c"; done
for a in 32015R0498 32015R2013; do
q "toute relation entrante $a" "SELECT DISTINCT ?p ?c WHERE {?t cdm:resource_legal_id_celex '$a'^^xsd:string. ?a ?p ?t. OPTIONAL{?a cdm:resource_legal_id_celex ?c} FILTER(CONTAINS(str(?p),'cdm#'))} ORDER BY ?p LIMIT 60"; done
q "base juridique directive, recents" "SELECT DISTINCT ?c ?d WHERE {?t cdm:resource_legal_id_celex '32009L0138'^^xsd:string. ?a cdm:resource_legal_based_on_resource_legal ?t; cdm:resource_legal_id_celex ?c; cdm:work_date_document ?d. FILTER(?d >= '2026-03-01'^^xsd:date)} ORDER BY ?d"
