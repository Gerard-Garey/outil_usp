# Branche B2, textes réglementaires (24/12/2026)

PR #680, branche `claude/textes-reglementaires` (plan de correction de la version 4.0.0).

- `regulatory-attestation-consolidation.md` : attestation de `regulatory` (effort `high`) sur les consolidations du 14.11.2024 et du 30.1.2027 (#653), versée telle quelle. Passages employés par l'outil identiques hors articles 117 et 148, formules comprises, à un caractère parasite près (D(5)(d)(ii), version de 2027) ; 32 écarts-types sur 32 égaux au moteur ; textes proposés pour le document (T1 à T11).
- `scripts-regulatory/` : scripts de cette comparaison, tels qu'exécutés (chemins de la session d'origine ; preuve de méthode, pas outillage du dépôt).
- `audit-leger.md` : audit léger de `9fb02c8..01246fa`, versé tel quel : **conforme avec réserves**, quatre mineurs. A-1 (commentaire m-2), A-2 (veille) et A-4 (contrôle des fiches) corrigés par les commits qui suivent ; A-3 (m-23, chaîne enregistrée dans les références) consigné dans la PR et porté au mainteneur.
- `regulatory-controle-final.md` : contrôle de conformité de fin de branche sur `a63a2db`, versé tel quel : **conforme**, deux mineurs de rédaction.
- `actuary-validation-tex.md` : validation du diff du `.tex` par `actuary-approfondi`, versée telle quelle : **visa avec réserves**, R-1 à R-4, mineures.
- `audit-revue-finale.md` : revue finale complète d'`audit` (`high`) sur `a63a2db`, versée telle quelle : **conforme avec réserves**, trois mineurs (F-1 à F-3).
- `/code-review` (`medium`) sur `a63a2db` : aucun constat important.

**Suites.** R-1 à R-3, les deux mineurs de `regulatory` et la question d'`audit` sur les articles 31, 210 et 211 : rappel borné de `docwriter`. R-4 : commentaire du moteur. F-1 : cases de #672 cochées. F-2 : feuille de route complétée. F-3 (reste d'A-4) : le contrôle d'`autoCompactWindow` porte désormais sur toutes les fiches.

**Revue des corrections** (`a63a2db..7c9951b`), rapports versés tels quels : `audit-corrections.md`, **conforme**, aucun constat ; `regulatory-corrections.md`, **conforme**, aucun constat ; `actuary-corrections.md`, réserves R-1 à R-4 levées, **visa sans réserve**.
