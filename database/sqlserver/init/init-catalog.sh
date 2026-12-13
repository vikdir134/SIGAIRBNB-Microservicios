#!/usr/bin/env bash
set -euo pipefail

SQLCMD="/opt/mssql-tools18/bin/sqlcmd"

if [ ! -x "$SQLCMD" ]; then
  SQLCMD="/opt/mssql-tools/bin/sqlcmd"
fi

: "${AUTH_DB_PASSWORD:?Falta AUTH_DB_PASSWORD}"
export SQLCMDPASSWORD="$SA_PASSWORD"
run_sql() {
  "$SQLCMD" -S sqlserver -U sa -C -b -l 5 "$@"
}

echo "Esperando a SQL Server..."

until run_sql -Q "SELECT 1" > /dev/null 2>&1
do
  echo "SQL Server aun no esta listo. Esperando 5 segundos..."
  sleep 5
done

echo "SQL Server listo."

CATALOG_EXISTS=$(run_sql -h -1 -W -Q "SET NOCOUNT ON; IF DB_ID(N'staype_catalog_db') IS NULL SELECT 0 ELSE SELECT 1;")

if [ "$CATALOG_EXISTS" = "1" ]; then
  echo "La base staype_catalog_db ya existe. Se omite la inicializacion de catalog."
else

echo "Ejecutando DDL de catalog..."
run_sql -i /init/catalog/01_catalog_ddl.sql

echo "Ejecutando data de catalog..."
run_sql -d staype_catalog_db -i /init/catalog/02_catalog_data.sql

echo "Catalog inicializado correctamente."
fi

echo "Preparando Identidad local..."
run_sql -Q "IF DB_ID(N'staype_auth_db') IS NULL EXEC(N'CREATE DATABASE [staype_auth_db]');"
run_sql -d staype_auth_db -i /init/init/01_auth.sql
run_sql -d staype_auth_db -i /init/init/02_auth_permissions.sql
echo "Identidad local lista."
