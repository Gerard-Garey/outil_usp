q(){ echo "## $1 $(date -u +%H:%M:%S)"; curl -sS --max-time 120 -A "Mozilla/5.0" -w '\nHTTP %{http_code}\n' -H 'Accept: text/csv' --data-urlencode "query=PREFIX cdm:<http://publications.europa.eu/ontology/cdm#> PREFIX xsd:<http://www.w3.org/2001/XMLSchema#> $2" https://publications.europa.eu/webapi/rdf/sparql; }
for c in 32015R0035 32009L0138 32015R0498 32015R2013 32026R0269; do
q "amende $c" "SELECT DISTINCT ?c ?d WHERE {?t cdm:resource_legal_id_celex ?x. FILTER(str(?x)='$c') ?a cdm:resource_legal_amends_resource_legal ?t; cdm:resource_legal_id_celex ?c. OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?d"
q "celex prefixe rectif $c" "SELECT DISTINCT ?c ?d WHERE {?a cdm:resource_legal_id_celex ?c. FILTER(STRSTARTS(str(?c),'${c}R(')) OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?c"
k=0${c:1}
q "consolid $k" "SELECT DISTINCT ?c WHERE {?a cdm:resource_legal_id_celex ?c. FILTER(STRSTARTS(str(?c),'$k'))} ORDER BY ?c"
q "force $c" "SELECT DISTINCT ?f ?e ?v WHERE {?t cdm:resource_legal_id_celex ?x. FILTER(str(?x)='$c') OPTIONAL{?t cdm:resource_legal_in-force ?f} OPTIONAL{?t cdm:resource_legal_date_entry-into-force ?e} OPTIONAL{?t cdm:resource_legal_date_end-of-validity ?v}}"
done
for c in 32016R0467 32016R2283 32017R0669 32017R1542 32018R1221 32019R0981 32019R1865 32020R0442 32020R0988 32021R0526 32021R1256 32024R2765; do
q "rectif $c" "SELECT DISTINCT ?c ?d WHERE {?a cdm:resource_legal_id_celex ?c. FILTER(STRSTARTS(str(?c),'${c}R(')) OPTIONAL{?a cdm:work_date_document ?d}} ORDER BY ?c"; done
