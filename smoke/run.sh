#!/usr/bin/env bash
# End-to-end smoke: start a pinned Apache IoTDB with the REST service enabled, run the live
# crown test against it, then tear everything down. Nothing is mocked and no server is skipped.
#
# Usage:  smoke/run.sh        # REST on 18080
#         IOTDB_REST_PORT=18081 smoke/run.sh
# Requires: docker with the compose plugin, python env created by the README Build step.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
repo_root=$(cd "$here/.." && pwd)
image=${IOTDB_IMAGE:-apache/iotdb:2.0.12-standalone}
port=${IOTDB_REST_PORT:-18080}
project=${SMOKE_PROJECT:-iotdb-smoke-crown}
tmp=$(mktemp -d)

compose() {
  IOTDB_IMAGE="$image" IOTDB_CONF_FILE="$tmp/iotdb-system.properties" IOTDB_REST_PORT="$port" \
    docker compose -p "$project" -f "$here/docker-compose.yml" "$@"
}
cleanup() {
  compose down -v --remove-orphans >/dev/null 2>&1 || true
  rm -rf "$tmp"
}
trap cleanup EXIT

echo "==> image: $image"
docker run --rm --entrypoint cat "$image" /iotdb/conf/iotdb-system.properties > "$tmp/iotdb-system.properties"
printf '\n# Added by smoke/run.sh: expose the REST service on 18080.\nenable_rest_service=true\nrest_service_port=18080\n' >> "$tmp/iotdb-system.properties"

echo "==> starting IoTDB, REST on host port $port"
compose up -d

ready=0
for _ in $(seq 1 90); do
  if curl -fsS -m 2 -u root:root -X POST "http://127.0.0.1:$port/rest/v2/query" \
       -H 'Content-Type: application/json' -d '{"sql":"SHOW DATABASES"}' >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 2
done
if [ "$ready" != 1 ]; then
  echo 'IoTDB REST did not become ready; container logs follow' >&2
  compose logs --tail 40 >&2 || true
  exit 1
fi
echo '==> REST ready'

cd "$repo_root"
IOTDB_TEST_REST_PORT="$port" IOTDB_TEST_USER=root IOTDB_TEST_PASSWORD=root \
  ${PYTHON:-python3} -m pytest -q test_iotdb.py -k live_crown_model
echo '==> smoke passed'
