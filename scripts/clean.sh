#!/bin/bash
#
# scripts/clean.sh - delete only this project's docker containers, as named in docker-compose.yml,
#                    but not quote_api_*, quote_joomla_*, quote_wp_* etc. from the sibling projects
#
# MIT License, Copyright (c) 2007 - 2024 Heiko Lübbe
# Ruby on Rail web application https://www.zitat-service.de, see https://github.com/muhme/quote

COMPOSE_FILE="$(dirname "$0")/../docker-compose.yml"
NETWORK_NAME="quote_default"

# own container names, one per line
CONTAINERS=$(sed -n 's/^ *container_name: *\([A-Za-z0-9_.-]*\).*$/\1/p' "$COMPOSE_FILE")
if [ -z "$CONTAINERS" ]; then
  echo "*** Error: no container_name found in ${COMPOSE_FILE}" >&2
  exit 1
fi

echo '*** Remove following Docker containers'
docker ps -a --format '{{.Names}}' | grep -Fx "$CONTAINERS" | xargs -r docker rm -f

echo '*** Remove following Docker network'
if docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
  docker network rm "$NETWORK_NAME"
fi
