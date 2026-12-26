*Rédigé par l'agent actuary (IA). Validation actuarielle de #670 avant visa, 25/12/2026. Code `a1607a1..3b3d445`, tableau `docs/tableaux/20261225-issue670-perequation-entiere.md`, ADR 0024 à `429ff0f`. Lecture seule, arbre inchangé.*

# Validation de #670 avant le visa du mainteneur

**Verdict final : validé avec réserves. Tous les nombres sont justes et reproduits, et le tableau peut être visé une fois « En bref » complété (§ 1.2) et un libellé de trace corrigé (§ 3) ; aucune réserve ne touche σ_USP.**

## 1. Tableau avant / après

### 1.1 Nombres : validés

J'ai relancé `tests/tableau_perequation_entiere.R` sur `3b3d445` : **sortie identique au tableau versé**, hors commande, SHA de HEAD et durée. « CONTROLES OK ».

- **Partie 1** : les 14 lignes sont exactes. À T = 8, les σ_USP sont ceux que j'avais fixés à la main : 0,1018528021 en primes ; 0,1062228021 en réserve n° 1 ; 0,0271778536 en réserve n° 2.
- **Écarts** : −0,00437 et −0,00133. J'ai vérifié séparément −0,00184 à T = 9, et 0 à T = 10 et T = 12 (séries simulées, primes).
- **Partie 2** : verdicts et p-values identiques ; trois diagnostics lognormaux changent d'estimation, comme attendu. Rien d'anormal.
- **Partie 3** : les décomptes sont cohérents (136, 48, 384). Ils couvrent les deux trous de mon prototype : `FALSE` hors XIV-1, et la date du 30.1.2027.

**Complément à la partie 2, non bloquant.** L'application affiche aussi l'intervalle « basic » sur l'échelle logarithmique, absent du tableau. En primes, je l'ai mesuré : il est translaté du même écart, −0,00437.

### 1.2 Phrases de « En bref »

Le texte est clair pour un lecteur non technicien. Aucune phrase n'est fausse, mais trois sont à compléter.

| Passage | Avis | Texte proposé |
|---|---|---|
| « Ce qui change » | exact, mais présente une lecture comme un fait | ajouter : « C'est une lecture retenue par l'outil (décision CV-10) : l'article 149 permet ces paramètres propres, mais ni les articles 218 et 220 ni l'annexe XVII ne le citent. » |
| « Ce qui ne change pas […] Les verdicts et les p-values… » | exact, mais tait les grandeurs liées | ajouter : « Trois diagnostics sans verdict et les intervalles bootstrap changent un peu (partie 2). » |
| « Comment lire les écarts » | exact au barème du segment | rien d'obligatoire. Un barème saisi change c : au barème long, l'écart en primes à T = 8 est de −0,00943 (mesuré) |
| « Point d'attention […] des mêmes montants, plus grands encore si T est inférieur à 8 » | exact pour une activité non soumise ; incomplet | remplacer par : « Faite à tort pour une activité non soumise, elle abaisse σ_USP de ces montants : jusqu'à −0,01518 en primes à T = 5, rien dès T = 10. Le résultat porte un avertissement, que l'application n'affiche qu'une fois le bandeau déplié. L'outil ne vérifie pas non plus les données : années relevant toutes de ce régime, montants après effets du système, flux traités comme dans la mesure de volume. » |
| « Condition de la version 4.1.0 : tenue » | exact sur les cas mesurés | ajouter « sur 136 cas comparés » |

## 2. Conformité à la spécification et à l'avertissement

**Conforme.**

- **Avertissement** : identique au texte validé, **mot pour mot** (comparé par `identical()`). Vérifié σ saisi et non saisi, dans les trois méthodes et aux deux dates : 12 cas sur 12, un seul avertissement ajouté, aucun pour `FALSE`.
- **Placement** : il est joint à l'assemblage de l'objet abouti seulement. Un refus ou un défaut de calcul intercepté n'en porte donc pas (lu).
- **Règle** : `TRUE`, `"en_partie"` et l'absence sont refusés en XIV-1. `sigma_annexe` garde la valeur de l'annexe. Aucune borne n'est appliquée à σ_USP.
- **Trace** : deux lignes nouvelles à la bonne place, facteur c retenu. Le piège du −0 est traité : « 0,0000 » à T = 10.
- **Dérogations** : primes avec σ saisi à 0,05, `conforme = FALSE` ; réserves n° 1 et n° 2 avec 0,05, `TRUE`.
- **Application** : trois choix sans présélection, textes de fond lus dans le moteur, exigences de données affichées près de la question (lu ; rendu à voir par `app-review`).
- **Tests** : `test_perequation.R` exécuté, 50 assertions sur 50.

**Rédaction, facultatif.** Le message pour `TRUE` dit « le parametre standard du melange est l'ecart type de l'acte » sans rappeler que c'est une lecture. La phrase vient de ma spécification. Si le code est rouvert pour le § 3, insérer « (lecture retenue par l'outil) » après « acte d'execution ». `regulatory` peut en juger au contrôle aval.

## 3. Doute de `coder` : corriger

Le doute est fondé. En primes avec σ saisi à 0,05, la table affiche :
- ligne de l'annexe : « 0,0500 (remplace, non retenu dans le melange) » ;
- σ standard retenu : « 0,0500 ».

Le lecteur y voit une contradiction. La ligne de l'annexe doit dire ce qui arrive au **paramètre réglementaire**. Ce que retient le mélange a déjà ses deux lignes, « sigma standard retenu » et « Origine ».

**Texte à coder, dans tous les cas, σ saisi ou non :**

> remplace par l'ecart type de l'acte d'execution

- Il est vrai dans les trois méthodes, sans condition nouvelle.
- À aligner : le point 7 de l'ADR 0024 (l. 166) et les tests qui figent l'ancien texte.
- Le md5 du moteur changera : **relancer le script du tableau** avant le visa, puisque le relevé ne vaut que pour le fichier cité. Les nombres ne bougeront pas.

## 4. Ce que le mainteneur doit savoir avant de viser

1. **Il vise un « refus → σ_USP »**, et non une baisse. Le point de comparaison est le calcul fait avec l'annexe XIV.
2. **C'est une lecture, qu'il a décidée (CV-10)** contre l'avis de `regulatory`. Le texte ne la contredit pas, mais ne l'énonce pas. Un contrôleur pourrait soutenir la lecture adverse.
3. **Sa décision sur les données a été précisée.** Il avait accepté un « volume défini comme dans le SCR ». Le texte dit maintenant « flux du système traités comme dans la mesure de volume », car les volumes du SCR contiennent des primes futures et sont nets de réassurance. L'intention est la même.
4. **Une erreur de données peut peser plus que la déclaration.** Des volumes gonflés de 25 % par les flux de péréquation abaissent σ_USP d'environ 0,008 à T = 8, pour un σ estimé de 5 %. L'outil ne le voit pas.
5. **L'avertissement est replié dans l'application** (S-6). À mon avis, les exigences affichées près de la question et la ligne d'effet suffisent. La décision lui revient.
6. **L'effet relatif en réserve n° 2 est de −4,7 %**, et non de −1,2 %, qui ne vaut que pour la réserve n° 1. L'écart absolu est le même, mais σ_USP y est plus petit. Le tableau le montre ; l'ADR (l. 278) ne cite que −1,2 % « en réserve ». Écrire « −1,2 % en réserve n° 1 et −4,7 % en réserve n° 2 ». L'omission vient de mon premier avis.
7. **L'affichage « +277,2 % par rapport au standard »** en primes peut surprendre. σ_USP baisse, mais le standard de comparaison passe de 5 % à 2,7 %. Sur ce jeu de test, qui n'est pas néerlandais, le paramètre propre dépasse donc nettement 2,7 %.
8. **Aucun utilisateur n'est établi** (CV-9), et les mesures portent sur des jeux de test.

## Retour

- **Statut** : `complet`.
- **Résultat** : **validé avec réserves**. À faire avant le visa : compléter « En bref », corriger le libellé du § 3, relancer le script du tableau.
- **Preuves**
  - **Vérifié** : script du tableau relancé, sortie identique ; texte de l'avertissement ; σ_USP, dérogations, trace, T = 9, 10 et 12, barème long ; `test_perequation.R`, 50/50 ; diff de `R/engine.R` et d'`app.R` lu.
  - **Non vérifié** : batterie unitaire complète, `test_application_partie_2.R` et rendu au navigateur (`audit`, `app-review`, CI) ; intervalle « basic » en réserve n° 1.
- **Informations manquantes** : aucune nouvelle.
- **Décisions non résolues** : mainteneur, visa sur « refus → σ_USP », S-6, et prise d'acte de la précision du point 3.
- **Critères déclenchés** : changement de résultat (visa requis). Aucun désaccord avec un autre agent ni avec l'ADR.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder-approfondi` corrige le libellé, ses tests et « En bref » dans le script qui produit le tableau, puis le relance ; `architect` aligne l'ADR (l. 166 et 278) ; présenter ensuite le tableau au mainteneur avec les points 1 à 6 du § 4.
