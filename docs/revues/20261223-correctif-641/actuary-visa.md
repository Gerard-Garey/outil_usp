> *Rapport intégral de l'agent actuary-approfondi (IA), 23/12/2026, sur le diff de #641 avant commit.*

**Avis `actuary` sur le diff de documentation de #641 : VALIDÉ, sans réserve.** Aucun texte de remplacement n'est exigé.

## Passage modifié (`docs/latex/doc_tests_usp.tex`, l. 4012-4018)

| Point | Jugement |
|---|---|
| Relation en B | Exact. B(2)(g)(i) écrit « les pertes agrégées attendues sont en relation linéaire proportionnelle ». Le texte cite ces mots sans les remplacer par « espérance », ce qui est plus fidèle que la proposition de l'issue (« en B, une relation de l'espérance »). |
| Relation en C | Exact. C(2)(e)(i) écrit « le montant visé au paragraphe 1, point a), est en relation linéaire proportionnelle », sans « attendu ». |
| Lecture de l'outil | Exact. E[Y_t \| x_t] = β x_t est présenté comme une lecture de l'outil, non comme le texte. Prise à la lettre, une relation proportionnelle du montant lui-même rendrait sans objet la variance de (ii) et la loi lognormale de (iii). La lecture en espérance est donc la seule compatible avec les subdivisions voisines. |
| « variance en relation quadratique » laissée commune à B et C | Exact dans la version consolidée. En C, les mots « la variance du » viennent du rectificatif C4, ce que `sec:h2` dit déjà (l. 11843-11848). |
| Suite du paragraphe | Cohérente. « Sans écrire la forme de l'espérance ni de la variance », puis « L'outil lit ces textes comme le modèle suivant » restent vrais. La contradiction apparente levée par C6 le 08/11 ne revient pas, car « attendues » figure dans la citation. |
| Encadré de `sec:h1` (l. 10852-10867) | Cohérent. Même distinction et mêmes termes (« le montant de C(1)(a) lui-même »). L'encadré ajoute que l'outil lit « attendues » comme l'espérance, et le `\ref` y conduit. |
| `CONTEXT.md`, « Modèle réglementaire » | Cohérent : « lecture de B(2)(g) et C(2)(e) », et l'annexe n'écrit pas de modèle. Rien à modifier. |
| Clarté | Suffisante. « Celle » renvoie à la relation, « son espérance » au montant. |
| Autres occurrences | « Espérance en relation linéaire proportionnelle » subsiste à la l. 4087, pour la seule section B : correct. Je n'ai trouvé aucune autre attribution de l'espérance au texte de C(2)(e)(i). |

**Facultatif, forme seule** : la ligne source 4015 dépasse la largeur habituelle ; un retour à la ligne après `section~\ref{sec:h1}),` suffit, sans effet sur le rendu.

## Entrée de suivi (`docs/suivi-documentation/I.md`, l. 143)

Exacte :
- Le texte retiré et le texte de remplacement sont conformes au diff.
- L'origine est juste : la formulation vient bien de la retouche C6 (`9f27c409`, 08/11/2026).
- « Attendu », porté par la seule B(2)(g)(i), est vérifié.
- « Modèle de l'outil inchangé » est vrai.
- Le passage de 5.2 à 5.3 suit la règle Q-64-3 (a), et `\dateconsultation` reste inchangée à juste titre.

## Retour

- **Statut** : `complet`.
- **Résultat** : validé. Aucun effet sur le code, σ_USP, un verdict ou une p-value.
- **Preuves, vérifiées** :
  - B(2)(g)(i) et C(2)(e)(i) lus par extraction de texte dans la version consolidée et dans le PDF du JOUE de 2015. C'est de la prose, sans formule.
  - `tests/controle_doc_nd.R` : 0 occurrence de la liste A, 0 fiche en violation, 0 débordement. Le journal LaTeX lu (06:15) est postérieur au `.tex` (06:14).
- **Preuves, non vérifiées** :
  - `concordance_doc_moteur.R --strict` : non lancé.
  - Rendu PDF : non relu.
  - Versions EN et DE citées par l'issue : non relues.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun. Le texte de C(2)(e)(i) et sa lecture sont déjà distingués et consignés.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : attendre le contrôle de `regulatory`, puis commit `docs:` avec « Refs #641 ». Ensuite, commit du PDF seul avant la sortie du brouillon : `git status` ne montre pas de PDF modifié, le PDF versionné reste donc celui d'avant la correction.
