#!/bin/bash

# No set -x: it would print CRONTAB, and any password in it, to the logs.
set -euo pipefail

if [ -z "${CRONTAB:-}" ]; then
    echo "FATAL: CRONTAB is empty or unset, nothing would be dumped." >&2
    exit 1
fi

# Cron doesn't inherit the environment; the client reads ~/.my.cnf by itself.
# MYSQL_PWD as a crontab line keeps working as before.
MY_CNF_FILE="${MY_CNF_FILE:-/root/.my.cnf}"
db_password="${MYSQL_PWD:-${MARIADB_PASSWORD:-}}"
if [ -n "$db_password" ]; then
    install -m 0600 /dev/null "$MY_CNF_FILE"
    # Inside "...": \ and " need a backslash.
    printf '[client]\npassword="%s"\n' \
        "$(printf '%s' "$db_password" | sed 's/[\\"]/\\&/g')" > "$MY_CNF_FILE"
    echo "Wrote $MY_CNF_FILE from the environment."
fi
unset db_password

printf '%s\n' "$CRONTAB" | crontab -
echo "Installed $(printf '%s\n' "$CRONTAB" | grep -cvE '^[[:space:]]*(#|$)|^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*=') cron job(s)."

exec "$@"
