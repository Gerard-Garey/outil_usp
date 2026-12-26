*Rédigé par l'agent `actuary` (IA), seconde revue de version 4.0.0, étape 7, questions de fond posées par l'audit du code, le 26/12/2026. Lecture seule : aucune écriture dans le dépôt, aucune issue ni commentaire.*

# Avis d'`actuary` sur les questions de l'audit complet du code

Moteur lu et exécuté : tête `27a4e275`. Marques : **[V]** vérifié par moi (commande exécutée ou source lue), **[A]** repris d'`audit`, **[H]** hypothèse, **[NV]** non vérifié. Scripts et sorties : `/tmp/claude-0/s/343136038069/scratchpad/act6/r/`.

## 1. Résumé

**Aucune des corrections conseillées ne change σ_USP sur des données lues correctement, ni une valeur des sept références, sauf N3-2.** N1-1 et N4-2 corrigent, eux, un σ_USP faux tiré d'un fichier mal lu.

| Constat | Avis | Change un résultat ? | Avant la remise ? | Qui vise |
|---|---|---|---|---|
| **N2-1 = N5-1** | corriger : tolérance commune à 1e-12, **une seule fonction pour les deux comptages** | oui : p et verdict possibles en réserve n° 2 ; rien à T = 8 en lognormal | **oui** | `actuary` (p), **mainteneur** (verdict) |
| **N2-2** | corriger : statistique Monte-Carlo **non définie**, comme Cox-Stuart | oui : une `ALERTE` infondée devient un diagnostic | **oui** | `actuary`, **mainteneur** |
| **N4-2** | refuser, avec une règle modifiée : **pas constant strictement positif**, entier ou non | oui : fichiers lus à tort deviennent refusés | **oui** | **mainteneur** |
| Q-3 (rapport 4), transposé | pas de détection fiable ; phrase au document et à l'aide, avertissement si les en-têtes sont des millésimes | non | oui (texte) | — |
| **N4-5** | admettre `&#9;` et `&#10;` seulement | oui : refus devenu lecture | souhaitable | **mainteneur** (ADR 0020) |
| **N5-2, N5-3** | texte corrigé, cellule de nouveau nommée | texte seul | **oui** | **mainteneur** (renverse #514 sur ce point) |
| Q-1 (rapport 5), paire à deux facteurs | **source relue : Mack garde cette paire.** Garder le code, déclarer l'écart | non | **oui** (texte) | mainteneur, pour information |
| N3-1 | LR rendu nul dans la bande des volumes constants, texte neutre ailleurs | `stat` et p asymptotique d'un diagnostic, cas rare | oui, si la branche touche déjà ce code | `actuary` : accordé sur le principe |
| N3-2 | ajouter δ = 0 et δ = 1 aux candidats, au prochain commit qui touche les références | valeurs que rien n'affiche | non ; une phrase au document | `actuary` |
| N3-3 | **étendre la loi exacte à T ≤ 49** ; à défaut, texte « T > 12 » | oui : p et verdict à T ≥ 13 et π̂ constant ; rien à T = 8 | non (texte oui) | **mainteneur** |
| N3-4, N3-6 | corriger les textes | non | oui | — |
| N1-1, N1-2 | solution 1 de l'audit pour les deux | N1-1 : σ_USP d'un fichier mal lu ; N1-2 : aucun nombre | N1-1 oui ; N1-2 souhaitable | N1-1 : mainteneur |
| I-7 | une phrase sous les onglets H2 et H3 | non | oui | — |
| Amplitude des volumes | « peut signaler » | texte, cinq références à patcher | au prochain commit qui les touche | — |
| **m-12 et Q-4 (rapport 5b)** | **oui, étendre au 8×6** ; « rien de tel » est à retirer | non | oui (texte) | — |

**Calibration #677** : la règle écrite au § 5.2 de sa spécification demande une **relance complète** dès que le bootstrap, une statistique ou `engine_p_famille()` est touché. N2-1 et N2-2 le font. Je conseille **une seule relance, au gel**, après toutes les corrections : 2 h 41 mesurées à quatre processus, résultat attendu 0 différence. Le § 2.4 donne la preuve qui permettrait d'y renoncer si le mainteneur le voulait.

## 2. N2-1 et N5-1 : égalités perdues au dernier bit

### 2.1 Fait [V]

`b1.R`, moteur livré contre moteur corrigé en mémoire :

| Cas | p actuelle | p corrigée | Verdict | σ_USP |
|---|---|---|---|---|
| coin 7 × 7, graine 12 | 0,042 | 0,050 | `ECHEC` → `ALERTE` | identique |
| coin 7 × 7, graine par défaut | 0,046 | 0,048 | inchangé | identique |
| 6 × 6 et 8 × 8, graine par défaut | — | inchangées | inchangé | identique |

Une seule ligne change à chaque fois (corrélation entre années de développement) ; les p de famille et la p globale, non.

### 2.2 Nature du défaut

- C'est une **approximation numérique** fautive, ni une erreur Monte-Carlo (fonction de B) ni une erreur d'approximation à T = 8.
- La p du document compte S* ≥ S_obs, égalité comprise. Cette égalité garantit que la p Monte-Carlo ne descend pas sous la valeur prévue ; en perdre une partie va toujours vers trop de sévérité.
- **Incohérence interne [V]** : le test de Pitman compte déjà ses égalités à 1e-12 (`usp_permutation_pente()`, `r >= r0 - TOL_EX_AEQUO`), et `engine_p_mc()` compte ainsi les extrémités du support. Seul le comptage principal est exact au bit.

### 2.3 Solution recommandée

**Solution 1 de l'audit, avec une précision.** Le contrat écrit en tête de `.engine_minp_rangs()` veut que `num_obs / N` soit la p d'`engine_p_mc()` au bit près. Deux règles de tolérance différentes (seuil décalé d'un côté, aplatissement de l'autre) ne le garantissent plus par construction. Il faut donc **le même geste aux deux endroits** : aplatir `c(obs, simulations finies)` par `engine_aplatir_ex_aequo()` (déjà présent, tolérance 1e-12, plancher 1), puis compter comme aujourd'hui.

- **Effet essayé sur les sept références [V]** (`z1.R`, à partir de leurs `stats_boot`) : 0 p changée sur les 32 statistiques de chaque cas lognormal et les 13 de chaque cas Merz-Wüthrich ; rangs et p du minimum identiques.
- **Pas de fausse égalité** : sans ex aequo, la statistique de corrélation est une fraction. Pour des années jusqu'à 15, deux valeurs différentes sont écartées d'au moins 1e-7 environ (dénominateur commun), contre une tolérance de 1e-12. Pour une statistique continue, la probabilité qu'une simulation tombe à 1e-12 de l'observé est négligeable (ordre de 2e-4 sur l'ensemble des 4 000 jeux de #677).
- **Pourquoi pas le calcul en entiers** : il ne traite ni Kruskal-Wallis ni Smirnov, et laisse le comptage commun fragile pour la prochaine statistique discrète.
- **Pourquoi pas la limite déclarée** : un verdict faux au seuil par défaut, dans un dossier soumis à l'ACPR, ne se défend pas quand deux lignes de code suffisent.

**Tests** : graine 12 sur le coin 7 × 7 (0,050, `ALERTE`) ; Smirnov à T = 11 ; `num_obs / N` égal à la p sur un cas à égalités perturbées ; assertion C2 de `test_plancher_mc.R` réécrite (0,021 et non 0,001 : elle fige le défaut).

**Document** (l. 6730, après la formule) : « Deux valeurs égales à $10^{-12}$ près (relatif au-dessus de 1, absolu en dessous) comptent comme égales : sans cette tolérance, l'arrondi ferait perdre une partie des égalités d'une statistique discrète. »

### 2.4 Effet sur les mesures publiées

**Lognormal, T = 8 : aucun, démontré [V].** J'ai énuméré les 40 320 ordres possibles et relevé toutes les valeurs flottantes que rend le moteur (`a1.R`) :

| Statistique, T = 8 | Valeurs distinctes | Plus petit écart |
|---|---|---|
| Suites | 7 | 0,76 |
| Mann-Kendall | 29 | 0,12 |
| Spearman (temps ; volume, deux jeux de volumes) | 85 | 2 |
| Cox-Stuart | 3 | 1 |
| Bartels | 147 | 0,024 |
| Smirnov (4 contre 4) | 4 | 0,25 |

Aucun doublon à l'arrondi, donc aucune égalité perdue. Smirnov en a à T = 9, 11 et 15 (5, 14 et 23 paires), aucun de T = 12 à 14 ni à 16 : cela confirme l'audit.

**Merz-Wüthrich : les niveaux publiés de la corrélation bougent un peu.** À 8 × 8, une p perd en moyenne 0,0015, au plus 0,014 **[A]**. Une statistique idéale (permutations indépendantes) a en moyenne 2,2 égalités sur 999 **[V]**. Le taux de rejet baisserait donc d'environ 0,0015, contre une erreur type de 0,0067 à 2 000 triangles. Borne grossière, si toutes les p situées à moins de 0,0145 sous le seuil basculaient : 30 sur 2 000 à 0,10 et 26 à 0,05 (loi N, `brut.py`). Je conseille de **ne pas remesurer** et d'écrire, à la fiche `mw:m3cor` et à `sec:calib-mc-mw` : « Niveaux et puissances mesurés avant que les égalités soient comptées à la tolérance ; baisse attendue du taux de l'ordre de 0,002 à 8 × 8, sous l'erreur de simulation, non remesurée. »

**Calibration #677.** Règle applicable : relance complète. Au vu de l'énumération, elle devrait rendre 0 différence. Le mainteneur peut lui substituer l'énumération (à garder en test unitaire) et le rejeu de 50 réplications ; je préfère la relance, parce que CV-19 visait une preuve **sur le moteur livré**, et qu'elle ne coûte qu'une fois.

### 2.5 Visa

Principe : **accordé** pour le changement de p. Il devient définitif sur le tableau avant / après du commit. Le **visa exprès du mainteneur** est requis avant tout commit de code, puisqu'un verdict change (`CLAUDE.md`, « Approbation des changements de résultats »).

## 3. N2-2 : suites sur ratios bruts, deux ratios médians égaux

**Fait [V]** (`c1.R`). Jeu de l'audit : δ̂ = 0,167, p = 0,066, `ALERTE`. L'égalité aux rangs 4 et 5 laisse 3 et 3 années au lieu de 4 et 4 ; une égalité ailleurs ne change rien. 40 000 tirages, comparaison à une loi simulée sans erreur de B :

| Rejets au seuil 0,10 | Volumes de l'audit | Jeu à δ̂ intérieur |
|---|---|---|
| moteur actuel, avec l'égalité | 0,198 | 0,199 |
| égalité reproduite dans les simulations | 0 | 0 |
| sans égalité | 0,056 | 0,057 |
| plus petite p possible, égalité reproduite | 0,195 | 0,196 |

Constat de simulation sous deux modèles ajustés, sans portée générale. La loi combinatoire, exacte à π̂ constant seulement, donne 0,20 : même ordre.

**Avis : statistique non définie (solution 1).**
- À T = 8, reproduire l'égalité donnerait un test qui **ne peut jamais rejeter** au seuil 0,10. On écrirait un code plus lourd pour le même silence.
- Le moteur et le document appliquent déjà cette règle à Cox-Stuart, pour la même raison.
- À T plus grand, une ligne perd son verdict dans un cas rare. C'est une information de moins, jamais une fausse alerte.

**Condition** à poser dans le catalogue : `n1 + n2 < 2 * floor(T / 2)`, pour `Runs` et `Runsr` ; elle ne dépend que des effectifs, donc une égalité loin de la médiane garde sa p. Motif : `statistique observee non definie : ex aequo a la mediane`. La p exacte à π̂ constant reste attribuée. Pour la ligne des suites de Merz-Wüthrich, même garde : une égalité y est improbable, mais la cause est identique.

**p minimale à lire** (question de l'audit) : `p_min` conditionnelle aux effectifs, déjà dans la ligne (0,20 ici). La règle R1 la rend inopérante à 0,10, comme Cox-Stuart avec ex aequo.

**Effets** : `ALERTE` → `INFO` sur ce jeu ; la ligne sort de la p de famille de H4 et de la p globale. σ_USP inchangé, aucune référence (aucune n'a d'ex aequo **[A]**). Visa exprès du mainteneur.

**Autres tests de rang avec ex aequo** : Mann-Kendall 0,101 et Spearman 0,108 au seuil 0,10 **[A]**, sur un seul jeu. Approximation acceptable, rien à changer ; à dire comme constat, non comme garantie.

**Phrase de fiche** (`fiche:suites-ratios-bruts`, à rappeler sur z_t) : « Ex æquo à la médiane : les années à la médiane étant écartées, l'observé compte moins de signes que les réplications, tirées d'une loi continue ; une p-value de Monte-Carlo ne serait celle d'aucun test. Elle n'est pas calculée, avec son motif. »

## 4. N4-2 et Q-3 : lecture d'un triangle

### 4.1 Règle d'en-têtes

La règle de l'audit est bonne dans son principe, mais elle a **trois écarts [V]** (`g1.R`) :

| En-têtes, tous numériques | Règle de l'audit | Règle que je propose |
|---|---|---|
| 0…7 ; 1…8 ; 12, 24… ; 6, 18, 30… | admis | admis |
| 0,5 ; 1,5 ; 2,5… (âges en années) | **refusé** : usage légitime écarté | admis |
| 7, 6, …, 0 (colonnes à l'envers) | **admis** (pas −1) | refusé |
| 500, 500, 500… (montants constants) | **admis** (pas 0) | refusé |
| 12, 24, 48, 60 (une année manque) | refusé | refusé, à raison : la méthode suppose des pas annuels égaux |
| « 0 », « 1 », « 2 », « 3+ » ; j0, j1… | admis (texte) | admis (texte) |

**Règle proposée** : si tous les en-têtes de développement sont numériques, leur pas doit être constant (à 1e-9 près en relatif) et **strictement positif** ; sinon refus motivé. Je ne vois pas d'usage légitime écarté.

**Reste non détecté, à écrire au document** : des montants en progression arithmétique, et une première ligne dont une cellule ne se lit pas comme un nombre (« 1234,5 »), qui fait passer la ligne pour du texte.

**Motif** : « En-tetes des annees de developpement (…) : des nombres qui ne se suivent pas a pas constant. La ligne 1 semble porter des montants : ajouter une ligne d'en-tete, par exemple i, j0, j1, j2, ... »

À corriger avant la remise : σ_USP est faux (0,0517 ou 0,1207 au lieu de 0,0476 **[A]**) sans aucun signal. Aucune référence touchée, calibration #677 non concernée. Visa du mainteneur, un fichier lu devenant un refus.

### 4.2 Triangle transposé

- **[V]** Transposé, `triangle_mw.csv` est accepté : 0,0743 au lieu de 0,0498. La batterie n'alerte pas mieux : 2 lignes en `ALERTE` ou `ECHEC` au lieu de 7.
- **[V]** Aucun critère sur les montants ne tranche : sur ce triangle et sur le trapèze, lignes **et** colonnes sont toutes croissantes.
- **Avis** : pas de refus. Une phrase au document et à l'aide de l'import (« une ligne par année d'accident, une colonne par année de développement ; un triangle transposé n'est pas reconnu »), et un avertissement de lecture quand les en-têtes sont des millésimes (nombres de 1900 à 2100) : « Colonnes titrees par des millesimes : elles sont lues comme annees de developpement ; verifier que le triangle n'est pas transpose. » Un trapèze transposé, lui, est refusé (D(2)(e)) **[V]**.

## 5. N4-5 : références `&#9;` et `&#10;`

**Il ne reste aucun motif de les refuser.** Celui de D-S1-23 était la divergence entre deux lecteurs ; l'ADR 0020 n'en garde qu'un, et prévoit qu'un assouplissement passe par une issue, mon avis et le visa du mainteneur.

- **Fond** : dans le contenu d'un élément, une référence à U+0009 ou U+000A désigne exactement le caractère écrit en clair (XML 1.0, relecture versée le 18/11/2026, non relue par moi aujourd'hui).
- **Essai [V]** (`forge.py`, `h1.R`) : douze classeurs forgés, référence contre caractère en clair, dans l'en-tête `xt`, en fin et au milieu. Avec la règle assouplie, le résultat est identique dans les six comparaisons, y compris les deux refus d'un en-tête coupé. Les trois classeurs LibreOffice de l'audit sont lus, mêmes `xt` que le témoin.
- **Garder le refus** des autres : `&#13;` (un retour chariot en clair est normalisé, une référence ne l'est pas : les deux formes ne sont pas équivalentes), U+FEFF, blancs Unicode et lettres ordinaires. Aucun écrivain connu ne les produit.

Effet : des classeurs refusés deviennent lus ; aucun nombre changé. Au document, remplacer l'hypothèse « aucun écrivain n'écrit cette forme » par le fait mesuré sur LibreOffice 24.2. Non bloquant pour la remise ; peu coûteux à joindre à N4-2.

## 6. N5-2, N5-3 et la paire à deux facteurs

### 6.1 Texte de la ligne « Cellule aberrante »

**[V]** Sur `reserve2`, la cellule du minimum est (0, 2), t = −2,318, p = 0,1033 : résidu grand, non petit.

> « Un ECHEC ou une ALERTE signale une cellule aberrante du triangle parmi les N_t = %d cellules des colonnes n_j >= %d, la plus petite p-value de Student des residus studentises externes etant celle de la cellule (i = %d, j = %d), %d cellule(s) des colonnes n_j = 3 non couverte(s). A lire avec "Cellules aberrantes multiples (ESD generalise)". »

Deux phrases, 337 caractères **[V]**. La cellule vient de l'observé, non du bootstrap : la règle #76 est respectée. Si la statistique n'est pas définie, omettre la proposition sur la cellule. Si le mainteneur garde la décision de #514 : même texte sans « etant celle de la cellule (…) », en écrivant « (plus petite p-value de Student des residus studentises externes) ».

**Avis : renommer la cellule.** Un `ECHEC` sans désignation n'est pas exploitable, et le graphique d'influence en nomme une autre, (1, 4) **[A]**.

**Document**, l. 19635 : « Le commentaire nomme la cellule du minimum, à contrôler en premier : il s'agit typiquement d'un sinistre exceptionnel ou d'une erreur de saisie. Le graphique d'influence peut en désigner une autre : il classe les cellules par leur effet sur $\hat f_j$, non par l'écart de leur résidu, et couvre des colonnes que ce test écarte. »

Coût : patch non numérique de deux références et d'un test ; ni p ni verdict. Un seul commit avec #694 et l'amplitude (§ 9.2) solde les textes des références en une fois.

### 6.2 Paire de colonnes à deux facteurs (Q-1)

**Source relue sur pièce [V]** : T. Mack, *Measuring the Variability of Chain Ladder Reserve Estimates*, CAS Forum, printemps 1994, annexe G, p. 155 à 161 (casact.org, SHA-256 `f20a3d7f…1a9da5`), pages 158 et 161 lues en image.
- Formule (G5) : somme de k = 2 à **I − 2**, poids I − k − 1. La dernière paire a donc deux facteurs et le poids 1. Seule T_(I−1), à un seul rang, est écartée, « no randomness » (p. 158).
- L'exemple le confirme : I = 10, k = 8, T_8 = 1, poids 1, T = 0,070 (p. 161).

**L'outil s'en écarte sans le dire** : sa fiche cite les formules (G4) à (G6), mais il exige trois facteurs.

| `reserve2` **[V]** | ρ̂ | p | Verdict |
|---|---|---|---|
| outil (quatre paires, poids total 14) | 0,359 | 0,170 | `OK` |
| avec la paire à deux facteurs (poids total 15) | 0,269 | 0,280 | `OK` |

**Avis : garder le code, déclarer l'écart.**
- La p reste valide dans les deux cas : la même règle s'applique à l'observé et aux simulations. L'écart change la statistique, non la nature de la p (Monte-Carlo sous le modèle ajusté).
- La paire écartée ne vaut que +1 ou −1 : un bit d'information, un quinzième du poids à T = 8, mais un déplacement de 0,09 ici.
- La réintroduire changerait toutes les p de cette ligne, les références et les mesures publiées, sans gain de puissance démontré.

**Texte**, rubrique « Cadre » de `mw:m3cor` : « Écart à Mack (1994, annexe G, formule (G5)) : la source somme jusqu'à la paire de deux facteurs, de poids 1 ; l'outil ne garde que les paires d'au moins trois facteurs, une corrélation de rang sur deux points ne pouvant valoir que $\pm 1$. La p-value de Monte-Carlo applique la même règle à l'observé et aux réplications. Sur le triangle de contrôle, $0{,}359$ au lieu de $0{,}269$. » Remplacer aussi « Pour chaque paire de colonnes adjacentes » par « Pour chaque paire de colonnes adjacentes d'au moins trois facteurs communs ».

## 7. N3-1 à N3-6

**N3-1 [V]**. Reproduit : volumes dans la bande de constance, LR = 1,04e-6, texte « LR = 0 », et phrase d'« incompatibilité » infondée.
- **Rendre le LR nul** dans la bande des volumes constants, à l'observé **et** dans les réplications. Partout ailleurs le moteur y traite δ comme non identifié ; un LR de 1e-6 n'y mesure que l'arrondi des volumes. La ligne devient celle des volumes exactement constants (`loi simulee de dispersion nulle`).
- LR > 0 sans p Monte-Carlo, texte neutre : « LR > 0 sans p Monte-Carlo : ecart a la borne non juge ». « LR = 0 : borne atteinte par l'estimation » réservé à LR = 0.
- Effet : `stat` 1e-6 → 0, p asymptotique 0,4996 → 1 (non retenue). Diagnostic sans verdict ; calibration et références inchangées **[H]**, à contrôler par la batterie. Réécrire le test qui fige le texte.

**N3-2 [V]**. Écart jusqu'à 0,09 sur 40 jeux à T = 8, 10 au-dessus de 0,01. Avec les deux bornes ajoutées : 2,5e-9 et 1,3e-7 (volumes très dispersés). **Solution 1**, au commit qui régénérera les références. Rien n'affiche ce profil : pas de régénération pour lui seul. D'ici là, index des fonctions : « le profil en γ est obtenu par une recherche unique en δ et peut dépasser le minimum ; il n'est ni affiché ni utilisé ».

**N3-3 [V]**. Confirmé à T = 13.
- La borne T ≤ 12 n'a **aucun motif statistique**, et le commentaire « cout combinatoire inutile » est faux : la loi s'obtient par produit de polynômes en 0,03 s à T = 49.
- Même calcul sans la borne : égal à `cor.test(method = "kendall", exact = TRUE)` à tous les chiffres imprimés (huit significatifs) à T = 8, 12, 13, 15, 20, 30 et 49.
- **Recommandé : porter la borne à 49** (domaine où ce témoin de R de base existe). La p exacte serait alors retenue à π̂ constant, comme le veut la hiérarchie. T de 13 à 15 est réaliste : le barème long n'atteint la crédibilité pleine qu'à 15 ans. Le verdict peut changer à ces T : visa du mainteneur. T = 8, références et calibration non touchés.
- **À défaut**, mention en tête : « T > 12 : la loi exacte de S n'est calculee par l'outil que jusqu'a T = 12, aucune p exacte n'est donc attribuee. » Et « T <= 12 » au tableau 1.
- **Dans les deux cas**, avec ex aequo, `loi` ne doit plus dire « loi exacte » : « loi de S (distribution mahonienne), exacte sans ex aequo seulement ».

**N3-4 [V]**. « Delta = 12 % » pour 12,5 %. Remplacer `%.0f` par `%g` : 10, 7, 12,5, 9,5 et 29 s'écrivent juste. Paramètre saisi, donc sans bruit d'arrondi ; « 10 % » inchangé. Corriger avant la remise : c'est la seule ligne de la batterie dont un `OK` prouve quelque chose.

**N3-6 [V]** pour les quatre points. Document seul, textes :
- **a**, l. 15087 : « (borne algébrique, citée dans le commentaire de la ligne) » → « (borne algébrique) ».
- **b**, l. 14101 : « Le commentaire distingue deux cas : $\hat\pi_t$ constant ($\hat\delta = 1$ ou volumes constants) et $\hat\pi_t$ variable ($\hat\delta = 0$ à volumes variables, ou $\hat\delta$ intérieur). » La suite de la phrase, sur la tolérance, n'a pas été éprouvée : à contrôler par `docwriter`.
- **c**, l. 11987 : « le commentaire a pour première phrase » → « le commentaire porte, après la mention de régime s'il y en a une, ».
- **d**, l. 14256 : $-5{,}4\cdot10^{-6}$ → $-5{,}1\cdot10^{-8}$ (mesuré : −5,146e-8).

## 8. N1-1, N1-2

- **N1-1 [V]** : huit années lues onze. Une valeur mal lue qui **ajoute** des années est la pire forme : elle change à la fois l'estimation, le facteur √((T+1)/(T−1)) et la crédibilité. σ_USP passe de 0,111 à 0,229 **[A]**. **Solution 1**, avant la remise : la fonction est documentée et s'adresse au relecteur indépendant. Références et calibration non touchées ; visa du mainteneur (un σ_USP rendu devient un refus).
- **N1-2** : aucun enjeu de fond, seuls des textes changent. Solution 1. Je n'ai pas reproduit l'écart sur `reserve2` (objets identiques **[V]**) : il faut de très petites variances, comme dans le cas de l'audit.

## 9. Textes de l'interface

### 9.1 I-7 : les deux bandes à 90 %

La règle du document (l. 15818) est juste ; l'écran ne la donne pas. Trois textes, choisis sur les champs du moteur, sans calcul, sous les onglets H2 et H3 et dans le rapport figé :

1. **δ̂ intérieur, bande conditionnelle simultanée tracée** :
   > « Ici, delta estimé est intérieur : la bande à lire est la bande simultanée en tirets, qui a la même loi de référence que les p-values Monte-Carlo. Une courbe qui en sort est un écart, qu'on observe aussi dans environ un cas sur dix quand le modèle ajusté est vrai ; une courbe qui y reste ne prouve pas l'adéquation. Les autres bandes (aplats et pointillés) ne se lisent pas seules. »
2. **δ̂ intérieur, bande conditionnelle simultanée absente** :
   > « Ici, delta estimé est intérieur, mais trop peu de tirages permettent de tracer la bande simultanée en tirets : aucune sortie ne se lit sur ce graphique, et la bande en aplat ne la remplace pas. »
3. **δ̂ au bord** :
   > « La bande à lire est la bande simultanée. Une courbe qui y reste ne prouve pas l'adéquation ; une sortie de la seule bande ponctuelle n'est pas un signal. »

« Environ un cas sur dix » est un **constat de simulation** dans le monde du bootstrap (9,1 à 10,1 % ; 8,6 % sur un des graphiques), non un niveau établi sous le vrai modèle. À x = 300, la courbe citée par `app-review` sort de la bande **ponctuelle** conditionnelle, non de la simultanée : selon la règle, ce n'est pas un écart. Le texte 1 lève donc bien la contradiction apparente. Pour le QQ-plot, écrire « un point qui en sort ».

### 9.2 Amplitude des volumes

Oui, `R/engine.R:2049` est trop affirmatif : un rapport de 10 entre volumes peut venir d'une forte croissance, et la phrase s'affiche aussi quand le verdict est `OK`. Texte : « max(x)/min(x) = %.2f ; une amplitude elevee peut signaler une rupture de perimetre ». Le texte figure dans cinq références **[V]** : patch non numérique, au même commit que N5-2 et #694.

## 10. m-12 et Q-4 : pente relative sur trapèze 8 × 6

**Oui, la réserve s'étend au 8 × 6, dans les deux passages.** Relu au tableau de #612 **[V]** :

| Géométrie, seuil | Loi | Taux | Test idéal, mêmes triangles | Excès apparié [IC à 90 %] | Classe |
|---|---|---|---|---|---|
| **8 × 6, 0,10** | N | 0,1075 | 0,0995 | +0,0080 [0,002 ; 0,013] | compatible |
| **8 × 6, 0,10** | E | 0,1125 | 0,1060 | +0,0065 [0,001 ; 0,011] | écart mineur |
| 8 × 6, 0,05 | E | 0,0560 | 0,0505 | +0,0055 [0,001 ; 0,009] | compatible |
| 8 × 6, 0,05 | N | 0,0495 | 0,0510 | −0,0015 | compatible |
| 8 × 7, 0,10 | N / E | 0,1140 / 0,1155 | 0,1000 / 0,0985 | +0,0140 / +0,0170 | écart mineur |
| carré, 0,10 | N / E | 0,1125 / 0,1135 | 0,1000 / 0,0985 | +0,0125 / +0,0150 | écart mineur |
| 8 × 5, 0,10 | N / E | 0,0895 / 0,1035 | 0,0940 / 0,1035 | −0,0045 / 0 | compatible |

- « Rien de tel sur 8 × 5 ni 8 × 6 » est **faux pour le 8 × 6 même à 0,05** : sous E, l'intervalle de l'excès exclut zéro. C'est l'excès apparié qui compte, non la classe seule.
- Le mot juste est « plus faible », non « identique » : environ la moitié de l'excès du carré à 0,10. Sur les 0,0145 qui séparent 0,1125 de 0,098, 0,008 viennent de l'échantillon de triangles (le test idéal y donne 0,106).
- 0,10 est le seuil par défaut et 8 × 6 la géométrie de `reserve2_trapeze`. Intervalles sans correction de multiplicité ; constat de simulation sous un plan.

**Texte**, l. 17001 : « l'excès est plus faible sur $8\times6$ : à $0{,}10$, $+0{,}008$ $[0{,}002~;~0{,}013]$ (N) et $+0{,}0065$ $[0{,}001~;~0{,}011]$ (E, taux $0{,}1125$, écart mineur)~; à $0{,}05$, $+0{,}0055$ $[0{,}001~;~0{,}009]$ sous E, non établi sous N~; aucun excès sur $8\times5$ ».

**Texte**, l. 17443 : « Sur un trapèze, son niveau est libéral sur le $8\times7$ du plan mesuré, d'un excès de l'ordre de celui du carré, et plus faiblement sur le $8\times6$~: … »

**Autres lignes en « écart mineur »** : une phrase suffit après les trois réserves : « D'autres cellules sont classées en écart mineur (homogénéité de $f_j$, ordonnée à l'origine, effet calendaire, exposant de variance, entre autres)~: voir le tableau du fichier cité. » Pour les plus nettes, le test idéal s'écarte autant sur les mêmes triangles (homogénéité à 0,05 sous E : 0,0605 contre 0,066) : c'est l'échantillon, non la procédure.

## 11. Retour

- **Statut** : `complet` sur les points demandés, y compris la question ajoutée.
- **Résultat** : tableau du § 1.
- **Preuves**
  - *Vérifié* : tous les **[V]**. Mesures de moins de cinq minutes, un processus. Source relue : Mack (1994), annexe G.
  - *Hypothèse* : N3-1 sans effet sur les références.
  - *Non vérifié* : les **[A]**, dont l'écart moyen de 0,0015 et le maximum de 0,014 à 8 × 8, les σ_USP de N4-2 et N1-1, la contradiction de `scipen` ; XML 1.0 non relu aujourd'hui ; plateforme autre que ce conteneur. Les corrections ont été essayées en mémoire, sans batterie complète.
- **Informations manquantes** : aucune.
- **Décisions non résolues (mainteneur)**
  1. N2-1 : visa du changement de p et de verdict.
  2. N2-2 : visa de l'`ALERTE` devenue diagnostic.
  3. N4-2 et N1-1 : fichiers lus qui deviennent des refus.
  4. N4-5 : assouplissement au titre de l'ADR 0020.
  5. N5-3 : nommer de nouveau la cellule, contre #514.
  6. N3-3 : étendre la loi exacte à T ≤ 49, ou seulement le texte.
  7. Calibration : relance complète au gel (mon avis), ou énumération et rejeu.
- **Critères déclenchés** (`routage.md`, § 4) : changement de résultat (N2-1, N2-2, N3-3, N4-2, N1-1). Précisions apportées à `audit`, sans désaccord de fond : règle d'en-têtes (pas positif, non entier admis), même geste aux deux comptages, borne de Mann-Kendall.
- **Constats hors périmètre**
  - Fiche `mw:m3cor` : écart à (G5) non déclaré alors que la formule est citée. Critère E5. Preuve : § 6.2.
  - Commentaire de `.mk_loi_exacte()` (`R/engine.R:3382`), « cout combinatoire inutile » : faux. Critère : aucun, à solder avec N3-3.
- **Prochaine action** : porter les sept décisions en séance ; grouper N2-1 et N2-2 (un commit chacun) dans la branche placée entre C2 et C3, avec N4-2, N1-1 et N4-5 ; textes en C3 ; relance de #677 une fois, au gel.
