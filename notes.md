# Notes — TP 3 (API Médiathèque)

## MED-301 - Démarrer l'API et l'appeler
- Mise en place du premier test fonctionnel Hurl dans `tests-api/health.hurl` vérifiant que `GET /health` répond en HTTP 200, avec un en-tête `Content-Type` JSON (`application/json`) et `"status": "UP"`.

## MED-302 - Tester l'API à partir du contrat
- Écart trouvé entre `docs/API.md` et `ServeurApi.java` : lors d'un refus métier sur `POST /api/reservations` (`ReservationRefuseeException`), l'API renvoyait HTTP `200 OK` avec un corps `{"erreur": ...}` au lieu de `409 Conflict`.
- Correction : remplacement du code `200` par `409` dans `ServeurApi#reserver`. Côté portail (qui se base uniquement sur le code HTTP), un refus de réservation était interprété à tort comme une réservation acceptée.
- Couverture Hurl : tests nominaux et d'erreur (`400`, `404`, `409`) ajoutés dans `documents.hurl`, `emprunts.hurl` et `reservations.hurl`, incluant le chaînage de requêtes via `[Captures]`.

## MED-303 - Les tests API dans la CI
- Ajout du job `tests-api` (dépendant de `tests-unitaires`, exécuté sur `ubuntu-24.04` pour la compatibilité `libxml2.so.2` de Hurl 8.1.0).
- Installation de Hurl en version figée (`8.1.0`) pour garantir des builds reproductibles, démarrage de `mediatheque-api.jar` en arrière-plan avec attente active sur `/health` (60 s max), puis lancement de `tests-api/`.
- Affichage automatique de `api.log` en cas d'échec (`if: failure()`) et publication systématique (`if: always()`) des rapports JUnit et HTML en artefact `hurl-report`.

## MED-304 - « Ça rame le samedi »
- Cause identifiée : `Catalogue#rechercherParTitre` était `synchronized` (sérialisant les 20 recherches concurrentes en file d'attente) et recalculait `Normalizer.normalize(...).replaceAll("\\p{M}", "")` sur les ~100 000 documents à chaque requête.
- Correction : remplacement de l'`ArrayList` synchronisée par une `CopyOnWriteArrayList` (lecture sans verrou tout en restant thread-safe lors d'ajouts concurrents), pré-calcul du titre normalisé à l'insertion et compilation unique du `Pattern`.
- Mesures JMeter :
    - Avant correction : 1 usager → P95 = **45,45 ms**, débit = **22,57 req/s** ; 20 usagers → P95 = **876,95 ms**, débit = **23,49 req/s**.
    - Après correction : 1 usager → P95 = **5,90 ms**, débit = **169,49 req/s** ; 20 usagers → P95 = **4,00 ms**, débit = **514,40 req/s**.
- Débrief : le test Hurl unitaire (`duration < 300`) n'a rien détecté car un usager isolé met ~45 ms ; le goulot ne se manifeste que sous concurrence. Par ailleurs, une mesure de performance sur un runner GitHub mutualisé reste indicative (bruit CPU des voisins), utile pour détecter une grosse régression mais pas pour remplacer un environnement dédié.