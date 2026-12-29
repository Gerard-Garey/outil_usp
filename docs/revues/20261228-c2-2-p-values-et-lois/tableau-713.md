# Tableau avant / après — test des suites, pas de p Monte-Carlo avec des ex æquo à la médiane (issue #713)

## Ce qui change

Le test des suites écarte les années situées à la médiane. Quand deux années y sont à égalité, la p Monte-Carlo compare la série à des simulations qui comptent plus de signes qu'elle : elle n'est pas fiable. Elle n'est plus calculée dans ce cas, et la ligne en donne le motif. Cox-Stuart suit déjà cette règle.

**À savoir avant le visa**

- **Un verdict peut disparaître, même un ECHEC.** À π̂ variable, la p Monte-Carlo est la seule p retenue ; sans elle, la ligne passe à INFO. Ici : ALERTE → INFO à T = 8, ECHEC → INFO à T = 12.
- **À T = 8, le verdict perdu était infondé.** Avec deux années à la médiane, la plus petite p possible vaut 0,20 : le test ne peut rien rejeter au seuil de 0,10.
- **À partir de T = 9, le verdict perdu pouvait être fondé** : une ALERTE à T = 9 et 10 (plus petite p possible 0,057), un ECHEC à partir de T = 11 (0,016). Dans l'exemple à T = 12, la p obtenue en reproduisant l'égalité dans les simulations vaut 0,016 : l'ECHEC serait resté (mesure d'`actuary`, avis du 28/12/2026, non refaite ici).
- **À π̂ constant, un ECHEC par p exacte reste, mais il ne compte plus dans les p de famille et globale**, qui ne lisent que des p Monte-Carlo. Dans l'exemple à volumes constants, la p globale passe de 0,025 à 0,320 ; elle vaudrait environ 0,083 si la p exacte y entrait (même source).
- **σ_USP** : identique avant et après sur tous les cas. Les deux témoins à égalité loin de la médiane et les sept références sont identiques au bit.

« La plus petite p possible » est celle de la loi exacte du test, pour deux années à la médiane. La règle s'applique quand moins de 2 × partie entière de n/2 valeurs sont hors de la médiane, n étant le nombre d'années, ou de résidus de Mack pour le triangle.

## 1. Lignes changées (B = 999)

| Cas | Ligne | Valeurs hors de la médiane | Z | p Monte-Carlo | p exacte | p minimale (loi exacte) | p retenue | Type, verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| jeu du rapport (δ̂ intérieur) | Test des suites sur ratios bruts | 6 sur 8 | 1,82574 | 0,066 → — | — (inchangé) | 0,200 (inchangé) | 0,066 → — | test, ALERTE → diagnostic, INFO |
| T = 12, volumes variables (δ̂ = 0,845) | Test des suites sur ratios bruts | 10 sur 12 | 2,68328 | 0,006 → — | — (inchangé) | 0,016 (inchangé) | 0,006 → — | test, ECHEC → test, INFO |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | Test des suites (aleatoire des signes) | 6 sur 8 | 1,82574 | 0,062 → — | — (inchangé) | 0,200 (inchangé) | 0,062 → — | test, ALERTE → diagnostic, INFO |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | Test des suites sur ratios bruts | 6 sur 8 | 1,82574 | 0,060 → — | — (inchangé) | 0,200 (inchangé) | 0,060 → — | test, ALERTE → diagnostic, INFO |
| T = 12, volumes constants | Test des suites (aleatoire des signes) | 10 sur 12 | 2,68328 | 0,004 → — | 0,016 (inchangé) | 0,016 (inchangé) | 0,016 (inchangé) | test, ECHEC (inchangé) |
| T = 12, volumes constants | Test des suites sur ratios bruts | 10 sur 12 | 2,68328 | 0,004 → — | 0,016 (inchangé) | 0,016 (inchangé) | — (inchangé) | diagnostic, INFO (inchangé) |
| triangle, deux résidus égaux à la médiane | Test des suites sur les residus de Mack | 25 sur 27 | −0,196458 | 0,346 → — | — (inchangé) | 3,85e-07 (inchangé) | — (inchangé) | diagnostic, INFO (inchangé) |

- **jeu du rapport (δ̂ intérieur)**, ratios bruts : sans p Monte-Carlo, aucune p n'est disponible. La plus petite p possible (0,20) dépasse 0,10, le test est inopérant : ALERTE devient INFO.
- **T = 12, volumes variables (δ̂ = 0,845)**, ratios bruts : aucune p n'est disponible, l'ECHEC devient INFO. La plus petite p possible (0,016) est sous 0,05 : le test pouvait conclure. `audit` a mesuré la même perte sur un second jeu à T = 12 (δ̂ = 0,603 ; p de 0,002), non recalculé ici.
- **T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125)**, ratios bruts et résidus z : les deux années ont aussi le même volume, donc le même résidu, et les deux lignes perdent leur ALERTE. La ligne sur les résidus a encore une p approchée, affichée mais non retenue : elle devient un diagnostic.
- **T = 12, volumes constants**, résidus z : la p exacte (4/252) reste retenue, l'ECHEC est inchangé ; seule la p Monte-Carlo, non retenue, disparaît.
- **T = 12, volumes constants**, ratios bruts : diagnostic (règle R15) avant comme après ; la p Monte-Carlo, non retenue, disparaît.
- **triangle, deux résidus égaux à la médiane**, suites de Mack : diagnostic avant comme après, hors des p de famille ; la p Monte-Carlo, non retenue, disparaît.

Aucune autre ligne ne change, hors les p de famille de H4 et les p globales du paragraphe 3 (liste fermée du script).

## 2. σ_USP et étendue du changement

| Cas | σ_USP avant | σ_USP après | Paramètre final identique | Lignes de test changées | Verdicts changés | P de famille et p globale |
| --- | --- | --- | --- | --- | --- | --- |
| jeu du rapport (δ̂ intérieur) | 0,1101683451 | 0,1101683451 | oui | 3 sur 54 | 1 | changées |
| T = 12, volumes variables (δ̂ = 0,845) | 0,1290072473 | 0,1290072473 | oui | 3 sur 54 | 1 | changées |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | 0,1093409301 | 0,1093409301 | oui | 4 sur 54 | 2 | changées |
| T = 12, volumes constants | 0,1307720731 | 0,1307720731 | oui | 4 sur 54 | 0 | changées |
| triangle, deux résidus égaux à la médiane | 0,04961693345 | 0,04961693345 | oui | 1 sur 25 | 0 | inchangées |
| égalité loin de la médiane (δ̂ intérieur) | 0,1045128656 | 0,1045128656 | oui | 0 sur 54 | 0 | inchangées |
| triangle, deux résidus égaux loin de la médiane | 0,04948481099 | 0,04948481099 | oui | 0 sur 25 | 0 | inchangées |
| référence `premium` | 0,1114524114 | 0,1114524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve1` | 0,1073524114 | 0,1073524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve2` | 0,04977646129 | 0,04977646129 | oui | 0 sur 25 | 0 | inchangées |
| référence `premium_ii6` | 0,1483524114 | 0,1483524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `premium_net` | 0,1032524114 | 0,1032524114 | oui | 0 sur 54 | 0 | inchangées |
| référence `premium_interieur` | 0,08713086786 | 0,08713086786 | oui | 0 sur 54 | 0 | inchangées |
| référence `reserve2_trapeze` | 0,04757970671 | 0,04757970671 | oui | 0 sur 25 | 0 | inchangées |

## 3. P de famille et p globale

| Cas | Famille | p avant | p après | Tests avant | Tests après |
| --- | --- | --- | --- | --- | --- |
| jeu du rapport (δ̂ intérieur) | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,346 | 0,346 | 4 | 4 |
| jeu du rapport (δ̂ intérieur) | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,747 | 0,747 | 6 | 6 |
| jeu du rapport (δ̂ intérieur) | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,156 | 0,643 | 5 | 4 |
| jeu du rapport (δ̂ intérieur) | F. Stabilite, ruptures et points aberrants | 0,833 | 0,833 | 6 | 6 |
| jeu du rapport (δ̂ intérieur) | LC. Lecture conjointe de la batterie (toutes familles) | 0,508 | 0,759 | 22 | 21 |
| T = 12, volumes variables (δ̂ = 0,845) | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,240 | 0,240 | 5 | 5 |
| T = 12, volumes variables (δ̂ = 0,845) | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,575 | 0,575 | 6 | 6 |
| T = 12, volumes variables (δ̂ = 0,845) | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,016 | 0,201 | 5 | 4 |
| T = 12, volumes variables (δ̂ = 0,845) | F. Stabilite, ruptures et points aberrants | 0,816 | 0,816 | 6 | 6 |
| T = 12, volumes variables (δ̂ = 0,845) | LC. Lecture conjointe de la batterie (toutes familles) | 0,072 | 0,511 | 23 | 22 |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,338 | 0,338 | 4 | 4 |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,741 | 0,741 | 6 | 6 |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,141 | 0,560 | 5 | 3 |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | F. Stabilite, ruptures et points aberrants | 0,839 | 0,839 | 6 | 6 |
| T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125) | LC. Lecture conjointe de la batterie (toutes familles) | 0,476 | 0,756 | 22 | 20 |
| T = 12, volumes constants | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,080 | 0,080 | 2 | 2 |
| T = 12, volumes constants | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,679 | 0,679 | 6 | 6 |
| T = 12, volumes constants | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,009 | 0,147 | 3 | 2 |
| T = 12, volumes constants | F. Stabilite, ruptures et points aberrants | 0,800 | 0,800 | 3 | 3 |
| T = 12, volumes constants | LC. Lecture conjointe de la batterie (toutes familles) | 0,025 | 0,320 | 14 | 13 |
| triangle, deux résidus égaux à la médiane | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,080 | 0,080 | 5 | 5 |
| triangle, deux résidus égaux à la médiane | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,575 | 0,575 | 2 | 2 |
| triangle, deux résidus égaux à la médiane | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,008 | 0,008 | 4 | 4 |
| triangle, deux résidus égaux à la médiane | LC. Lecture conjointe de la batterie (toutes familles) | 0,023 | 0,023 | 12 | 12 |
| égalité loin de la médiane (δ̂ intérieur) | B. H1 - linearite / proportionnalite (annexe XVII B(2)(g)(i)) | 0,234 | 0,234 | 4 | 4 |
| égalité loin de la médiane (δ̂ intérieur) | D. H3 - lognormalite (annexe XVII B(2)(g)(iii)) | 0,823 | 0,823 | 6 | 6 |
| égalité loin de la médiane (δ̂ intérieur) | E. H4 - independance et validite du MV (annexe XVII B(2)(g)(iv)) | 0,560 | 0,560 | 5 | 5 |
| égalité loin de la médiane (δ̂ intérieur) | F. Stabilite, ruptures et points aberrants | 0,657 | 0,657 | 6 | 6 |
| égalité loin de la médiane (δ̂ intérieur) | LC. Lecture conjointe de la batterie (toutes familles) | 0,612 | 0,612 | 22 | 22 |
| triangle, deux résidus égaux loin de la médiane | M1. proportionnalite des cumules (annexe XVII D(2)(h)(iii)) | 0,116 | 0,116 | 5 | 5 |
| triangle, deux résidus égaux loin de la médiane | M2. variance proportionnelle au cumul (annexe XVII D(2)(h)(iv)) | 0,508 | 0,508 | 2 | 2 |
| triangle, deux résidus égaux loin de la médiane | M3. independance (annexe XVII D(2)(h)(i) et (ii)) | 0,023 | 0,023 | 4 | 4 |
| triangle, deux résidus égaux loin de la médiane | LC. Lecture conjointe de la batterie (toutes familles) | 0,066 | 0,066 | 12 | 12 |

Seules changent celles de H4 et les p globales des quatre premiers cas : une ligne en est sortie, ou deux pour le troisième.

## 4. Commentaires changés

**jeu du rapport (δ̂ intérieur)**, « Test des suites sur ratios bruts »

- avant : pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas et la p-value de Monte-Carlo, simulee sous le modele ajuste, en tient lieu. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable. ECHEC inatteignable : plus petite p-value Monte-Carlo atteignable sur ces replications >= alpha/2 = 0.05 (n1 = 3, n2 = 3)
- après : TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = 0.2000 (n1 = 3, n2 = 3), aucun verdict. Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane. pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable.

**T = 12, volumes variables (δ̂ = 0,845)**, « Test des suites sur ratios bruts »

- avant : pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas et la p-value de Monte-Carlo, simulee sous le modele ajuste, en tient lieu. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable.
- après : Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane, aucune p-value disponible sur ces donnees : aucun verdict. pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable.

**T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125)**, « Test des suites (aleatoire des signes) »

- avant : pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas et la p-value de Monte-Carlo, simulee sous le modele ajuste, en tient lieu. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes des residus standardises, contraire a l'independance. A lire avec "Autocorrelation d'ordre 1 (Durbin-Watson)" et la ligne homologue "Test des suites sur ratios bruts". ECHEC inatteignable : plus petite p-value Monte-Carlo atteignable sur ces replications >= alpha/2 = 0.05 (n1 = 3, n2 = 3)
- après : Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane, p non simulee (loi du champ loi) non retenue. pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes des residus standardises, contraire a l'independance. A lire avec "Autocorrelation d'ordre 1 (Durbin-Watson)" et la ligne homologue "Test des suites sur ratios bruts".

**T = 8, deux années de mêmes volume et ratio (δ̂ = 0,125)**, « Test des suites sur ratios bruts »

- avant : pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas et la p-value de Monte-Carlo, simulee sous le modele ajuste, en tient lieu. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable. ECHEC inatteignable : plus petite p-value Monte-Carlo atteignable sur ces replications >= alpha/2 = 0.05 (n1 = 3, n2 = 3)
- après : TEST INOPERANT au seuil alpha = 0.1 : p-value minimale atteignable = 0.2000 (n1 = 3, n2 = 3), aucun verdict. Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane. pi_t variable (delta < 1, volumes non constants) : les residus z ne sont pas echangeables ni les ratios r_t identiquement distribues, la loi exacte de la statistique ne s'applique donc pas. Un ECHEC ou une ALERTE signale un regroupement ou une alternance des signes du ratio S/P centre, lu sans passer par le modele ajuste. A lire avec la ligne homologue "Test des suites (aleatoire des signes)", dont la statistique differe en general a pi_t variable.

**T = 12, volumes constants**, « Test des suites sur ratios bruts »

- avant : CONTROLE SANS OBJET ICI : pi_t constant, statistique et p exacte identiques a celles de la ligne homologue sur residus standardises (doublon exact). Diagnostic (regle R15), sans verdict ni p-value retenue : la ligne "Test des suites (aleatoire des signes)" fait foi.
- après : Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane. CONTROLE SANS OBJET ICI : pi_t constant, statistique et p exacte identiques a celles de la ligne homologue sur residus standardises (doublon exact). Diagnostic (regle R15), sans verdict ni p-value retenue : la ligne "Test des suites (aleatoire des signes)" fait foi.

**triangle, deux résidus égaux à la médiane**, « Test des suites sur les residus de Mack »

- avant : Detecte un regroupement ou une alternance des signes des residus de Mack, pour information. Diagnostic par decision, sans verdict ni p-value retenue : la ligne "Autocorrelation des residus (Durbin-Watson)", memes residus dans le meme ordre, fait foi.
- après : Monte-Carlo indisponible : statistique observee non definie : ex aequo a la mediane. Detecte un regroupement ou une alternance des signes des residus de Mack, pour information. Diagnostic par decision, sans verdict ni p-value retenue : la ligne "Autocorrelation des residus (Durbin-Watson)", memes residus dans le meme ordre, fait foi.

## Contrôles

| Contrôle | Cas | Résultat |
| --- | --- | --- |
| cas à ex æquo à la médiane | 5 / 5 attendus | tenu |
| égalité loin de la médiane, objets identiques au bit | 2 / 2 attendus | tenu |
| références, objets identiques au bit | 7 / 7 attendus | tenu |
| Témoins des cas négatifs (entrées non altérées, aucun motif) | 5 | oui |
| Cas négatifs détectés (motifs rendus exactement égaux aux attendus) | 18 | oui |
| Motifs de jugement couverts par un cas négatif | 18 | oui |

| Altération | Motifs attendus | Détectée |
| --- | --- | --- |
| résultat d'avant pris pour celui d'après | valeur d'apres inattendue ; p de famille ou p globale inattendue ; motif d'absence de la p Monte-Carlo inattendu | oui |
| résultat d'après pris pour celui d'avant | valeur d'avant inattendue ; p de famille ou p globale inattendue | oui |
| σ_USP décalé de deux écarts machine | parametre final different ; changement hors de la liste fermee | oui |
| δ̂ au bord au lieu d'intérieur | changement hors de la liste fermee ; delta estime inattendu | oui |
| T = 12, volumes variables : ECHEC gardé | valeur d'apres inattendue | oui |
| T = 12, volumes variables : résultat d'avant pris pour celui d'après | valeur d'apres inattendue ; p de famille ou p globale inattendue ; motif d'absence de la p Monte-Carlo inattendu | oui |
| deux années identiques : ALERTE gardée sur les résidus | valeur d'apres inattendue | oui |
| p exacte attribuée à la ligne | valeur d'apres inattendue | oui |
| motif générique au lieu du motif de l'ex æquo | motif d'absence de la p Monte-Carlo inattendu | oui |
| verdict d'une autre ligne changé | changement hors de la liste fermee | oui |
| une simulation changée | simulations differentes ; changement hors de la liste fermee | oui |
| ligne attendue absente du calcul | ligne attendue absente ; motif d'absence de la p Monte-Carlo inattendu | oui |
| lignes de lecture conjointe retirées | p de famille ou p globale absente | oui |
| données sans ex æquo à la médiane | changement hors de la liste fermee ; effectifs de part et d'autre de la mediane inattendus ; aucun ex aequo a la mediane | oui |
| témoin dont l'égalité est à la médiane | objets differents ; effectifs de part et d'autre de la mediane inattendus ; egalite a la mediane | oui |
| témoin sans égalité | objets differents ; egalite absente | oui |
| deux résultats NULL | avant sans sigma_USP ; apres sans sigma_USP | oui |
| objets réduits à leur paramètre final | resultat presque vide | oui |

## Provenance

| Grandeur | Valeur |
| --- | --- |
| Date | 2026-12-28 |
| Commande | `LC_ALL=C.UTF-8 Rscript tests/tableau_p_values_et_lois.R --issue 713 --sortie docs/revues/20261228-c2-2-p-values-et-lois/tableau-713.md --remplacer` (racine du dépôt) |
| Moteur avant | `R/engine.R` de `5ecc3cb4b93ff8331a7139111becfee33fb3a508` (`git show`), md5 `02e2ce09e28691a7ab8b0787c1ce5695` |
| Moteur après | `R/engine.R` de l'arbre de travail, md5 `15794301c584db13f8d3a7d2b81ef8df` (le relevé ne vaut que pour ce fichier) |
| Autres fichiers (arbre de travail) | `R/charger_moteur.R` md5 `5ed6226c768d5ad781ea03a7306ccc11` ; `tests/outils_tests.R` md5 `4b530d6e711bd308978d2f010c8061b0` ; `tests/tableau_p_values_et_lois.R` md5 `1bfd009a4e2d3317096278d7e8969621` |
| HEAD à l'exécution | `5ecc3cb4b93ff8331a7139111becfee33fb3a508 (arbre de travail modifié)` |
| R, plateforme | R version 4.3.3 (2024-02-29) ; Ubuntu 24.04.5 LTS ; BLAS : /usr/lib/x86_64-linux-gnu/blas/libblas.so.3.12.0 |
| Paramètres | primes, segment II-1, données brutes ; triangles : réserve n° 2, segment II-1 ; références : appels de `CAS` ; B = 999 ; graine 20260831 ; alpha = 0,10 ; date de référence 2026-12-31 |
| Processus, durée | 4 ; 207 s |

CONTROLES OK
