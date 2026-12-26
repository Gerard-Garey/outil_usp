> *Rapport d'`actuary-approfondi` (IA), 26/12/2026, versé tel quel.*

*Rédigé par l'agent actuary (IA). Validation du diff du `.tex` en fin de branche (règle 9), `3485132..232aed3`, HEAD `232aed3`, moteur md5 `028bd6e0…` (celui du tableau de visa). Lecture seule, arbre propre.*

# Verdict : validé avec réserves

- **Fond et chiffres** : exacts. J'ai recalculé tous les σ_USP et tous les écarts cités.
- **Une correction à faire avant le PDF : A-1.** La consigne « réduire T » est inapplicable en réserve n° 2, et elle peut se lire comme une permission de garder cinq années mêlées.
- **Trois retouches conseillées** : A-2, A-3 et A-4. Aucune ne corrige un nombre.
- Si les textes ci-dessous sont repris mot pour mot, une nouvelle validation de ma part est inutile.

# Réponses aux deux questions de `docwriter`

**(1) Exemple « volumes accrus de 25 % → −0,0081 » : accord.**
- Le limiter aux primes et à la réserve n° 1 est juste, car le triangle ne porte aucun volume.
- Le présenter comme un calcul est juste aussi : 0,81 × 0,05 × 0,2 = 0,0081.
- Il manque une hypothèse : montants y_t inchangés (A-2).
- Contrôle par `run_engine()` : σ estimé est divisé par 1,25 exactement. Sur le jeu de contrôle, l'effet est de −0,01934, parce que le terme estimé y vaut 11,9 % et non 5 %.

**(2) « À défaut, la profondeur T est à réduire, sans descendre sous cinq années » : accord sur le principe, pas sur la rédaction.** Voir A-1.

# Constats

Les lignes sont celles du `.tex` à `232aed3`.

## A-1. Mineur, à corriger (l. 2882-2883)

- **Réserve n° 2** : `run_engine()` refuse l'argument `T` (« argument sans effet pour la methode "reserve2" », exécuté). Le document dit lui-même que le triangle n'est jamais tronqué. Il faut fournir un triangle réduit.
- **Moins de cinq années sous ce régime** : le texte ne dit pas que l'exigence ne peut alors pas être tenue. Un lecteur peut croire qu'il suffit de garder cinq années, même mêlées.
- **Justification** : écarter des années est à justifier et à documenter, ce que le document dit ailleurs (paragraphe de la durée de crédibilité).

Remplacer « (à défaut, la profondeur~$T$ est à réduire, sans descendre sous cinq années)~; » par :

```latex
(à défaut, les années antérieures sont à écarter, exclusion à justifier et à documenter~:
profondeur~$T$ réduite en primes et en réserve n\textsuperscript{o}~1, triangle réduit avant d'être
fourni en réserve n\textsuperscript{o}~2, où l'outil ne tronque pas~; si moins de cinq années
relèvent de ce régime, l'exigence ne peut pas être tenue)~;
```

## A-2. Mineur, conseillé (l. 2888-2892)

La proportionnalité inverse vaut à y_t fixés, et « terme estimé » doit être défini. Remplacer de « en primes et en réserve » jusqu'à la fin de l'alinéa par :

```latex
en primes et en réserve
n\textsuperscript{o}~1, $\hat\sigma$ est, à montants~$y_t$ inchangés, inversement proportionnel à
l'échelle des volumes~$x_t$ (B(5), C(5)), et des volumes tous accrus de $25~\%$ par des flux que la
mesure de volume ne compte pas abaissent $\sigma_{\mathrm{USP}}$ de $0{,}0081$ à $T = 8$, pour un
terme estimé $\sqrt{(T+1)/(T-1)}\,\hat\sigma$ de $5~\%$ avant cet accroissement
(calcul, non mesure~: $0{,}81 \times 0{,}05 \times (1 - 1/1{,}25)$).
```

## A-3. Mineur, conseillé (l. 2898-2902)

- **Effet le plus fort non chiffré** : le document donne l'effet non prudent à T = 8 seulement, alors qu'il est 3,5 fois plus grand à T = 5. Le tableau de visa le dit dans « En bref ».
- **« Seule change la valeur réglementaire »** : inexact à la lettre, puisque l'avertissement change aussi, comme le dit la suite de l'alinéa.

Remplacer de « Cet écart est exact » jusqu'à « méthodes de réserve. » par :

```latex
Cet écart est
exact et ne dépend pas des valeurs observées. À $T = 8$ ($c = 0{,}81$), il vaut $0{,}00437$ en
primes et $0{,}00133$ dans les deux méthodes de réserve~; il est plus grand à $T$ plus petit
(à $T = 5$, $c = 0{,}34$~: $0{,}01518$ et $0{,}00462$) et s'annule quand $c = 100~\%$, soit dès
$T = 10$ au barème du segment. Avec un $\sigma$ standard saisi, $\sigma_{\mathrm{USP}}$ ne dépend
pas de la déclaration~; ne changent que la valeur réglementaire à laquelle la saisie est comparée,
l'avertissement et les lignes du tableau «~Paramètre standard remplacé~».
```

Contrôle : (1 − 0,34) × 0,023 = 0,01518 et (1 − 0,34) × 0,007 = 0,00462.

## A-4. Mineur, facultatif (l. 2910-2911)

Placée après « T = 5 à 7 », la parenthèse laisse croire que le test unitaire couvre ces profondeurs. Son assertion chiffrée porte sur T = 8 (0,00437 et 0,00133). Remplacer « écarts contrôlés à $10^{-12}$ près » par « écarts à $T = 8$ contrôlés à $10^{-12}$ près ».

# Vérification passage par passage

| Passage | Verdict |
|---|---|
| Index : table à deux colonnes, quatre constantes, `.engine_etat_perequation()`, treize éléments, `.engine_joindre_avertissements()` | conforme au code |
| Alinéa « Texte » : art. 149, § 2 à 5, dont m-45 (« et non cette moyenne ») | conforme à la prose du consolidé du 14.11.2024. L'acte 2015/2013 et la directive relèvent de `regulatory` |
| « Lecture retenue par l'outil » | bien distinguée du texte ; lecture contraire dite « écartée par l'outil », non démentie |
| Trois états, refus de `TRUE` et de l'absence, formes refusées | conforme au code |
| Exigences de données | dites « celles de l'outil, non du règlement » et non vérifiées ; A-1 et A-2 |
| Déclaration non vérifiable, sens de l'erreur | juste : non prudent si « entièrement » est déclaré à tort, prudent dans l'autre sens, nul à c = 100 % ; A-3 |
| Chiffres à T = 8 | exacts ; dits issus de jeux de test, non de données d'entreprise ; « exact » et « mesuré » séparés |
| Encadré « Portée », dont m-46 | conforme |
| Dérogations et conformité d'un σ saisi | exact dans les trois méthodes : 0,027 et 0,05 conformes ; 0,05 en primes et 0,057 en réserve non conformes |
| #671, champ absent ou champ altéré | les deux messages reproduits, `NULL` compris |
| `$metadata`, application, tableaux des contrôles, bibliographie, traçabilité | cohérents avec le code lu ; rendu de l'application non revu |
| Reste du document | je n'ai trouvé aucun passage contredit par #670 |
| `I.md` | trois citations du texte retiré retrouvées à l'identique dans l'ancien `.tex` ; mesures exactes |

# Retour

- **Statut** : `complet`.
- **Résultat** : **validé avec réserves**. A-1 à corriger ; A-2 et A-3 conseillés ; A-4 facultatif.
- **Preuves**
  - **Vérifié par exécution** (B = 99) :
    - les σ_USP des trois méthodes aux deux dates, « entièrement » et `FALSE`. Écarts de −0,00437, −0,00133 et −0,00133 ; colonnes de p-values identiques ;
    - σ_USP « entièrement » à T = 5, 6 et 7 en primes, égaux au tableau de visa ;
    - écarts à T = 9 (−0,00184 en primes, −0,00056 en réserve n° 1) et à T = 10 (0 en primes) ;
    - volumes × 1,25, conformité des σ saisis, messages de #671, refus de `T` en réserve n° 2 ;
    - `test_perequation.R` : 52 assertions sur 52.
  - **Vérifié par lecture** : art. 149 au consolidé du 14.11.2024 ; code des déclarations, du paramètre standard, de la trace et du bandeau de l'application.
  - **Repris du tableau de visa, non refait** : identité des verdicts, trois diagnostics et intervalles bootstrap changés, réserve n° 1 à T = 5 à 7.
  - **Non vérifié** : compilation du `.tex` ; texte de l'acte 2015/2013 et de l'art. 110 de la directive ; consolidation du 30.1.2027.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune pour le mainteneur. A-1 précise la mise en œuvre de Q3 sans la changer.
- **Critères déclenchés** : aucun. Pas de changement de résultat, ni de désaccord avec un agent ou un ADR.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : rappel borné de `docwriter` pour A-1, et A-2 à A-4 si la session les retient, en même temps que les constats éventuels de `regulatory`. Puis contrôle du diff et commit du PDF.
