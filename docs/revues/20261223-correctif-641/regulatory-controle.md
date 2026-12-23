> *Rapport intégral de l'agent regulatory (IA), 23/12/2026, sur le diff de #641 avant commit.*

**Contrôle #641 : passage de `sec:notations` (l. 4012-4018 de `docs/latex/doc_tests_usp.tex`, diff non commité)**

**Conclusion : la correction de #641 est conforme aux deux versions ; rien ne s'oppose au commit. Seul écart au JOUE de 2015 : le mot « variance » pour C(2)(e)(ii). Il est antérieur au diff, vient du rectificatif C4 et est déjà expliqué dans la section H2.**

Sources lues :
- version consolidée du 14.11.2024, en texte ;
- JOUE L 12 du 17.1.2015, p. 273 à 275, en rendu graphique.

| Élément | Citation exacte | Référence JOUE | Consolidée / 2015 | Passage du `.tex` | Verdict |
|---|---|---|---|---|---|
| B(2)(g)(i) | « pour un segment et une année d'accident particuliers, les pertes agrégées attendues sont en relation linéaire proportionnelle avec les primes acquises au cours de cette année d'accident » | p. 273 | identiques | « relation linéaire proportionnelle avec le volume (en B, celle des « pertes agrégées attendues ») » ; mots entre guillemets exacts | **conforme** |
| B(2)(g)(ii) | « […] la variance des pertes agrégées est en relation quadratique avec les primes acquises au cours de cette année d'accident » | p. 273 | identiques | « variance en relation quadratique avec le volume » | **conforme** |
| B(2)(g)(iii) | « les pertes agrégées suivent une distribution log-normale » | p. 273 | identiques | « loi lognormale » | **conforme** |
| B(2)(g)(iv) | « l'estimation de la vraisemblance maximum est adéquate » | p. 273 | identiques | « adéquation de l'estimation du maximum de vraisemblance » | **conforme** |
| C(2)(e)(i) | « pour un segment et un exercice particuliers, le montant visé au paragraphe 1, point a), est en relation linéaire proportionnelle avec la meilleure estimation de la provision pour sinistres à payer dans ce segment et au cours de cet exercice » | p. 274 | identiques | « en C, celle du montant de C(1)(a) lui-même » | **conforme** (écart de #641 levé) |
| Lecture en espérance pour C | Le texte n'écrit ni « attendu » ni « espérance » | p. 274 | identiques | « que l'outil lit comme une relation de son espérance, section H1 » | **interprétation**, correctement attribuée à l'outil ; concorde avec l'encadré de `sec:h1` et avec `CONTEXT.md` (« Modèle réglementaire »). Rien de nouveau à trancher |
| C(2)(e)(ii) | Consolidée (►C4) : « pour un segment et un exercice particuliers, **la variance du** montant visé au paragraphe (1), point (a), est en relation quadratique avec **la meilleure estimation de** la provision pour sinistres à payer […] ». 2015 : « […] le montant visé au paragraphe 1, point a), est en relation quadratique avec la provision pour sinistres à payer […] » | p. 274 ; rectificatif C4, JO L 2 du 6.1.2022, p. 8 | **différentes** | « variance en relation quadratique avec le volume », pour B et C sans distinction | **conforme** à la consolidée (référence de lecture) ; **écart** à la lettre de 2015, corrigé par C4 |
| C(2)(e)(iii) | « le montant visé au paragraphe 1, point a), suit une distribution log-normale » | p. 275 | identiques | « loi lognormale » | **conforme** |
| C(2)(e)(iv) | « l'estimation de la vraisemblance maximum est adéquate » | p. 275 | identiques | « adéquation de l'estimation du maximum de vraisemblance » | **conforme** |
| Renvoi à C(1)(a) | « la somme de la meilleure estimation de la provision établie à la fin de l'exercice pour les sinistres qui étaient à payer en début d'exercice dans le segment s et des paiements effectués durant l'exercice pour les sinistres qui étaient à payer en début d'exercice dans le segment s » | p. 274 | identiques | « montant de C(1)(a) » | **conforme** : c'est le « montant visé au paragraphe 1, point a) », et la forme abrégée suit la convention du document |

« Volume » est le terme de l'outil. Il désigne les primes acquises en B et la meilleure estimation de la provision pour sinistres à payer en C ; la liste des notations juste au-dessus définit x_t ainsi.

**Remarques, sans action requise**
1. **C(2)(e)(ii).** L'encadré de la section H2 (l. 11842-11848) cite déjà les deux rédactions et le rectificatif C4, et le passage renvoie aux sections H1 à H4. Critère ADR 0018 : aucun. Je n'ai pas lu le rectificatif lui-même, seulement son marqueur et sa référence dans la version consolidée.
2. **Page citée dans #641.** L'issue donne « p. 274 » pour les deux citations. B(2)(g) est p. 273, et C(2)(e)(iii)-(iv) sont p. 275. Le `.tex` cite les bonnes pages dans `sec:h1`, et le passage modifié n'en cite aucune.
3. **`docs/suivi-documentation/I.md`, entrée #641.** La citation de C(2)(e)(i), celle de B(2)(g)(i) et l'affirmation que seule B porte « attendues » sont exactes : **conforme**.

Aucune issue à proposer.
