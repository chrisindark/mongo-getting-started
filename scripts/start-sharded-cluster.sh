#!/usr/bin/env bash
#
# Start a minimal local MongoDB sharded cluster on macOS.
#
# Topology (single-node replica sets, all on localhost):
#   - configReplSet: 1 config server on :27019
#   - shard1:        1 shard server  on :27018
#   - shard2:        1 shard server  on :27016
#   - mongos router: on :27017
#
# Data directories live under ${DATA_ROOT:-/opt/homebrew/var}.
# Logs live under ${LOG_ROOT:-./logs}.
#
# After this script finishes, follow the "Initialise the replica sets"
# steps in docs/sharded-cluster-local.md to call rs.initiate(...) and
# sh.addShard(...).

set -euo pipefail

DATA_ROOT="${DATA_ROOT:-/opt/homebrew/var}"
LOG_ROOT="${LOG_ROOT:-./logs}"

mkdir -p "${LOG_ROOT}"

start_mongod() {
  local role="$1"     # configsvr | shardsvr
  local rs="$2"       # replSet name
  local dbpath="$3"
  local port="$4"
  local logfile="${LOG_ROOT}/$(basename "${dbpath}").log"

  mkdir -p "${dbpath}"
  echo ">> starting mongod ${role} ${rs} on :${port} (dbpath=${dbpath})"
  mongod \
    "--${role}" \
    --replSet "${rs}" \
    --dbpath "${dbpath}" \
    --port "${port}" \
    --bind_ip localhost \
    --fork \
    --logpath "${logfile}"
}

# 1. config server replica set (single-node)
start_mongod configsvr configReplSet \
  "${DATA_ROOT}/mongodb-sharded-configserver-1" 27019

# 2. shard replica sets (single-node each)
start_mongod shardsvr shard1 \
  "${DATA_ROOT}/mongodb-sharded-shard-1" 27018
start_mongod shardsvr shard2 \
  "${DATA_ROOT}/mongodb-sharded-shard-2" 27016

# 3. mongos router
echo ">> starting mongos on :27017"
mongos \
  --configdb "configReplSet/localhost:27019" \
  --bind_ip localhost \
  --port 27017 \
  --fork \
  --logpath "${LOG_ROOT}/mongos.log"

cat <<'NEXT'

Sharded cluster processes are up.

Next steps (run manually — see docs/sharded-cluster-local.md):

  mongosh --port 27019
  > rs.initiate({ _id: "configReplSet", configsvr: true,
                  members: [{ _id: 0, host: "localhost:27019" }] })

  mongosh --port 27018
  > rs.initiate({ _id: "shard1",
                  members: [{ _id: 0, host: "localhost:27018" }] })

  mongosh --port 27016
  > rs.initiate({ _id: "shard2",
                  members: [{ _id: 0, host: "localhost:27016" }] })

  mongosh --port 27017
  > sh.addShard("shard1/localhost:27018")
  > sh.addShard("shard2/localhost:27016")
  > sh.status()

To stop everything: ./scripts/stop-sharded-cluster.sh
NEXT
