# RAPPORT DevSecOps · NexaNotes

Nom(s) : FAKHIR Sami
Dépôt GitHub : https://github.com/sami2ff/nexanotes.git

## Jour 1 · Pipeline CI, SAST et secrets
- Lien de la première exécution verte : https://github.com/sami2ff/nexanotes/actions/runs/47844426198
durée: 32s
- Capture de la protection de branche : ![Protection de la branche main](docs/protection-main.png)
- Findings Semgrep (règle, fichier:ligne, décision, justification) :

  - `rules.sqli-string-concat` / `python.flask.security.injection.tainted-sql-string.tainted-sql-string`, `app/routes.py:52-54`, Corrigé, Concaténation de la variable `q` dans une requête SQL (risque SQLi) -> passage en requête paramétrée.
  - `rules.unsafe-yaml-load` / `python.lang.security.deserialization.avoid-pyyaml-load.avoid-pyyaml-load`, `app/routes.py:61`, Corrigé, `yaml.load` avec `Loader` non sûr permet l'exécution arbitraire -> remplacement par `yaml.safe_load`.
  - `yaml.kubernetes.security.privileged-container.privileged-container` / `allow-privilege-escalation` / `run-as-non-root`, `k8s/deployment.yaml:15-22`, Corrigé, Conteneur privilégié et escalade de privilèges potentielle -> durcissement du `securityContext`.
  - `dockerfile.security.missing-user.missing-user`, `Dockerfile:8`, Ignoré, Conteneur de TP exécuté via Gunicorn sans utilisateur dédié non-root (acceptable dans le cadre du labo).
  - `terraform.lang.security.s3-public-read-bucket.s3-public-read-bucket`, `infra/main.tf:22`, Ignoré, Manifeste Terraform d'exemple/TP sans exposition réelle en production.
  - `python.flask.security.audit.app-run-param-config.avoid_app_run_with_bad_host`, `wsgi.py:6`, Corrigé, Désactivation de `debug=True` et sécurisation du lancement.
  - `yaml.github-actions.security.github-actions-mutable-action-tag.github-actions-mutable-action-tag`, `.github/workflows/ci.yml:17,20`, Ignoré, Usage des tags officiels `@v4` et `@v5` des actions GitHub standard dans le workflow du TP.

- Findings Gitleaks (règle, fichier, décision, justification) :

  `generic-api-key`, `app/config.py:8`, Corrigé, Clé API `PAPERVAULT_API_KEY` codée en dur remplacée par `os.getenv("PAPERVAULT_API_KEY", "")` ; clé à régénérer ou révoquer si elle était réelle.
  
## Jour 2 · Dépendances, image et IaC
- Nombre de CVE HIGH/CRITICAL avant / après (trivy fs, trivy image) :
- Exceptions déclarées (.trivyignore) et justification :
- Contrôles Checkov en échec avant / après, suppressions justifiées :

## Jour 3 · DAST, SBOM et pipeline complet
- Alertes ZAP avant / après :
- SBOM : nombre de composants, dont transitifs ; composant le plus surprenant :
- Branche piège : quel job a arrêté chaque faille ?
- Mini-audit : non-conformités trouvées et corrections proposées :
