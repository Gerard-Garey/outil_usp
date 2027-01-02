source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/c")
for (f in sort(list.files(pattern="csv$"))) serie(f, calcul=FALSE)
