#!/usr/bin/env bash
# Скачивает Swagger и сравнивает с порталом. Запуск из корня репозитория.
#   run.sh <папка>            отчёт в <папка>/report.txt
#   run.sh <папка> --accept   то же и записать отчёт как новый список известных расхождений
set -euo pipefail
out="$1"; mkdir -p "$out"; : > "$out/report.txt"
while read -r key url; do
  curl -fsS --retry 3 --retry-delay 10 --max-time 60 -o "$out/$key.yaml" "$url"
  perl tools/swagger-check/compare.pl "$key" "$out/$key.yaml" >> "$out/report.txt"
  echo >> "$out/report.txt"
done <<'L'
b2b https://transaction.uat.agg.bet/b2b-swagger/b2bapi.swagger.yaml
aggr https://transaction.uat.agg.bet/aggr-swagger/aggrapi.swagger.yaml
mancala https://transaction.uat.softgga.dev/b2b-swagger/b2bapi.swagger.yaml
L
if [ "${2:-}" = "--accept" ]; then cp "$out/report.txt" tools/swagger-check/known.txt; fi
