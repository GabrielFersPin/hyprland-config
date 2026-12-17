#!/bin/bash

# 1. Definir la carpeta y el nombre del archivo
DIR="$HOME/Desktop"
NAME="Captura_$(date +'%Y%m%d_%H%M%S').png"
FILE="$DIR/$NAME"

# 2. Crear la carpeta si no existe
if [ ! -d "$DIR" ]; then
    mkdir -p "$DIR"
fi

# 3. Hacer la captura, guardarla y copiarla al portapapeles
# Grim hace la foto, Slurp selecciona el área
grim -g "$(slurp)" "$FILE"

# 4. Si la captura se creó correctamente, copiarla al portapapeles y avisar
if [ -f "$FILE" ]; then
    wl-copy < "$FILE"
    notify-send "Captura Guardada" "Ubicación: $FILE" -i "$FILE"
fi
