#!/usr/bin/env bash
# Запуск тесту навантаження однією командою.
#   ./loadtest/run.sh                      # адреса береться з terraform output
#   VUS=80 LABEL=cache ./loadtest/run.sh   # інша кількість VU і назва прогону
set -euo pipefail
cd "$(dirname "$0")/.."

BASE_URL="${BASE_URL:-$(terraform -chdir=terraform output -raw app_url)}"
VUS="${VUS:-60}"
LABEL="${LABEL:-run-$(date +%H%M)}"
mkdir -p loadtest/results

echo "Тест: $BASE_URL, VU=$VUS, мітка=$LABEL, старт $(date -u +%H:%M:%SZ)"
echo "{\"label\":\"$LABEL\",\"start_utc\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" > "loadtest/results/$LABEL.start.json"

k6 run -e BASE_URL="$BASE_URL" -e VUS="$VUS" -e LABEL="$LABEL" loadtest/cars.js

echo "{\"label\":\"$LABEL\",\"end_utc\":\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" > "loadtest/results/$LABEL.end.json"
