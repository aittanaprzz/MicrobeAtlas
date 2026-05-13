#!/bin/bash

# SCRIPT DE DESCARGA AUTOMÁTICA Y DESCOMPRESIÓN POR CARPETAS
# Este script toma un archivo en formato .txt y formato tabular donde la primera columna contiene
# los links de descarga y la segunda columna (NAME) contiene los idetificadores de las subcarpetas
# Trsa finalizar la descarga, descomprime los archivos de las subcarpetas manteniendo el .gz.


# 0. Definición de variables y rutas
FILES_FILE="../data/links.txt"
OUT_DIR="../data/00_data_downaload"

mkdir -p "$OUT_DIR"


# 1. Verificación de que el archivo existe
if [ ! -f "$FILES_FILE" ]; then
    echo "$FILES_FILE does not exist"
    exit 1
fi

# 2. Leer archivo linea por línea
# 2.1. Identificar comentarios y líneas vacías
while read -r URL NAME; do
    if [[ "$URL" == "#" || -z "$URL" ]]; then
        continue
    fi

    # 2.2. Directorios finales
    FINAL_DIR="$OUT_DIR/$NAME"
    mkdir -p "$FINAL_DIR"

    # 3. Descarga de los datos
    echo "Descargando carpeta $NAME:" 
    wget "$URL" -P "$FINAL_DIR" -c

done < "$FILES_FILE"

echo "Descarga completada."

# 4. Descompresión de archivos
# 4.1. comprobaciones previas
if [ ! -d "$OUT_DIR" ]; then
    echo "No existe el directorio $OUT_DIR" 
    exit 1
fi

# 4.2. Descomprimir
for dir in "$OUT_DIR"/*; do
    if [ -d "$dir" ]; then
        echo "Descomprimiendo archivos en: $dir"
        find "$dir" -name "*.gz" -exec gunzip -k {} \;

    elif [ -f "$dir" ]; then
        echo "Cuidado! Se encontró el archivo $dir suelto en la carpeta"
    else
        echo "No se ha descargado correctamente" 
    fi
done
