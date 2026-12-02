# Recherche nominale (insensible à la casse et aux accents)
GET {{base}}/api/documents?titre=miserables
HTTP 200
[Asserts]
header "Content-Type" contains "application/json"
jsonpath "$" count == 1
jsonpath "$[0].code" == "L-00001"
jsonpath "$[0].titre" == "Les Misérables"
jsonpath "$[0].type" == "LIVRE"
jsonpath "$[0].disponible" == false

# Recherche avec au plus 20 résultats
GET {{base}}/api/documents?titre=jardin
HTTP 200
[Asserts]
jsonpath "$" count == 20

# Recherche trop courte (< 3 caractères) -> 400
GET {{base}}/api/documents?titre=ab
HTTP 400
[Asserts]
jsonpath "$.erreur" exists

# Détail d'un document existant -> 200
GET {{base}}/api/documents/V-00001
HTTP 200
[Asserts]
jsonpath "$.code" == "V-00001"
jsonpath "$.titre" == "Le Voyage de Chihiro"
jsonpath "$.type" == "DVD"
jsonpath "$.disponible" == true

# Document inconnu -> 404
GET {{base}}/api/documents/X-99999
HTTP 404
[Asserts]
jsonpath "$.erreur" exists

# Recherche d'un titre absent (parcourt tout le catalogue) -> < 300 ms
GET {{base}}/api/documents?titre=germinal
HTTP 200
[Asserts]
jsonpath "$" count == 0
duration < 300