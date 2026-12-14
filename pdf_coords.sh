#!/usr/bin/env bash
# Liste chaque mot d'une page PDF avec ses coordonnées (en points,
# origine en haut à gauche), au format "0508.43 0095.13 mot".
# Usage : ./pdf_coords.sh document.pdf [page]
# Nécessite pdftotext (paquet poppler-utils).
#
# Attention : ces valeurs servent à repérer une position. Elles peuvent
# différer légèrement de celles produites par la conversion Docubase.

if [ $# -lt 1 ]; then
  echo "Usage : $0 document.pdf [page]" >&2
  exit 1
fi

pdf=$1; page=${2:-1}

pdftotext -bbox -f "$page" -l "$page" "$pdf" - \
  | grep '<word ' \
  | sed -E 's/.*xMin="([0-9.]+)" yMin="([0-9.]+)"[^>]*>(.*)<\/word>.*/\1 \2 \3/' \
  | LC_ALL=C awk '{ x = $1; y = $2; $1 = ""; $2 = ""; sub(/^  /, ""); printf "%07.2f %07.2f %s\n", x, y, $0 }'
