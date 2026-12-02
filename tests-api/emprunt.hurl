# Corps mal formé (champ manquant) -> 400
POST {{base}}/api/emprunts
{ "adherent": "A-0002" }
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Adhérent inconnu -> 404
POST {{base}}/api/emprunts
{ "adherent": "A-9999", "document": "L-00002" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Document inconnu -> 404
POST {{base}}/api/emprunts
{ "adherent": "A-0002", "document": "X-99999" }
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Emprunt nominal d'un document disponible -> 201
POST {{base}}/api/emprunts
{ "adherent": "A-0002", "document": "L-00002" }
HTTP 201
[Asserts]
jsonpath "$.adherent" == "A-0002"
jsonpath "$.document" == "L-00002"
jsonpath "$.dateEmprunt" exists
jsonpath "$.dateRetourPrevue" exists

# Emprunt d'un document déjà emprunté -> 409
POST {{base}}/api/emprunts
{ "adherent": "A-0003", "document": "L-00002" }
HTTP 409
[Asserts]
jsonpath "$.erreur" exists