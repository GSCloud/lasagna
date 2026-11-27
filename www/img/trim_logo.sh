#!/bin/bash

# Kontrola vstupních parametrů
if [ -z "$1" ]; then
    echo "Použití: $0 <vstup.png> [vystup.png] [margin_px]"
    exit 1
fi

INPUT="$1"
OUTPUT="${2:-${INPUT%.*}_512.png}" # Výchozí název: puvodni_nazev_512.png
MARGIN="${3:-64}" # Výchozí odsazení od okrajů: 40 px
SIZE=512

# Výpočet maximální vnitřní plochy pro logo po odečtení marginu z obou stran
INNER_SIZE=$((SIZE - 2 * MARGIN))

if [ "$INNER_SIZE" -le 0 ]; then
    echo "Chyba: Margin ($MARGIN px) je příliš velký pro cílovou velikost ${SIZE}x${SIZE} px."
    exit 1
fi

# 1. Získání barvy pixelu v levém horním rohu (0,0) včetně alfa kanálu (průhlednosti)
BG_COLOR=$(convert "$INPUT" -format "%[pixel:p{0,0}]" info:)

# 2. Ořez (trim), změna velikosti s zachováním poměru stran a vložení na střed
convert "$INPUT" \
    -trim +repage \
    -resize "${INNER_SIZE}x${INNER_SIZE}" \
    -background "$BG_COLOR" \
    -gravity center \
    -extent "${SIZE}x${SIZE}" \
    "$OUTPUT"

echo "Hotovo: $OUTPUT (pozadí: $BG_COLOR, margin: ${MARGIN}px)"
