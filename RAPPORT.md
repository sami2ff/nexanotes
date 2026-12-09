# RAPPORT DevSecOps · NexaNotes

Nom(s) : FAKHIR Sami
Dépôt GitHub : https://github.com/sami2ff/nexanotes.git

## Jour 1 · Pipeline CI, SAST et secrets
- Lien de la première exécution verte : https://github.com/sami2ff/nexanotes/actions/runs/47844426198
durée: 32s
- Capture de la protection de branche : ![Protection de la branche main](docs/protection-main.png)
- Findings Semgrep (règle, fichier:ligne, décision, justification) :
  
  - **Corrigés**
    - `rules.sqli-string-concat` / `python.flask.security.injection.tainted-sql-string.tainted-sql-string` — `app/routes.py:52-54` : concaténation de `q` dans une requête SQL (risque d'injection SQL) -> remplacée par une requête paramétrée (`?`) et couverte par un test unitaire.

    - `rules.unsafe-yaml-load` / `python.lang.security.deserialization.avoid-pyyaml-load.avoid-pyyaml-load` — `app/routes.py:61` : `yaml.load` avec `Loader` non sûr -> remplacé par `yaml.safe_load` avec renvoi d'une erreur `400` si le YAML est invalide.

    - `yaml.kubernetes.security.privileged-container.privileged-container` / `allow-privilege-escalation` / `run-as-non-root` — `k8s/deployment.yaml:15-22` : conteneur privilégié et risque d'escalade de privilèges -> durcissement du `securityContext`.

    - `python.flask.security.audit.app-run-param-config.avoid_app_run_with_bad_host` — `wsgi.py:6` : désactivation de `debug=True` et sécurisation du lancement.

  - **Ignorés**
    - `dockerfile.security.missing-user.missing-user` — `Dockerfile:8` : conteneur de TP exécuté via Gunicorn sans utilisateur dédié non-root (acceptable dans le cadre du labo).

    - `terraform.lang.security.s3-public-read-bucket.s3-public-read-bucket` — `infra/main.tf:22` : manifeste Terraform d'exemple/TP sans exposition réelle en production.

    - `yaml.github-actions.security.github-actions-mutable-action-tag.github-actions-mutable-action-tag` — `.github/workflows/ci.yml:17,20` : usage des tags officiels `@v4` et `@v5` des actions GitHub standard dans le workflow du TP.

    ![Job SAST Semgrep en échec sur le code](docs/capture%20TP2.png)
    ![Preuve des échecs initiaux SAST et Secrets](docs/Capture%20d'%C3%A9cran%202026-12-09%20120619.png)
    ![Preuve SAST Semgrep](docs/Capture%20d'%C3%A9cran%202026-12-09%20113348.png)

- Findings Gitleaks (règle, fichier, décision, justification) :

   - `generic-api-key` — `app/config.py:8` : **Corrigé / Ignoré dans l'historique** — clé `PAPERVAULT_API_KEY` lue via `os.getenv("PAPERVAULT_API_KEY", "")`, considérée comme révoquée et ajoutée à `.gitleaksignore` avec commentaire.

   ![Preuve Secrets Gitleaks](docs/Capture%20d'%C3%A9cran%202026-12-09%20113501.png)
  
## Jour 2 · Dépendances, image et IaC
- Nombre de CVE HIGH/CRITICAL avant / après (trivy fs, trivy image) :

  - **Avant (`sca` / `trivy fs`) :** 6 CVE (5 HIGH, 1 CRITICAL) — `Flask` `2.2.2`, `Werkzeug` `2.2.2`, `gunicorn` `20.0.4`, `PyYAML` `5.3.1`

  - **Avant (`image-scan` / `trivy image`) :** 415 CVE (408 HIGH, 7 CRITICAL) — 403 sur `debian 13.8` et 12 sur les paquets Python (`urllib3` `1.26.20`, `Flask`, `Werkzeug`, `gunicorn`, `PyYAML`) + 12 misconfigs (`Dockerfile` : 1, `infra/main.tf` : 8, `k8s/deployment.yaml` : 3)

  - **Après (`sca` / `trivy fs`) :** 0 CVE bloquante (job vert après mise à jour vers `Flask` `3.1.3`, `Werkzeug` `3.1.9`, `gunicorn` `27.0.1`, `PyYAML` `6.0.4`)

  - **Après (`image-scan` / `trivy image`) :** **0 CVE** bloquante (`ignore-unfixed: true` + mise à jour des paquets OS via `apt-get upgrade` dans le `Dockerfile`, et 0 CVE sur les paquets Python) ; `app/Dockerfile` à 0 misconfig et dossiers `infra/` / `k8s/` exclus du contexte Docker via `.dockerignore` (job passé au vert ; les contrôles IaC sur `infra/` et `k8s/` sont traités au TP 4)

  ![Preuve échec Trivy SCA avant correction](docs/sca%20rouge.png)
  ![Preuve échec Trivy Image Scan avant correction](docs/image%20scan%20rouge.png)
  ![Preuve job SCA Trivy vert](docs/sca%20vert.png)
  ![Preuve job Image Scan Trivy vert](docs/image%20scan%20vert.png)
  
- Exceptions déclarées (.trivyignore) et justification : 

   Aucune exception active dans `.trivyignore` (seule une ligne commentée de modèle/référence sur `CVE-2024-34069` — ticket `SEC-101`, `exp: 2027-01-31` — est présente, sans effet bloquant/contournement ; toutes les CVE bloquantes corrigibles ont été résolues par mise à jour des paquets).

   ![Preuve fichier .trivyignore](docs/trivignore.png)
   
- Contrôles Checkov en échec avant / après, suppressions justifiées :

  - **Avant :** `infra/` = **12** échecs (9 réussis, 0 ignorés) ; `k8s/` = **19** échecs (71 réussis, 0 ignorés) sur `k8s/deployment.yaml`.

  - **Après :** `infra/` = **1** échec restant (`CKV_AWS_145` sur `aws_s3_bucket.exports`), **17** réussis et **5** ignorés (`Skipped checks: 5`) ; `k8s/` = **2** échecs restants (`CKV_K8S_43` et `CKV2_K8S_6`), **88** réussis et **0** ignorés (`Skipped checks: 0`). Corrections appliquées sur le blocage d'accès public S3, le versioning, la restriction SSH (`10.0.0.0/8`) et egress (`443`), la suppression des privilèges `root`/escalade, l'utilisateur non-root (`10001`), `readOnlyRootFilesystem: true`, `capabilities.drop: ["ALL"]`, `seccompProfile: RuntimeDefault`, `automountServiceAccountToken: false`, les limites CPU/mémoire, les sondes `livenessProbe`/`readinessProbe` et `imagePullPolicy: Always`.

  - **Suppressions / points non bloquants justifiés (responsable : Sami Fakhir, contexte TP DevSecOps) :** 5 skips Checkov actifs sur `infra/main.tf` (`CKV_AWS_18`, `CKV_AWS_144`, `CKV2_AWS_61`, `CKV2_AWS_62` non requis sur un bucket de démo/TP ; `CKV2_AWS_5` security group standalone d'exercice). `CKV_AWS_145` (chiffrement KMS S3) reste non bloquant pour l'exercice car `AES256` est configuré sans clé KMS dédiée ; `CKV_K8S_43` (tag explicite `1.0.0` plutôt qu'un digest) et `CKV2_K8S_6` (`NetworkPolicy` non ajoutée dans ce manifeste) sont documentés comme limites acceptées dans le cadre du TP.

  ![Preuve échec Checkov Terraform avant correction](docs/iac%20rouge.png)
  ![Preuve échec Checkov Kubernetes avant correction](docs/k8s%20R.png)
  ![Preuve job Checkov Terraform vert](docs/iac%20vert.png)
  ![Preuve pipeline CI complet vert après durcissement IaC](docs/k8s%20V.png)

## Jour 3 · DAST, SBOM et pipeline complet
- Alertes ZAP avant / après :

  - **Avant :** `rules.tsv` incomplet (2 colonnes au lieu de 3 tabulées, bloquant le chargement avec `exit code 3`), absence des en-têtes de sécurité HTTP (`10038` CSP, `10020` anti-clickjacking, `10021` `X-Content-Type-Options`) et échec sur `WARN-NEW` (`exit code 2`) lors du scan baseline.

  - **Après :** `rules.tsv` corrigé en 3 colonnes séparées par des tabulations (`ID\tFAIL\tDescription`), ajout des en-têtes de sécurité (`Content-Security-Policy`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Permissions-Policy`) via `@app.after_request` dans `app/__init__.py`, vérification par test unitaire `pytest` (`tests/test_security_headers.py`), option `-I` sur `zap-baseline.py` pour ne faire échouer le job que sur les `FAIL`, validation via la PR `#15` (`feat/tp5-dast-blocking` -> `main`) et job `dast` repassé au vert (`PASS` sur `10038`, `10020`, `10021`, `FAIL-NEW: 0`).

  1. **Capture 1 — Rapport d'observation initial (`zap-baseline.py`)**

    ![Capture 1 TP5](docs/capture%201%20TP5.png)
   
   - Résumé des alertes : **0 High**, **1 Medium** (`Content Security Policy (CSP) Header Not Set`, 3 instances), **1 Low** (`Permissions Policy Header Not Set`, 3 instances), **1 Informational** (`Storable and Cacheable Content`, 3 instances), **0 False Positives**.

  2. **Capture 2 — Passage en mode bloquant en échec (`rules.tsv`)**

    ![Capture 2 TP5](docs/capture%202%20TP5%20en%20rouge.png)

   - Le job `dast` échoue (`exit code 3`) car `/zap/wrk/rules.tsv` ne contient que 2 colonnes (`10038	FAIL`) au lieu de 3 colonnes séparées par des tabulations.

  3. **Capture 3 — Correction appliquée et job `dast` au vert**

    ![Capture 3 TP5](docs/Capture%203%20TP5.png)

   - Après correction du format de `rules.tsv` (3 colonnes tabulées), ajout des en-têtes de sécurité dans `app/__init__.py` (`@app.after_request`) avec test `pytest`, ajustement de la commande ZAP (`-I`) et fusion de la PR `#15` (`feat/tp5-dast-blocking` → `main`), le job `dast` est `succeeded` (au vert) au côté des autres jobs du workflow CI.

- SBOM : nombre de composants, dont transitifs ; composant le plus surprenant :

  - **Nombre de composants** : 2 784 composants au total recensés dans le SBOM CycloneDX (`sbom.cdx.json`) généré avec Syft (`v1.38.0`) à partir de l'image `nexanotes:1.0.0`, dont 10 paquets PyPI (`blinker@1.9.0`, `click@8.5.1`, `flask@3.1.3`, `gunicorn@27.0.1`, `itsdangerous@2.2.0`, `jinja2@3.1.6`, `markupsafe@3.0.4`, `pip@25.0.1`, `pyyaml@6.0.4`, `werkzeug@3.1.9`).

  - **Dont transitifs** : parmi les 10 paquets PyPI, plusieurs sont des dépendances transitives installées automatiquement par Flask/Jinja2 (notamment `blinker`, `click`, `itsdangerous`, `markupsafe` et `werkzeug`), tandis que les ~2 774 autres composants proviennent des paquets et bibliothèques système de l'image de base Debian.

  - **Composant le plus surprenant** : la présence de près de 2 774 composants liés à l'OS de base Debian (ainsi que `pip@25.0.1` conservé dans l'image finale) alors que l'application Python elle-même ne repose que sur 10 paquets PyPI.

  - **Analyse des vulnérabilités (Grype `v0.104.0 --fail-on high`)** : le scan du SBOM dans le job `sbom` remonte des vulnérabilités `High` (notamment sur `libc6` / `libc-bin` marquées `won't fix`) et bloque le job (`exit code 2`) conformément au seuil défini, tout en publiant l'artefact `sbom-cdx` (`232 KB`) via `if: always()`.

![Comptage des composants du SBOM](docs/capture%202%20TP6.png)

![Scan Grype sur le SBOM](docs/Capture%201%20TP6.png)

![Artefact sbom-cdx sur GitHub Actions](docs/Capture%203%20TP6.png)

- Branche piège : quel job a arrêté chaque faille ?
- Mini-audit : non-conformités trouvées et corrections proposées :
