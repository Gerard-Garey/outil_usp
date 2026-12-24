# Validation du `.tex` de B2 (PR #680), `9fb02c8..a63a2db`

Rédigé par l'agent `actuary` (IA), le 24/12/2026, en lecture seule.

## Verdict : validé avec réserves (visa accordé)

Le diff du `.tex` réalise les décisions CV-5, CV-6 et CV-8, et la limite (i) suit l'ADR 0005. Il n'y a aucun constat bloquant ni majeur. Quatre réserves mineures de rédaction restent, dont trois au `.tex` ; elles ne conditionnent pas le visa. Aucun résultat ne change.

## Passages relus

- **`.tex`** : tout le diff (26 blocs). Lus avec leur contexte : l. 2690-2740, 16100-16510, 20840-20930.
- **Suivi** : ajouts de `I.md`, `III-M.md` et `IV.md`.
- **Code** : commentaires neufs de `R/engine.R`, `test_merz_wuthrich.R`, `test_calibration.R` et `test_dw_limite_rho.R`.
- **Sources à l'image** : JO L 85 p. 18 ; JO L 12 p. 277-278 ; images de D(5) des deux consolidations.

## Réponses aux six points

**(1) CV-5 : exact, sens et chiffres. Vérifié.** Remesuré avec `msep_matrice()` et `msep_fautives()` tirées du fichier de test.

| Triangle | MSEP en vigueur | MSEP de 2015 | 2015 / en vigueur | Transcription fautive / en vigueur |
|---|---|---|---|---|
| Taylor et Ashe | 3 164 725 947 272 | 4 716 593 581 030 | +49,04 % | −27,01 % |
| Contrôle | 39 798,03 | 45 811,17 | +15,11 % | −43,76 % |
| `tri_deg` | 5 120,35 | 7 949,90 | +55,26 % | −22,27 % |

- σ_USP du triangle de contrôle (segment 1 de l'annexe II, c = 0,59, σ standard 0,09) : 0,0497765 par `run_engine()`. Avec la MSEP de 2015 dans le même mélange : 0,0507150.
- `libelle_2015` est bien la formule imprimée p. 277.
- **La réserve « constat numérique, non résultat général » est nécessaire et juste (vérifié).** Sur 400 triangles 8 × 8 simulés avec des σ_j croissants en j, la formule de 2015 donne une MSEP plus faible que celle en vigueur dans 253 cas. Un contre-exemple suffit à exclure une règle générale ; la proportion ne vaut que pour ce plan.

**(2) CV-6 : exact. Vérifié à l'image.**
- La borne imprimée est I − i − 1 dans le JO (p. 278) et dans les deux consolidations, dont les images de formules de D(5) sont identiques octet pour octet.
- La première raison exclut la borne imprimée ; la seconde désigne I − j − 1. Le diviseur et les bornes de f̂_j (D(4)(c)) et de S_j (D(5)(b)) sont bien ceux cités (p. 277-278).
- Le « v » parasite figure dans la seule consolidation du 30.1.2027.

**(3) Limite (i) du trapèze : conforme à l'ADR 0005** (annotations du 22/11, r1, et du 24/12, point 4). **Vérifié** par le calcul des indices :
- C(i, I−i) est indéfini pour i < I−J ;
- Q̂_{I−i} l'est pour 1 ≤ i ≤ I−J ;
- S_{I−i} l'est pour 1 ≤ i ≤ I−J−1, donc seulement si I−J ≥ 2. L'encadré donne ces plages.

`mw_msep()` ne lit aucun de ces termes. Une réserve de mots : R-1.

**(4) CV-8 : conforme à la décision du mainteneur** (lecture « admis » gardée, description demandée). L'effet (1−c) × 0,2 × σ_brut redonne 0,0082 pour II-1. **Vérifié.** Une réserve sur le statut de la demande : R-2.

**(5) m-2 après `dce0ed4` : exact. Vérifié sur les sorties versées.**
- 254, 582 et 918 réplications sur 999 pour les trois triangles dégénérés à la seule tolérance ; aucune réplication discordante.
- 999 sur 999 pour T0 à T3. La source citée est incomplète : R-4.

**(6) m-11 : argument valide. Vérifié par démonstration.**
- La série centrée, divisée par son écart-type, tend en loi vers Z·v_T centré, avec Z ~ N(0, 1), non nul presque sûrement.
- DW est invariante d'échelle et continue hors de zéro : elle tend donc en loi vers la constante d*, ce qui équivaut à la convergence en probabilité. Aucun couplage entre les ρ n'est requis.
- La limite de la puissance suit par convergence dominée, qui vaut aussi en probabilité, dès que p_v ≠ α.
- Illustration par simulation, aléas indépendants d'un ρ à l'autre, T = 8 : P(|DW − d*| > 0,05) passe de 0,89 à 0,012 quand 1 − |ρ| passe de 10⁻¹ à 10⁻⁶.
- Le « presque sûrement » resté au `.tex` (l. 1371) n'est pas faux d'ici sa correction : il est exact sous le couplage de la démonstration (`actuary-protocoles-etape-1.md`, § 1.2).

**m-31** : 29/400 = 7,25 %, égal au `.tex` l. 15577. **Vérifié.**

## Constats (tous mineurs)

**R-1. `.tex` l. 16502-16503, « convention (B), propre à l'outil ».** La limite (ii), juste après, dit que l'implémentation de l'auteur calcule la même convention. « Propre à l'outil » la contredit.
> « […] ne sont fixés que par la convention~(B), retenue par l'outil et non prescrite par le texte. »

**R-2. `.tex` l. 2717-2719, « L'entreprise décrit donc dans son dossier ».** L'indicatif peut se lire comme une exigence du règlement, alors que c'est une demande de l'outil.
> « L'outil demande donc à l'entreprise, sans que le texte l'exige, de décrire dans son dossier la couverture qu'elle déclare, propre à ce segment ou commune à plusieurs segments, en nommant alors ces segments~; il ne recueille ni ne contrôle cette description. »

**R-3. `.tex` l. 20921, « Ces trois voies ».** L'ajout de CV-5 sépare ces mots de leur antécédent et les place juste après « ces trois triangles ».
> « Les trois voies de vérification ci-dessus sont des \emph{vérifications numériques} […] »

**R-4. `R/engine.R`, commentaire m-2, source.** La phrase renvoie à la seule mesure B d'`actuary-3`, qui ne contient ni T0 ni T1 exact. Leur 999 sur 999 vient de `mesure-620/sortie_mesure_620.txt` (l. 181 et 370) et, pour T0, de l'audit léger (A-1). Commentaire seul, à corriger ou à écarter.
> « […] exactement ou a l'arrondi machine pres (T0 a T3, sortie_mesure_620.txt du dossier ci-dessus) ; […] (constats de simulation, mesure B de […]) »

## m-23 (Bartels)

Avis favorable au report en B4 : la chaîne est enregistrée dans `premium`, `premium_ii6`, `premium_net` et `reserve1` (vérifié), n'a aucun effet numérique, et CV-17 modifie déjà cette ligne dans B4 ; un patch non numérique convient, ou la régénération de CV-17 si elle a lieu. « denombrement des T! ordres » est le bon libellé, car la programmation dynamique compte exactement les T! ordres sans les lister (effectifs égaux à l'énumération des 40 320 ordres à T = 8, vérifié) ; aligner en même temps `MENTION_BARTELS_HORS_ENUMERATION` (« n'est plus enumeree ») et le `.tex` l. 13437, mais pas la ligne de Pitman, réellement énumérée.

## Retour

- **Statut** : complet.
- **Résultat** : validé avec réserves R-1 à R-4, mineures.
- **Preuves** :
  - *Vérifié* : les six points, m-31 et m-23, comme indiqué ci-dessus. La formule du `.tex` est, terme à terme, celle du JO L 85 p. 18 ; l'acte entre en vigueur le jour suivant sa publication. `concordance_doc_moteur.R --strict` : 0 écart. Aucune référence n'est touchée par la branche.
  - *Hypothèse* : aucune.
  - *Non vérifié* : l'identité des articles 117, 148, 149 et 218 à 220 et des annexes II et XIV entre consolidations, les rectificatifs C1 à C5 et la page de l'acte 2019/981 (domaine de `regulatory`) ; la mesure B, lue dans ses sorties et non rejouée ; la compilation du PDF.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : la session décide si R-1 à R-4 sont corrigées ou écartées (ADR 0018).
- **Critères déclenchés** : aucun.
- **Constats hors périmètre** : aucun nouveau. Les parties `.tex` de m-2, m-11 et m-23 sont déjà prévues dans d'autres branches.
- **Prochaine action recommandée** : un rappel borné de `docwriter` pour R-1 à R-3, revu sur son diff, puis le PDF de fin de branche ; R-4 dans un commit de commentaire, ou écarté ; report de m-23 consigné dans #672 et dans la PR.

Mes scripts sont hors dépôt : `/tmp/claude-0/s/356055783059/scratchpad/val/cv5.R`, `/tmp/claude-0/s/356055783059/scratchpad/val/m11.R` et `/tmp/claude-0/s/356055783059/scratchpad/val/b.R`.
