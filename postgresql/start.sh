#!/bin/bash

/usr/pgsql-18/bin/pg_ctl -D /var/lib/pgsql/18/data -o '--listen-addresses="*" --krb-server-keyfile=/etc/postgres.keytab' start

sleep 1s

O=$(/usr/pgsql-18/bin/psql -q -t -c "SELECT rolname FROM pg_roles WHERE rolname = 'keycloak'")
if [ -z "$O" ] ; then
    /usr/pgsql-18/bin/psql -q -t -c "CREATE ROLE keycloak NOSUPERUSER NOCREATEDB NOCREATEROLE LOGIN NOREPLICATION NOBYPASSRLS PASSWORD NULL"
fi

O=$(/usr/pgsql-18/bin/psql -q -t -c "SELECT datname FROM pg_database WHERE datname = 'keycloak'")
if [ -z "$O" ] ; then
    /usr/pgsql-18/bin/psql -q -t -c "CREATE DATABASE keycloak OWNER keycloak"
fi

sleep 1s

tail -f /var/lib/pgsql/18/data/$(cat /var/lib/pgsql/18/data/current_logfiles | grep stderr | cut -d ' ' -f 2)
