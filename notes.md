# Notes — TP 3 (API Médiathèque)

## MED-301 - Démarrer l'API et l'appeler
- Mise en place du premier test fonctionnel Hurl dans `tests-api/health.hurl` vérifiant que `GET /health` répond en HTTP 200, avec un en-tête `Content-Type` JSON (`application/json`) et `"status": "UP"`.

## MED-302 - Tester l'API à partir du contrat
- Écart trouvé entre `docs/API.md` et `ServeurApi.java` : lors d'un refus métier sur `POST /api/reservations` (`ReservationRefuseeException`), l'API renvoyait HTTP `200 OK` avec un corps `{"erreur": ...}` au lieu de `409 Conflict`.
- Correction : remplacement du code `200` par `409` dans `ServeurApi#reserver`. Côté portail (qui se base uniquement sur le code HTTP), un refus de réservation était interprété à tort comme une réservation acceptée.
- Couverture Hurl : tests nominaux et d'erreur (`400`, `404`, `409`) ajoutés dans `documents.hurl`, `emprunts.hurl` et `reservations.hurl`, incluant le chaînage de requêtes via `[Captures]`.