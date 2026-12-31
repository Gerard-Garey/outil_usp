**Relecture indépendante des textes de #732 : une reprise nécessaire, le motif `zoo` / `xts`. Tous les autres textes sont validés.** Point à régler avec le visa : je n'ai trouvé aucune décision du mainteneur sur le refus des séries `zoo` / `xts`, qui fait 5 des 14 σ_USP devenus refus.

Essais faits sur `wt-732` (`6cb4a9af`, `R/engine.R` md5 `9163fff5…`) et sur le moteur de `5bdf406c`. J'ai utilisé les vrais paquets `zoo`, `xts` et `bit64` de `audit-732/lib`, le jeu `donnees_ln.csv`, le segment 1 et B = 99, un processus à la fois. Aucun fichier du dépôt n'est modifié.

## 1. Motifs

| Motif | Verdict | Essai |
|---|---|---|
| Périodes différentes | validé | Exercices communs (`window`, `ts.intersect` ou vecteurs) : 0,1011658 dans les trois cas. Réserve n° 1 redatée : 0,1073524, la valeur juste. |
| Fréquence | validé | `aggregate()` de primes mensuelles : 0,1114524, juste. Série mensuelle laissée telle quelle : refus. |
| Ordre déclaré contraire | validé | Avec T = 5, les deux remèdes donnent 0,1196520, la valeur juste. |
| Matrice à plusieurs colonnes | validé | Vrai aussi pour une `ts` à deux colonnes. |
| `integer64` | validé | Avec `bit64` chargé, σ_USP est celui des doubles. Le second remède (`as.double()`, `bit64` chargé) est juste pour une série. Il retire les dimensions d'un triangle en matrice : je m'attends à un refus, non à un chiffre faux (non exécuté). |
| **`zoo` / `xts`** | **à reprendre** | Voir ci-dessous. |

### Motif `zoo` / `xts` : le remède redonne un σ_USP faux sans signal
Le motif dit : « Fournir une serie ts annuelle, ou un vecteur apres avoir verifie que… ». La vérification ne porte que sur le vecteur.

- **Dates perdues.** Deux `xts` datées de 2010-2017 et 2011-2018, converties par `as.ts()`, deviennent deux `ts` annuelles datées « 1 à 8 ». Le contrôle des périodes ne voit plus rien : **0,1114524 sans signal, au lieu de 0,1011658** sur les exercices communs. `ts()` a le même effet sur une `zoo` ou une `xts`. En revanche, `as.ts()` d'une `zoo` datée par années garde les dates, et le moteur refuse.
- **Ordre inverse.** Une `zoo` est toujours chronologique. Avec `plus_recent_en_dernier = FALSE` et T = 5, l'utilisateur qui suit le motif et fournit des vecteurs obtient **0,0888170 sans signal, au lieu de 0,1196520**. C'est le défaut que le choix 3 refuse pour les `ts`.

**Texte de remplacement** (`.engine_defauts_forme()`, vers l. 13302) :
```r
motifs <- c(motifs, sprintf(paste("Serie de classe %s (%s) : l'outil ne lit pas ses dates. Verifier d'abord",
                                  "que chaque serie porte une seule valeur par exercice et que x_t et y_t",
                                  "de meme rang portent sur le meme exercice. Fournir ensuite deux vecteurs",
                                  "ranges du plus ancien au plus recent, sans plus_recent_en_dernier = FALSE,",
                                  "ou deux series ts annuelles datees de ces exercices (as.ts() peut perdre",
                                  "les dates)."),
                            class(series[[nm]])[1L], nm))
```
- **À aligner** : `Z_DE` dans `tests/unitaires/test_series_ts.R` (l. 143). `tests/tableau_series_ts.R` ne cite que le début du motif, inchangé.
- **Tableau à refaire**, car le md5 du moteur change. Seules les 8 lignes `zoo` / `xts` de la section 4 et la provenance doivent bouger ; aucune ligne de résultat.

## 2. Introduction du tableau : validée
- **Les décomptes sont exacts** : 14 σ_USP devenus refus, 7 refus devenus σ_USP, 3 cas où des verdicts changent.
- **Les σ_USP justes devenus refus sont bien annoncés** : deux couples datés autrement, ordre inverse sans T, `zoo` / `xts` de mêmes dates. Pour les trois premiers, le script contrôle σ_USP et les verdicts.
- **« dont le paquet n'est pas chargé » est exact.** Paquet chargé, l'ancien moteur ne rendait aucun σ_USP : 12 essais, une ou deux séries, tous en refus ou en erreur R.
- **« ou après calcul » à propos de la seule fréquence 12 est exact.** Des `ts` décalées d'un an, sans T, restaient refusées même après calcul des valeurs.

## 3. Notes des sections 2 et 3 : validées
- **Section 2** : l'explication des p conjointes concorde avec les lignes du tableau (3 → 4 tests, 16 → 17).
- **Section 3** : j'ai remesuré les chiffres relevés à la main avec le vrai `bit64`. 14 verdicts sont retrouvés sans T et 12 avec T = 5 ; les p conjointes sont absentes avant et rendues après.
- **ALERTE et ECHEC** ne sont pas des dégradations : ce sont les verdicts que les mêmes montants, en doubles, recevaient déjà. Sans T, Pitman passe à ALERTE et Breusch-Pagan à ECHEC. Avec T = 5 et le vrai paquet, Pitman passe à ECHEC.
- **Facultatif** : les deux lignes « Largeur relative de l'IC bootstrap » figurent parmi les « lignes changées » avec « (inchangé) » partout, sans doute pour un écart au-delà des 4 chiffres affichés. Une phrase l'éclairerait ; ce n'est pas une erreur.

## 4. Convertir `integer64` en doubles : légitime
- La conversion est exacte jusqu'à 2^53 (environ 9 × 10^15). Au-delà, c'est l'arrondi au double le plus proche, comme pour toute saisie numérique.
- σ_USP est identique au bit avant et après sur les montants du tableau. Il est égal à 10 chiffres sur de petits entiers, avec T = 5, en réserve n° 1, une seule série convertie, ou en ordre inverse.
- L'ancien traitement était le mauvais : l'arithmétique entière faussait des statistiques et masquait des verdicts.

## Retour

- **Statut** : `revue requise`. Relecture complète ; une décision du mainteneur manque.
- **Résultat** : motif `zoo` / `xts` **à reprendre** ; cinq autres motifs, introduction, notes et conversion `integer64` **validés**.
- **Preuves**
  - *Vérifié* : les mesures ci-dessus. Scripts `c.R`, `d.R`, `e.R` et `f.R` dans `/tmp/claude-0/s/524208687384/scratchpad/relec732b/`.
  - *Hypothèse* : la cause des deux lignes « Largeur relative ».
  - *Non vérifié* : mon texte n'a pas été posé dans le code ; batterie et tests de #732 non lancés ; annexe XVII non relue, la citation du motif « fréquence » restant celle de `regulatory`.
- **Texte dicté par moi** : le motif `zoo` / `xts`. Une autre consultation doit le relire en place.
- **Informations manquantes** : aucune.
- **Décisions non résolues (mainteneur)**
  1. **Refus des séries `zoo` / `xts`.** Les lignes E-31/12 couvrent les périodes et la fréquence des `ts`, les matrices et l'ordre. Rien dans la feuille de route, le handoff ni l'ADR 0023 ne porte sur `zoo` / `xts`, alors que l'audit (`audit-3-issue-732.md`, M2) demandait de poser la question. Je recommande de refuser, comme l'audit : l'outil ne peut pas contrôler ces dates. La demande de visa doit nommer ce choix.
  2. **Numéro de version.** « Garder 4.1.0 » a pour portée « ce cas seul » (périodes différentes). À confirmer pour `zoo` / `xts` dans la même question.
- **Critères déclenchés** (`routage.md`, § 4) : changement de résultat, déjà porté au visa.
- **Constats hors périmètre** : aucun.
- **Prochaine action** : poser la question `zoo` / `xts` au mainteneur ; faire poser le motif et aligner `Z_DE` ; faire relire ce seul motif ; refaire le tableau, puis demander le visa.
