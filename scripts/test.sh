#!/bin/bash
#
# scripts/test.sh - running mini tests and system tests
#
# source .bashrc to set $DEEPL_API_KEY
#
# MIT License, Copyright (c) 2007 - 2026 Heiko Lübbe
# Ruby on Rail web application https://www.zitat-service.de, see https://github.com/muhme/quote

# stop on first failure and exit with its error code
set -e

echo ''
echo '*** Waiting for database to be ready'
docker exec quote_rails bash -c "scripts/wait_for_database.sh"

echo ''
echo '*** Running mini tests - rails test'
docker exec quote_rails bash -c ". ~/.bashrc && set -o allexport && source /quote/.env && rails test"

echo ''
echo '*** Running system tests - rails test:system'
docker exec quote_rails bash -c ". ~/.bashrc && set -o allexport && source /quote/.env && rails test:system"
