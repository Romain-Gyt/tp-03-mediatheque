# Réservation refusée car document disponible en rayon -> 409
POST {{base}}/api/reservations
{ "adherent": "A-0002", "document": "V-00001" }
HTTP 409
[Asserts]
jsonpath "$.erreur" exists

# Réservation sur un document inconnu -> 404
POST {{base}}/api/reservations
{ "adherent": "A-0002", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Réservation nominale sur un document déjà emprunté -> 201
POST {{base}}/api/reservations
{ "adherent": "A-0002", "document": "L-00001" }
HTTP 201
[Captures]
adherent_reserve: jsonpath "$.adherent"
document_reserve: jsonpath "$.document"
date_reservation: jsonpath "$.dateReservation"
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00001"
jsonpath "$.statut" == "EN_ATTENTE"
jsonpath "$.dateReservation" exists
jsonpath "$.dateLimiteRetrait" == null

# Double réservation par le même adhérent -> 409
POST {{base}}/api/reservations
{ "adherent": "{{adherent_reserve}}", "document": "{{document_reserve}}" }
HTTP 409
[Asserts]
jsonpath "$.erreur" exists

# Chaînage : consultation des réservations de l'adhérent capturé -> 200
GET {{base}}/api/adherents/{{adherent_reserve}}/reservations
HTTP 200
[Asserts]
jsonpath "$" count == 1
jsonpath "$[0].adherent" == "{{adherent_reserve}}"
jsonpath "$[0].document" == "{{document_reserve}}"
jsonpath "$[0].statut" == "EN_ATTENTE"
jsonpath "$[0].dateReservation" == "{{date_reservation}}"
jsonpath "$[0].dateLimiteRetrait" == null

# Consultation des réservations d'un adhérent inconnu -> 404
GET {{base}}/api/adherents/A-9999/reservations
HTTP 404
[Asserts]
jsonpath "$.erreur" exists