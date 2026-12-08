# Politique de sécurité — NexaNotes

## 1. Critères de blocage en CI
- **Dépendances (`sca` / `trivy fs`)** : toute vulnérabilité `CRITICAL` ou `HIGH` corrigeable (`ignore-unfixed: true`, `exit-code: "1"`) bloque le pipeline.
- **Image et configurations (`image-scan` / `trivy image`)** : toute vulnérabilité `CRITICAL` ou `HIGH` corrigeable, mauvaise configuration (`misconfig`) bloquante ou secret détecté bloque le pipeline.
- **Secrets et analyse statique** : tout secret détecté ou alerte de sécurité bloquante stoppe la validation.

## 2. Délais de correction par gravité
- **CRITICAL** : correction immédiate / sous 24 à 48 heures.
- **HIGH** : correction sous 7 jours (lorsqu'un correctif existe).
- **MEDIUM / LOW** : traitement planifié dans le backlog courant.

## 3. Gestion des exceptions
- Une exception n'est acceptable que si aucun correctif n'est disponible ou si une contrainte technique empêche la mise à jour immédiate.
- Toute exception doit être consignée (par exemple dans `.trivyignore`) avec : **identifiant CVE**, **justification**, **responsable**, **ticket** et **date d'expiration (`exp: AAAA-MM-JJ`)**.
- Chaque exception doit être validée et revue à son expiration.

## 4. Interdictions
- Commiter des secrets en clair (mots de passe, clés API, jetons).
- Désactiver ou ignorer un contrôle de sécurité sans justification ni validation.
- Poser une exception sans date d'expiration.