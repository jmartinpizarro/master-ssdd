#!/usr/bin/env bash
set -eu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROGRAM="${PROGRAM:-$SCRIPT_DIR/practica}"
PLATFORM="${PLATFORM:-$SCRIPT_DIR/platform-cluster.xml}"
OUTPUT="${OUTPUT:-$SCRIPT_DIR/resultados.csv}"
REPETITIONS="${REPETITIONS:-30}"

REPARTOS=(aleatorio ciclico sqf 2random 2rrrandom)
POLITICAS=(fcfs)            # añadir sjf y ljf cuando estén hechas
RATES=(0.2 0.5 0.7 0.9)

if [[ ! -x "$PROGRAM" ]]; then
    printf 'Error: no existe un ejecutable en %s\n' "$PROGRAM" >&2
    printf 'Compila primero con: make\n' >&2
    exit 1
fi

if [[ ! -f "$PLATFORM" ]]; then
    printf 'Error: no existe la plataforma %s\n' "$PLATFORM" >&2
    exit 1
fi

echo "reparto,politica,lambda,repeticion,tiempo_medio,tamano_medio_cola,tareas_medias_sistema,tareas" > "$OUTPUT"

for reparto in "${REPARTOS[@]}"; do
  for politica in "${POLITICAS[@]}"; do
    for rate in "${RATES[@]}"; do
      for ((run = 1; run <= REPETITIONS; run++)); do
        printf 'Ejecutando lambda=%s, repeticion=%d/%d\n' "$rate" "$run" "$REPETITIONS"
        # la última línea de la salida tiene los resultados; la semilla es $run
        metrics="$("$PROGRAM" "$PLATFORM" "$rate" "$reparto" "$politica" "$run" | awk 'END { if (NF == 4) print $1 "," $2 "," $3 "," $4 }')"
        if [[ -z "$metrics" ]]; then
          echo "Error en $reparto $politica lambda=$rate repeticion=$run" >&2
          exit 1
        fi
        echo "$reparto,$politica,$rate,$run,$metrics" >> "$OUTPUT"
      done
    done
  done
done
echo "Resultados guardados en $OUTPUT"