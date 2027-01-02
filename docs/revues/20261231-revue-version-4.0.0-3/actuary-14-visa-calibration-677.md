*Rédigé par l'agent actuary (IA), le 01/01/2027. Lecture seule : aucune écriture dans le dépôt, aucune issue.*

# Visa de la relance complète de la calibration (#677), moteur `3a07c604…`

Marques : **[V]** vérifié (commande exécutée ou passage lu), **[H]** hypothèse, **[NV]** non vérifié.

## Résumé

1. **Écart expliqué et voulu** : il vient de #712 seul. Il touche une réplication sur 4 000 (J1, b = 96), d'au plus 0,002, et aucune décision ne change. Ce n'est pas un défaut.
2. **Visa accordé.** La suspension du versement est levée. Les taux publiés valent au moteur de la tête.
3. **`claude/sauvegarde-677` peut être supprimée**, une fois les quatre fichiers commités et la CI verte.
4. **Deux passages du `.tex` à reprendre**, dictés au § 3. Rien à changer dans `fiche:foc`, `fiche:bartels` ni `sec:calib-mc-mw`.
5. **Phrase de `a72e9737` : validée**, sans réserve.

## 1. Cause de l'écart

### 1.1 Où [V]
- Les 22 cellules sont toutes en **J1, b = 96**, au bord 1 (δ̂\* = 1). Aucune en J2.
- Sept p de Monte-Carlo montent : +0,001 pour Grubbs, BP, BP79, White et LB2 ; +0,002 pour DW et GQ, qui sont bilatérales.
- La p de famille E. passe de 0,525 à 0,526. Le reste en découle : erreurs, p retenues, plus petite p.

### 1.2 Quel commit [V]
J'ai rejoué la réplication 96 (`--jeu J1 --R 2000 --tranche 96/2000`) à quatre états du moteur, sur 195 colonnes :

| État | md5 du moteur | Écarts avec le 26/12 | Écarts avec le 01/01 |
|---|---|---|---|
| `66502cac` (mesure du 26/12) | `028bd6e0…` | 0 | 22 |
| parent de `74543865` | `ab20fe85…` | 0 | 22 |
| **`74543865` (#712)** | `02e2ce09…` | **22** | **0** |
| tête | `3a07c604…` | 22 | 0 |

### 1.3 Mécanisme [V]
- Le bootstrap de la réplication b part de la graine 20260831 + b. À b = 96, c'est 20260927, **la graine du flux des jeux simulés**. Cette collision est déclarée au T0 et dans le document (l. 21249).
- La 96e simulation interne reprend donc les innovations du jeu 96. Dans J1, δ vaut 1 dans le modèle générateur comme dans l'ajustement : les résidus standardisés sont reproduits, à 6·10⁻¹⁵ près.
- Les statistiques fondées sur z sont alors égales à l'observé, à l'arrondi près. Exemples d'écart : −1,1·10⁻¹⁴ pour LB2, +4·10⁻¹⁶ pour DW.
- L'ancien comptage exact perdait l'égalité quand l'arrondi tombait du mauvais côté. La tolérance de #712 (10⁻¹²) la compte. La p recalculée en comptage exact et en comptage tolérant ne diffère que pour ces sept statistiques.
- L'ampleur est exactement la borne annoncée au T0 : 1/(B+1) en queue simple, 2/(B+1) au bilatéral.

**Écart voulu** : c'est la règle (1 + #{sim ≥ obs})/(B+1), égalités comprises. La cause première est un artefact de graines du script de mesure, pas une propriété des données d'un utilisateur.

### 1.4 Pourquoi #712 et #713 ne touchent rien d'autre [V]

| Issue | Pourquoi aucun effet ici |
|---|---|
| #712 | Elle ne change que le **comptage**, pas les tirages. À T = 8, les statistiques discrètes sont déjà égales au bit (jeu 96 : 549 égalités à 10⁻¹² pour Smirnov, 549 au bit ; de même pour les sept autres). Les statistiques continues n'ont pas d'égalité, hors collision. |
| #713 | Elle exige des ex æquo à la médiane. Aucune p des suites n'est absente sur les 4 000 jeux, aux deux mesures. Plus petit écart entre deux ln(y/x) : 1,0·10⁻⁶, pour une tolérance de 10⁻¹². |
| #714, #715, #716 | Hors du plan : T > 9, volumes constants, texte. |

À J2, b = 96, la collision existe aussi, mais π_t varie dans le modèle générateur. Les résidus ne sont pas reproduits (écart 0,11) et aucune valeur n'est proche à 10⁻¹².

**À retenir** : ce plan lognormal à T = 8 est peu sensible à #712. Il ne dit rien de l'effet de #712 sur la corrélation entre années de développement (Merz-Wüthrich), qui est la statistique réellement visée.

## 2. Visa : accordé

### 2.1 Intégrité [V]

| Contrôle | Résultat |
|---|---|
| Sorties de la branche de sauvegarde | 40 md5 sur 40 égaux au JOURNAL ; JOURNAL identique au fichier copié |
| Brut, rapport, JOURNAL | `3bce4c15…`, `dfcdd15b…`, `9e3b0e4d…`, égaux à ceux du journal de combinaison |
| Commit mesuré `ad6dc0b8` | ancêtre de la tête ; seuls `app.R` et deux tests d'interface ont changé depuis |
| Moteur et scripts de mesure | mêmes md5 à la tête ; empreinte sans commentaires `421aee61…` |
| Couverture | 4 000 clés distinctes ; régimes 995 / 930 / 75 (J1) et 722 / 814 / 464 (J2) |
| Interruption du segment 2 | sans effet : tranches indépendantes, 28 terminées puis 12 reprises, code 0 partout |

### 2.2 Chiffres recomptés (script indépendant) [V]
- **Contre le 26/12** : 784 000 cellules, 22 écarts, **0 décision changée** à 0,10 et à 0,05 (p de Monte-Carlo, p retenues, p de famille, plus petites p).
- **Contre le 26/10 (#297)** : 768 000 cellules, les mêmes 22 écarts, 0 décision changée.
- **Rapport** : hors T0, le fichier du 01/01 est identique ligne à ligne à celui du 26/12. Les tableaux T-F1 à T-F4 sont identiques à ceux du 26/10, hors lignes de Bartels.

| Objet | J1 (0,10 / 0,05) | J2 (0,10 / 0,05) | Lecture |
|---|---|---|---|
| Bartels | 205 / 91 | 207 / 103 | compatible avec 0,0932 et 0,0447 |
| Famille B. | 219 / 117 | 166 / 80 | J2 à 0,10 (0,0830) : écart mineur conservateur ; sinon compatible |
| Famille D. | 186 / 94 | 196 / 85 | compatible |
| Famille E. | 186 / 104 | 192 / 111 | compatible |
| Famille F. | 199 / 109 | 204 / 109 | compatible |
| p globale | 215 / 105 | 198 / 83 | compatible |

- **T1** : 5 exclusions sur 128 intervalles, pour environ 6 attendues par hasard. Ce sont celles du 26/12. Aucune distorsion matérielle par statistique.
- **Profil** : Φ1, donc aucune décision à prendre.
- **Bartels, J2 au bord 1** : 86 et 45 rejets sur 722 (0,1191 et 0,0623). Inchangé, même attribution au tri par régime.
- **Contrôles numériques** : 2 000 `OK` et 0 `ECHEC` par jeu, pour la condition du premier ordre et pour la convergence. Le taux cité à `fiche:foc`, [0 ; 0,0018], est confirmé au moteur courant.

### 2.3 Portée
- **Statut** : constat de simulation sous deux modèles ajustés, à T = 8. « Compatible » veut dire : aucune distorsion détectée à R = 2 000.
- **Pas une réplication indépendante** : mêmes graines et mêmes jeux. J1 et J2 partagent en outre leurs innovations (corrélation 0,83, 150 rejets communs).
- **Non couvert** : réserve n° 1, Merz-Wüthrich, autres segments, autres T, σ_USP (contrôlé sur J1 observé seulement).

### 2.4 Validité pour l'étiquette 4.1.0
- **Vaut sans rejeu** tant que l'empreinte sans commentaires reste `421aee616f48324fb9137d369fb60dfb`.
- Si `R/engine.R` change avant l'étiquette, appliquer le § 5.2 de la spécification. La référence est alors le brut du 01/01 (`3bce4c15…`), jamais celui du 26/12. Le passage A ci-dessous est à revoir dans ce cas.

### 2.5 Suppression de `claude/sauvegarde-677` : acceptable
À faire après le commit `docs:` des quatre fichiers, poussé et CI verte. Ce commit cite `ad6dc0b8` et la tête `f0d3b5c8`. Le mainteneur supprime lui-même la branche (les sessions reçoivent un HTTP 403, E-28/12).

## 3. Textes dictés pour `docwriter`

Lignes à la tête `7e0e89a6`. **Ces textes sont de ma main : une autre consultation doit les relire en place.**

### A. `sec:calibration-mc`, l. 21393-21394
**En place**
```latex
Cette preuve ne porte ni sur le moteur courant, postérieur, ni sur les méthodes de réserve.
L'exécution ajoute la statistique de Bartels, dont la p-value est restituée sans être retenue.
```
**Proposé**
```latex
Une troisième exécution, de même protocole, au moteur courant
(\code{docs/tableaux/}\allowbreak\code{20270101-}\allowbreak\code{issue297-}\allowbreak\code{calibration-}\allowbreak\code{famille-ln.md}),
redonne les mêmes valeurs au bit près pour 3\,999 jeux sur 4\,000. Dans le jeu de rang~96 de J1, sept
p-values de Monte-Carlo et la p de famille de E. augmentent de $0{,}001$ ou $0{,}002$~: la graine de son
bootstrap étant celle des jeux simulés (coïncidence signalée au protocole), la réplication de rang~96 y
reproduit, à $\hat\delta^{*} = 1$, les résidus standardisés du jeu, et la tolérance de la
section~\ref{sec:ex-aequo} compte des égalités que la comparaison exacte perdait à l'arrondi. Aucune p-value
ne franchit $0{,}10$ ni $0{,}05$~: les taux de la mesure sur les lignes de lecture conjointe sont inchangés au
moteur courant. Les deux contrôles numériques de la famille~H y sont \code{OK} dans tous les jeux. Cette
vérification ne porte pas sur les méthodes de réserve.
Ces deux dernières exécutions ajoutent la statistique de Bartels, dont la p-value est restituée sans être retenue.
```
Le titre « Seconde exécution… » et les renvois des l. 21317 et 21442 restent justes.

### B. `sec:lecture-conjointe`, l. 20863-20866
**En place**
```latex
En méthode lognormale, une seconde exécution, aux mêmes graines et à un
état ultérieur du moteur, a rendu les mêmes p-values au bit près sur les 4\,000 jeux
(section~\ref{sec:calibration-mc})~; l'égalité n'est établie ni pour la méthode Merz--Wüthrich, ni avec le moteur
courant.
```
**Proposé**
```latex
En méthode lognormale, une nouvelle exécution, aux mêmes graines et au moteur courant, donne les mêmes
taux (section~\ref{sec:calibration-mc})~: vérification de non-changement, non réplication indépendante. Cette
vérification n'est pas faite pour la méthode Merz--Wüthrich.
```

### C. Passages examinés et laissés tels quels

| Passage | Motif |
|---|---|
| `fiche:foc`, l. 14542-14548 | Toujours exact au moteur courant. Fiche à 14 922 caractères, aucun ajout. |
| `fiche:bartels`, l. 14373-14376 | Mêmes valeurs. |
| `sec:calib-mc-mw`, l. 22212-22220 | « Taux non remesurés » reste vrai : #712 n'y est mesuré que sur le triangle de contrôle. |
| `sec:lecture-conjointe`, l. 20839-20844 ; fiche voisine, l. 19876-19878 | Même motif : taux et puissances Merz-Wüthrich non remesurés. |
| l. 21384, 21442, 21600, 24204 | Énoncés rattachés à leur état du moteur, toujours vrais. |

### D. Suivi (`docs/suivi-documentation/`)
- **`IV.md`, après la l. 120** :
  > **Historique (#677, 01/01/2027).** Relance complète au gel, `docs/tableaux/20270101-issue297-calibration-famille-ln.md`, commit mesuré `ad6dc0b8`, moteur md5 `3a07c6041b1b2d42bb4a5df9c7d5c098` (sans commentaires `421aee616f48324fb9137d369fb60dfb`), brut md5 `3bce4c15a34a0adaa674407a86ff85d0`. Contre le 26/12 : 22 cellules différentes, toutes en J1, b = 96, dues à #712 (`74543865`) et à la collision de graines déclarée au T0 ; aucune décision changée. Texte retiré de `sec:calibration-mc`, périmé : « Cette preuve ne porte ni sur le moteur courant, postérieur, ni sur les méthodes de réserve ».
- **`III-H.md`, après la l. 525** :
  > **Contrôle fait (#677, 01/01/2027).** Taux de faux `ECHEC` retrouvé au moteur courant : 2 000 `OK` et 0 `ECHEC` par jeu (`docs/tableaux/20270101-issue297-calibration-famille-ln.md`). Texte inchangé.
- **`III-M.md`, après la l. 481** :
  > **Historique (#677, 01/01/2027).** Texte retiré, périmé en méthode lognormale : « l'égalité n'est établie ni pour la méthode Merz–Wüthrich, ni avec le moteur courant ». Taux inchangés au moteur courant ; vérification non faite pour Merz-Wüthrich.

## 4. Relecture de `a72e9737` (l. 6460-6466) : **validée**

- **Troisième cas rejoué [V]** : classeur d'XlsxWriter réenregistré par LibreOffice. Années lues 1 à 7 puis 0, seule l'information de rangement s'affiche. À T = 6, σ_USP vaut 0,1060 contre 0,1178 depuis la source ; à T = 8 il est juste (0,1115). « Pour une série tronquée » est donc la bonne restriction.
- **Cohérence [V]** : les deux autres cas concordent avec « Valeurs invisibles » (0,1380) et avec la limite (ii) de « Formule sans résultat enregistré » (0,0993). Je ne les ai pas rejoués.
- **« Hors de ces trois cas »** : je n'ai trouvé aucun quatrième cas dans les paragraphes voisins. Les autres limites y sont des CSV, des formes qu'aucun écrivain essayé ne produit, ou des formes non mesurées.
- La phrase est longue, mais sans équivoque.

## Retour

- **Statut** : `complet`.
- **Résultat** : écart expliqué (#712, voulu) ; visa accordé ; deux passages et trois lignes de suivi dictés ; suppression de la branche acceptable sous condition ; phrase de `a72e9737` validée.
- **Preuves**
  - *Vérifié* : tous les éléments marqués [V].
  - *Hypothèse* : aucune dont dépende le visa.
  - *Non vérifié* : `--combiner` non rejoué par moi ; compilation du `.tex` avec les textes dictés ; niveaux hors de J1 et J2.
- **Scripts et sorties à verser**, dans `/tmp/claude-0/s/250433500012/scratchpad/visa677/` :
  - `rejeux.sh`, `cmp_rejeux.py`, `cmp_rejeux.txt` : rejeu aux quatre moteurs ;
  - `mecanisme_677.R`, `mecanisme_677.txt` : mécanisme ;
  - `visa_677_bis.py`, `visa_677_bis.txt` : recomptage ;
  - y joindre `/tmp/claude-0/s/692004940939/scratchpad/677/comparaison.txt`.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** (`routage.md`, § 4) : aucun. Les 22 cellules sont celles d'un jeu simulé ; #712 a déjà son visa du 28/12/2026. Pas de désaccord.
- **Constats hors périmètre** : la collision de graines à b = 96 est déclarée et bornée ; critère « aucun ». Ne pas changer la graine du script, ce qui romprait la comparaison avec #221, #297 et le 26/12.
- **Prochaine action** :
  1. Commiter les quatre fichiers tels quels (`docs:`, Refs #677).
  2. Faire poser A, B et D par `docwriter`, puis les faire relire par une autre consultation, avant le PDF.
  3. Mettre à jour dans la feuille de route la ligne E-01/01 (calibration), encore « en cours ».
  4. Demander au mainteneur la suppression de la branche de sauvegarde.
