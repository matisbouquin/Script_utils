#!/usr/bin/env bash
# Simule la fonction SUBK de Docubase sur un fichier texte.
# Usage : ./subk.sh fichier.txt "clé" taille [décalage_lig] [décalage_col]
# Exemple : ./subk.sh page.txt "0508.43 0095.13" 3 0 2
#
# Hypothèse : décalage_col est compté depuis la fin de la clé
# (0 = caractère juste après la clé). Toutes les occurrences sont
# affichées, comme avec l'option M.

if [ $# -lt 3 ]; then
  echo "Usage : $0 fichier.txt \"clé\" taille [décalage_lig] [décalage_col]" >&2
  exit 1
fi

fichier=$1; cle=$2; taille=$3; dlig=${4:-0}; dcol=${5:-0}

# LC_ALL en UTF-8 pour que les accents (é, °) comptent pour 1 caractère
LC_ALL=C.UTF-8 awk -v cle="$cle" -v taille="$taille" -v dlig="$dlig" -v dcol="$dcol" '
{ lignes[NR] = $0 }
END {
  trouve = 0
  for (i = 1; i <= NR; i++) {
    p = index(lignes[i], cle)
    if (p > 0) {
      trouve = 1
      cible = i + dlig
      debut = p + length(cle) + dcol
      printf "clé ligne %d col %d -> [%s]\n", i, p, substr(lignes[cible], debut, taille)
    }
  }
  if (!trouve) { print "Clé introuvable : [" cle "]"; exit 1 }
}' "$fichier"
