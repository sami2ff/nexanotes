# RAPPORT DevSecOps · NexaNotes

Nom(s) : FAKHIR Sami
Dépôt GitHub : https://github.com/sami2ff/nexanotes.git

## Jour 1 · Pipeline CI, SAST et secrets
- Lien de la première exécution verte : https://github.com/sami2ff/nexanotes/actions/runs/47844426198
durée: 32s
- Capture de la protection de branche : ![Protection de la branche main](docs/protection-main.png)
- Findings Semgrep (règle, fichier:ligne, décision, justification) :
- Findings Gitleaks (règle, fichier, décision, justification) :

## Jour 2 · Dépendances, image et IaC
- Nombre de CVE HIGH/CRITICAL avant / après (trivy fs, trivy image) :
- Exceptions déclarées (.trivyignore) et justification :
- Contrôles Checkov en échec avant / après, suppressions justifiées :

## Jour 3 · DAST, SBOM et pipeline complet
- Alertes ZAP avant / après :
- SBOM : nombre de composants, dont transitifs ; composant le plus surprenant :
- Branche piège : quel job a arrêté chaque faille ?
- Mini-audit : non-conformités trouvées et corrections proposées :
