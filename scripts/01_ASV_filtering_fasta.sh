#!/bin/bash

# =============================================================================
# Equivalente bash del pipeline R: filtrado de ASVs y conversión a FASTA
# =============================================================================

# 1. Rutas
DATA_DIR="/home/pesai/MicrobeAtlas/data/01_mapseq_toy"
INPUT_FILE="${DATA_DIR}/final_table.tsv"
FILTERED_FILE="${DATA_DIR}/final_table_filtered.tsv"
FASTA_FILE="${DATA_DIR}/ASV.fasta"


# 2. Filtrar tabla y añadir asv_code
#    IMPORTANTE: el asv_code se asigna sobre la tabla ORIGINAL (antes de filtrar),
#    igual que en R con 1:nrow(asvtab) antes del filter().
#    Por eso usamos NR para numerar y guardamos en un array antes de imprimir.

awk '
BEGIN {
    FS  = "\t"
    OFS = "\t"
}

# --- Cabecera: detectar columnas e imprimir con asv_code al principio ---
NR == 1 {
    for (i = 1; i <= NF; i++) {
        if ($i == "bim1")   col_bim1   = i
        if ($i == "Order")  col_order  = i
        if ($i == "Family") col_family = i
    }
    # Verificar que se encontraron las columnas necesarias
    if (!col_bim1 || !col_order || !col_family) {
        print "ERROR: no se encontraron las columnas bim1, Order o Family" > "/dev/stderr"
        exit 1
    }
    print "asv_code", $0
    next
}

# --- Filas de datos: numerar según fila original, luego filtrar ---
{
    asv_code = sprintf("asv_%04d", NR - 1)   # NR-1 porque la cabecera es NR==1

    # Equivalente a: filter(bim1=="FALSE") & filter(Order!="Chloroplast") & filter(Family!="Mitochondria")
    if ($col_bim1   == "FALSE"       &&
        $col_order  != "Chloroplast" &&
        $col_family != "Mitochondria") {

        print asv_code, $0
    }
}
' "$INPUT_FILE" > "$FILTERED_FILE"

# 3. Generar FASTA a partir de la tabla filtrada
#    Col 1 = asv_code (header FASTA), Col 2 = secuencia ASV
awk -F'\t' 'NR > 1 { print ">" $1 "\n" $2 }' "$FILTERED_FILE" > "$FASTA_FILE"

