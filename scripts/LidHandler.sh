#!/bin/bash

# Definir nombres de monitores (CÁMBIALOS SI SON DISTINTOS)
INTERNAL="eDP-1"
EXTERNAL="HDMI-A-1"

# Comprobar estado de la tapa (LID)
# Algunos portátiles usan "LID0", otros "LID". Buscamos cualquiera.
if grep -q open /proc/acpi/button/lid/*/state; then
    # --- TAPA ABIERTA ---
    # Enciende portátil, configura TV como secundaria (opcional)
    hyprctl keyword monitor "$INTERNAL, preferred, auto, 1"
else
    # --- TAPA CERRADA ---
    # Apaga portátil, fuerza TV con escala 1.5
    hyprctl keyword monitor "$INTERNAL, disable"
    hyprctl keyword monitor "$EXTERNAL, preferred, auto, 1.5"
fi
