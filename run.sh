#!/bin/bash

podman kill --signal KILL keycloak-server
podman kill --signal KILL postgresql-server
podman kill --signal KILL kerberos-server

podman network rm kerberos

podman network create kerberos

cd kerberos

buildah build -t kerberos-server .

podman run --rm --name kerberos-server --network=kerberos --hostname=kerberos-server --detach --interactive --tty kerberos-server:latest

cd ../postgresql

buildah build -t postgresql-server .

podman run --rm --name postgresql-server --network=kerberos --hostname=postgresql-server --detach --interactive --tty postgresql-server:latest

cd ../keycloak

buildah build -t keycloak-server .

podman run --rm --name keycloak-server --network=kerberos --hostname=keycloak-server --detach --interactive --tty keycloak-server:latest

cd ..

podman exec -it kerberos-server kadmin.local ktadd -k /tmp/keycloak.keytab keycloak/keycloak-server@EXAMPLE.COM
podman exec -it kerberos-server kadmin.local ktadd -k /tmp/postgres.keytab postgres/postgresql-server@EXAMPLE.COM

podman cp kerberos-server:/tmp/keycloak.keytab keycloak-server:/etc/
podman cp kerberos-server:/tmp/postgres.keytab postgresql-server:/etc/

podman exec -it keycloak-server bash -c 'echo password | kinit -S keycloak/keycloak-server@EXAMPLE.COM keycloak@EXAMPLE.COM'
podman exec -it postgresql-server bash -c 'echo password | kinit -S postgres/postgresql-server@EXAMPLE.COM keycloak@EXAMPLE.COM'
