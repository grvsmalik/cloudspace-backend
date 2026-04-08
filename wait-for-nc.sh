#!/bin/bash
# wait-for-nc.sh — Poll Nextcloud status endpoint until ready
set -e

NC_URL="${NC_URL:-https://localhost}"
INTERVAL="${INTERVAL:-10}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-60}"

echo "Waiting for Nextcloud at ${NC_URL}/status.php ..."

attempt=0
while [ $attempt -lt $MAX_ATTEMPTS ]; do
  HTTP_CODE=$(curl -sk -o /dev/null -w "%{http_code}" "${NC_URL}/status.php" 2>/dev/null || echo "000")
  if [ "$HTTP_CODE" = "200" ]; then
    echo "Nextcloud is ready (HTTP 200)."
    exit 0
  fi
  attempt=$((attempt + 1))
  echo "  Attempt ${attempt}/${MAX_ATTEMPTS} — HTTP ${HTTP_CODE}, retrying in ${INTERVAL}s ..."
  sleep "$INTERVAL"
done

echo "ERROR: Nextcloud did not become ready after $((MAX_ATTEMPTS * INTERVAL))s."
exit 1
