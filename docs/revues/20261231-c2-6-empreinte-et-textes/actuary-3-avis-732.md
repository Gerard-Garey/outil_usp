# Avis sur les deux choix de #732 (md5 du moteur lu : `e59ed284…`)

**Mesures** (`donnees_ln_interieur.csv`, primes, B = 99) :

| Entrée | Avant #732 | Après |
|---|---|---|
| Séries `ts` 2010-2017 et 2011-2018, sans T | refus accidentel | **0,0871** |
| Les mêmes, T = 8 | 0,0871 | 0,0871 |
| Les mêmes valeurs, appariées sur leurs 7 années communes | 0,3061 | 0,3061 |
| `ts` mensuelles, T = 8 | 0,0871 | 0,0871 |
| Matrices 8 × 2 : T = 8 ; ordre inverse | 0,0787 ; 0,0958 (T = 16) | inchangé |

L'écart entre 0,087 et 0,306 vient de l'appariement et du passage de 8 à 7 années, donc aussi de la crédibilité.

## Q1. Séries `ts` de périodes différentes : option (a), refus avec ou sans T

- **Pourquoi** : les années déclarées contredisent l'appariement. #482 refuse déjà les longueurs différentes pour ce motif. Sans T, #732 transforme un refus en σ_USP faux et muet : c'est à traiter dans cette issue. Un avertissement (c) laisserait sortir un σ_USP faux.
- **Limite** : en réserve n° 1, x_t est une valeur d'ouverture. Un utilisateur peut la dater de fin 2009 et y_t de 2010 ; ce couple juste serait refusé. Le motif donne donc le remède.
- **Motif** (longueurs égales, fréquences 1 ; écart de `tsp` supérieur à 1e-5, en constante) :
  > « Series ts de periodes differentes (x_t : 2010 a 2017, y_t : 2011 a 2018) : x_t et y_t de meme rang doivent porter sur le meme exercice. Donner la meme periode aux deux series, ou fournir deux vecteurs ranges dans le meme ordre d'exercices. »

  Bornes en `%g`.
- **Une seule `ts`** : lecture par position, sans message. Rien ne se contredit.
- **Fréquence différente de 1** : refus, même pour une seule `ts`. La fréquence vaut 1 par défaut ; une autre valeur est donc un choix de l'appelant.
  > « Serie ts de frequence 12 (x_t) : des donnees annuelles sont exigees (annexe XVII, B/C(2)(b) : annees consecutives). Fournir une valeur par exercice. »
- **ADR 0018** : E1, σ_USP rendu à tort.
- **Rang** : pas une rupture à mon avis, car le couple est incohérent, donc mal formé. Mais chaque série est bien formée : c'est le cas (b) de l'ADR 0023, resté **ouvert** pour `run_engine()`. **Le mainteneur doit confirmer 4.1.0.**

## Q2. Matrice à plusieurs colonnes : option (a), refuser aussi dans #732

- **Pourquoi** : la même entrée ne peut pas être refusée sans T et calculée avec T. En ordre inverse, 8 années sont comptées 16, ce qui fausse l'estimation, le facteur √((T+1)/(T−1)) et la crédibilité. Le tableau joint fige aujourd'hui ce défaut comme cas « inchangé » (`deux_col_T8`).
- **Motif** : celui de #732, inchangé.
  > « x_t est un tableau de dimensions 8 x 2 : une seule serie est attendue, soit un vecteur ou une matrice a une colonne. »
- **Mise en œuvre** : ni `rev()` ni troncature tant que `dim()` n'est pas nul ; `engine_valider_donnees()` refuse alors seul.
- **ADR 0018** : E1.
- **Rang** : pas une rupture. L'ADR 0023 le dit en toutes lettres pour une entrée mal formée ; 4.1.0 tient.

## Retour

- **Statut** : `revue requise`, des σ_USP rendus devenant des refus.
- **Résultat** : (a) pour les deux questions, dans le commit et le visa de #732.
  - Lire `tsp` **avant** le retrait des attributs, dans `run_engine()` et dans les deux validateurs.
  - Tableau : `ts_decalees` passe en « refus » avec le motif nouveau, `deux_col_T8` en « σ_USP devenu refus ». Ajouter périodes différentes avec T, fréquence 12, matrice en ordre inverse. La phrase « aucun σ_USP rendu […] ne devient un refus » est à retirer.
- **Preuves**
  - *Vérifié* : mesures ci-dessus sur les deux moteurs ; ADR 0018 et ADR 0023, § 4, relus.
  - *Hypothèse* : références inchangées, leurs entrées étant des vecteurs.
  - *Non vérifié* : textes et gardes non essayés ; annexe XVII non relue, citation reprise du motif voisin.
- **Informations manquantes** : aucune.
- **Décisions non résolues** (mainteneur) : Q1, Q2, et le rang pour Q1.
- **Critères déclenchés** : changement de résultat.
- **Constat hors périmètre** : `ts` avec `plus_recent_en_dernier = FALSE` et T = 5 : les cinq années les plus **anciennes** sont retenues (0,0968, égal au calcul sur les années 1 à 5), alors qu'une `ts` est chronologique. Déjà vrai avant #732. E1.
- **Prochaine action** : porter Q1 et Q2 au mainteneur, puis `coder-approfondi`. Les motifs sont dictés : une autre consultation les relit, `regulatory` pour celui de la fréquence.

Script, hors dépôt : `/tmp/claude-0/s/524208687384/scratchpad/q732.R`.
