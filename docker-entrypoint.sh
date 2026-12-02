#!/bin/sh
set -eu

# Render supplies a PostgreSQL URI, while Spring's datasource expects a JDBC URL.
# Keep credentials in their separate DB_USER and DB_PASSWORD environment variables.
database_url="${DATABASE_URL:-}"
if [ -n "$database_url" ]; then
  case "$database_url" in
    postgres://*|postgresql://*) ;;
    *)
      echo "DATABASE_URL must use postgres:// or postgresql://" >&2
      exit 1
      ;;
  esac

  database_address="${database_url#*://}"
  database_authority="${database_address%%/*}"
  database_hostport="${database_authority##*@}"
  database_name="${database_address#*/}"
  database_name="${database_name%%\?*}"

  case "$database_hostport" in
    *:*)
      database_host="${database_hostport%:*}"
      database_port="${database_hostport##*:}"
      ;;
    *)
      database_host="$database_hostport"
      database_port=5432
      ;;
  esac

  if [ -z "$database_host" ] || [ -z "$database_name" ]; then
    echo "DATABASE_URL must include a host and database name" >&2
    exit 1
  fi

  export DB_URL="jdbc:postgresql://${database_host}:${database_port}/${database_name}"
fi

exec "$@"
