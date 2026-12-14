#!/usr/bin/env bash
# Trouve la ligne et la colonne d'un texte dans une page PDF (ou un .txt),
# et propose la règle SUB / SUBK correspondante pour Docubase.
#
# Usage : ./trouver_ligne_col.sh document.pdf "1/2" [page]
#         ./trouver_ligne_col.sh page.txt "1/2"
#
# Nécessite pdftotext de Poppler (pas Xpdf) pour les PDF.
# Attention : la grille de pdftotext -layout peut différer de celle de
# Docubase. Validez toujours la règle dans Docubase.

if [ $# -lt 2 ]; then
  echo "Usage : $0 document.pdf \"texte\" [page]" >&2
  exit 1
fi

fichier=$1; texte=$2; page=${3:-1}

if [[ "$fichier" == *.pdf || "$fichier" == *.PDF ]]; then
  contenu=$(pdftotext -layout -f "$page" -l "$page" "$fichier" - | tr -d '\f\r')
else
  contenu=$(tr -d '\f\r' < "$fichier")
fi

if [ -z "$contenu" ]; then
  echo "Aucun texte trouvé : le PDF est peut-être une image (scan)." >&2
  exit 1
fi

# LC_ALL en UTF-8 pour que les accents comptent pour 1 caractère
printf '%s\n' "$contenu" | LC_ALL=C.UTF-8 awk -v t="$texte" '
{
  ligne = $0; decal = 0
  while ((p = index(ligne, t)) > 0) {
    col = decal + p
    n++
    printf "Trouvé : ligne %d, colonne %d\n", NR, col
    printf "  Ligne    : [%s]\n", $0
    printf "  Règle SUB  : SUB(%d, %d, %d) = \"%s\"\n", NR, col, length(t), t
    printf "  Règle SUBK : SUBK(\"%s\", %d, 0, -%d) = \"%s\"\n\n", t, length(t), length(t), t
    decal = col
    ligne = substr(ligne, p + 1)
  }
}
END {
  if (n == 0) { print "Texte introuvable : [" t "]"; exit 1 }
  if (n > 1)  print "Attention : " n " occurrences sur la page. SUBK risque de prendre la mauvaise."
}'
