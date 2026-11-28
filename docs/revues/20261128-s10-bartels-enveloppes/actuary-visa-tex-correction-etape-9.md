# Visa d'actuary sur le diff de correction du `.tex` (étape 9 de S10)

*Rédigé par l'agent actuary (IA).* Date : 28/11/2026. Objet : `git show eb27340 -- docs/latex/doc_tests_usp.tex`, sur la branche locale `claude/bartels-et-enveloppes`. Ce commit n'apparaissait pas encore sur `origin` au moment de ma lecture, dont la tête était `3eaf515`. Je n'ai rien écrit. Avis versé intégralement par la session.

## Verdict : **validé**

Les corrections 1 à 6 et les facultatifs 9 et 11 réalisent ce que demandait mon visa de l'étape 9. Aucun chiffre, aucun verdict et σ_USP ne changent : le diff ne touche que la rédaction.

## Constats

1. **Constats 1 à 5 et 11** : les textes sont repris mot pour mot de mes propositions.
   - Rubrique 6 de Bartels : gain sur Durbin--Watson, exactitude bornée à π̂_t constant.
   - Non-ancillarité.
   - Renvoi « en tête des fiches détaillées de la section~\ref{sec:graphiques} », aux deux occurrences.
   - Borne de la bande ponctuelle inconditionnelle, 0,307.
   - Recalcul de Bartels dans `sec:verif`.
   - « sans portée générale ».
   - Aucune remarque.
2. **Constat 6, écart de placement et ajout « (McNemar apparié) » : acceptés.** J'ai vérifié sur le tableau F5 de J2 (`docs/tableaux/20261128-issue48-familles-ln.md`, l. 305 et suivantes), moteur contre référence idéalisée.
   - **Bartels, comptes bruts** : la ligne rejette moins souvent dans 5 cellules sur 6. Seule exception : sous A à 0,10, elle rejette 73 fois contre 71.
   - **Bartels, McNemar apparié** : l'écart est distingué dans 4 cellules (A à 0,05 : 0,0309 ; T à 0,10 : 0,0347 ; T à 0,05 : 0,0225 ; R à 0,05 : 0,0052). Il ne l'est pas dans R à 0,10 (0,585) ni dans A à 0,10 (0,815).
   - **Durbin--Watson** : l'écart est distingué dans les 6 cellules, de 0,00018 à 0,0192.
   - Sans le qualificatif, « dans quatre cellules sur six » aurait été faux en comptes bruts. L'ajout est donc nécessaire.
   - Placé juste après « 467 réplications sur 467 », le texte joue bien son rôle de contrepoint à J1.
   - *Précision facultative, non exigée* : remplacer « (McNemar apparié) » par « (McNemar apparié sous $0{,}05$, sans correction de multiplicité) ». Trois de ces p sont comprises entre 0,02 et 0,035. Mon avis de lecture (§ 2.1) déclare qu'elles ne sont pas confirmatoires.
3. **Constat 9, variante acceptée.** « les comptes « sans Bartels » leur sont égaux (tableau F6 de la mesure courante contre tableau F1 du fichier précédent) » reste conforme à la formulation 11. L'ambiguïté est levée et le doublon retiré sans perte.

## Retour

- **Statut** : `complet`.
- **Résultat** : **validé** ; une précision facultative au constat 2.
- **Preuves** — *vérifiées* : lecture intégrale du diff d'`eb27340` ; recoupement des comptes et des p de McNemar de F5 J2 pour Bartels et Durbin--Watson. *Non vérifiés par moi* : compilation, plafonds, `concordance_doc_moteur.R --strict` et `controle_doc_nd.R --bloquant` (déclarés passés par le message de commit : 485 pages, 0 écart, code 0).
- **Informations manquantes** : aucune. **Décisions non résolues** : aucune. **Critères déclenchés** : aucun. **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : verser ce visa ; pousser `eb27340`, puis commit du PDF de fin de branche avant la sortie du brouillon.
