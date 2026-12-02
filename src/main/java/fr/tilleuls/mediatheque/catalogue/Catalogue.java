package fr.tilleuls.mediatheque.catalogue;

import fr.tilleuls.mediatheque.model.Document;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.regex.Pattern;

/**
 * Le catalogue des documents de la médiathèque.
 */
public class Catalogue {

    private static final Pattern ACCENTS = Pattern.compile("\\p{M}");

    private record EntreeCatalogue(Document document, String titreNormalise) {
    }

    private final List<EntreeCatalogue> entrees = new CopyOnWriteArrayList<>();
    private final Map<String, Document> parCode = new ConcurrentHashMap<>();

    public void ajouter(Document document) {
        entrees.add(new EntreeCatalogue(document, sansAccents(document.titre())));
        parCode.put(document.code(), document);
    }

    public Optional<Document> parCode(String code) {
        return Optional.ofNullable(parCode.get(code));
    }

    /**
     * Recherche par titre, sans tenir compte des majuscules ni des accents.
     *
     * @return au plus {@code maximum} documents, dans l'ordre du catalogue
     */
    public List<Document> rechercherParTitre(String texte, int maximum) {
        String recherche = sansAccents(texte);
        List<Document> resultats = new ArrayList<>();
        for (EntreeCatalogue entree : entrees) {
            if (entree.titreNormalise().contains(recherche)) {
                resultats.add(entree.document());
                if (resultats.size() == maximum) {
                    break;
                }
            }
        }
        return resultats;
    }

    public int taille() {
        return entrees.size();
    }

    static String sansAccents(String texte) {
        String decompose = Normalizer.normalize(texte, Normalizer.Form.NFD);
        return ACCENTS.matcher(decompose).replaceAll("").toLowerCase(Locale.ROOT);
    }
}