**Reprise de #712 : conforme.** C-1 et C-2 sont soldés, C-3 l'est pour l'oracle. Aucun constat nouveau ne demande de reprise. Le tableau `35dbec75…` peut aller au visa, moteur `02e2ce09…` inchangé.

## Constats du tour précédent

**C-1 (majeur) : soldé.** J'ai repris l'écriture de `fk_recalcul()` sur les pseudo-observés de `reserve2` (8 × 8) et `reserve2_trapeze`, familles M1, M2, M3 et LC (`ps.R`).
- **0 désaccord** avec le moteur partout, contre 20,5 % sur M3 avant la reprise.
- Le contrôle reste indépendant : ni `TOL_EX_AEQUO` ni `engine_aplatir_ex_aequo()` n'y sont appelés.
- Le test nouveau échoue sans la correction : avec les scripts de HEAD, `test_p_famille.R` rend 29/30, et c'est bien l'assertion nouvelle qui tombe.

**C-2 (mineur) : soldé.** Le texte dit que la p de famille et la p globale peuvent varier dans les deux sens, et le § 2 montre une baisse.

**C-3 (mineur) : soldé pour l'oracle.**
- Les trois copies de `m_rejet_oracle()` et d'`atome_cheval()` ont un code identique, et leurs commentaires sont corrigés dans `calibration_mc_mw_t8.R`.
- Avec les scripts de HEAD, les deux assertions modifiées ou ajoutées de `test_outillage_mesure.R` échouent, comme attendu. Le codeur ne l'avait pas fait. Le fichier n'était pas fini quand j'ai rendu.
- Le commentaire « grandeurs d'ordre 1 » de `R/engine.R:383-388` reste. C'est ce que je recommandais, pour ne pas changer le md5.

## Relation deux à deux contre chaînage

**Un cas de divergence existe, hors de portée pratique** (`alp.R`, triangle 8 × 8, B = 999) :

| Bruit relatif des facteurs | K-F3 |
|---|---|
| 1e-3, 1e-5, 1e-6, 1e-7 | OK |
| 1e-8, 1e-9 | **ÉCHEC** sur M1 et LC (p et `err_mc`) |

- La cause probable est Alpha, dont les valeurs s'enchaînent sous 1e-12 (vu à 1e-9 au tour précédent).
- Sur les sept références, toutes statistiques confondues, la marge est large : l'étendue d'un groupe d'ex aequo ne dépasse pas 4,9e-15, et deux valeurs distinctes sont écartées d'au moins 2,0e-10 (Alpha).
- Un échec de K-F3 dans ce régime serait visible, pas silencieux. Je ne demande rien ; une ligne de commentaire suffirait si les quatre copies sont rouvertes.

## Tableau, § 3 (21 graines) et gardes

- **« Avant » vérifié avec le vrai moteur d'avant** (`rep.R`), alors que le script ne fait que le recompter. Les 21 p d'avant, les 21 p d'après et les 21 verdicts d'après sont ceux du tableau.
- 17 p montent. Trois verdicts passent d'`ECHEC` à `ALERTE` : graines 12, 18 et 20. Paramètre final identique aux 21 graines, et aucun autre verdict ne change.
- **Gardes de `section_712()`**, vérifiées par lecture du code et du relevé : la liste des graines et les valeurs finies sont contrôlées avant toute comparaison, un relevé vide est refusé, et chaque nouveau motif a son cas négatif (21 cas, 28 motifs). Le recalcul de la p globale n'utilise aucune fonction du moteur ; il lit seulement le sens de rejet au catalogue.

## Question déjà posée à `actuary` : `taille_lissee()`

J'ai mesuré l'écart que le codeur n'avait pas chiffré (`tl.R`, 999 réplications de `reserve2` et de `reserve2_trapeze`, B = 999) :
- **Corrélation** : la taille baisse d'au plus 0,0004 (0,0966 → 0,0962 à 0,10, trapèze), et de 0,00004 à 0,05.
- **Kruskal-Wallis, homogénéité de f_j, exposant de variance** : aucun écart à la précision affichée.

C'est loin sous l'erreur de simulation (0,0067 à 2 000 triangles). L'alignement est une affaire de cohérence, sans urgence pour #712.

## À ne pas perdre

Le codeur signale que la spécification de #677 cite d'anciens md5 et empreintes du moteur et de `calibration_mc_t8.R`, et que son ordre d'arrêt bloquerait la relance. Je ne l'ai pas revérifié. C'est à mettre à jour avant cette relance, pas avant le visa.

## Non exécuté par moi

- **Script du tableau** : je ne l'ai pas relancé après la reprise. J'ai refait à part le § 3 seulement ; les §§ 1 et 2 et les cas négatifs reposent sur le relevé versé.
- **Batteries sur le code final** : `test_p_famille` 30/30, `test_outillage_mesure` 119/119, `test_copies_fk` 27/27, `test_garde_ecrasement` 321/321 et la concordance viennent du compte rendu du codeur.

Dépôt et arbre non modifiés. Scripts et sorties : `/tmp/claude-0/s/784234532199/scratchpad/aud712/`.
