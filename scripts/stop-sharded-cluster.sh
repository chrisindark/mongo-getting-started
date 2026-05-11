#!/usr/bin/env bash
#
# Stop the local sharded cluster started by start-sharded-cluster.sh.
# Sends shutdown via mongosh first (clean), then falls back to killing
# any remaining mongod / mongos processes that match our ports.

set -euo pipefail

PORTS=(27017 27018 27016 27019)

shutdown_via_mongosh() {
  local port="$1"
  if ! command -v mongosh >/dev/null 2>&1; then
    return 1
  fi
  echo ">> attempting graceful shutdown on :${port}"
  mongosh --quiet --port "${port}" --eval '
    try { db.getSiblingDB("admin").shutdownServer(); } catch (e) {}
  ' >/dev/null 2>&1 || true
}

for port in "${PORTS[@]}"; do
  shutdown_via_mongosh "${port}"
done

# Fallback: kill anything still bound to our ports.
for port in "${PORTS[@]}"; do
  pid="$(lsof -ti tcp:"${port}" || true)"
  if [[ -n "${pid}" ]]; then
    echo ">> killing leftover process on :${port} (pid=${pid})"
    kill "${pid}" || true
  fi
done

echo "Sharded cluster stopped."
