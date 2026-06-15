#!/bin/bash
# Create a new PostgreSQL database and user
# Usage: ./create-db.sh database_name user_name password

set -euo pipefail

if [ $# -ne 3 ]; then
    echo "Usage: $0 <database_name> <user_name> <password>"
    echo "Example: $0 my_new_db my_user my_password"
    exit 1
fi

DB_NAME=$1
USER_NAME=$2
PASSWORD=$3
CONTAINER_NAME=${POSTGRES_CONTAINER_NAME:-postgres}
ADMIN_USER=${POSTGRES_USER:-postgres}

echo "Creating database: $DB_NAME"
echo "Creating user: $USER_NAME"

docker exec "$CONTAINER_NAME" psql -U "$ADMIN_USER" -d postgres -c "CREATE DATABASE $DB_NAME;"
docker exec "$CONTAINER_NAME" psql -U "$ADMIN_USER" -d postgres -c "CREATE USER $USER_NAME WITH PASSWORD '$PASSWORD';"
docker exec "$CONTAINER_NAME" psql -U "$ADMIN_USER" -d postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $USER_NAME;"
docker exec "$CONTAINER_NAME" psql -U "$ADMIN_USER" -d postgres -c "ALTER USER $USER_NAME CREATEDB;"

echo ""
echo "✅ Database '$DB_NAME' and user '$USER_NAME' created successfully!"
echo ""
echo "Connection: localhost:5432 | DB: $DB_NAME | User: $USER_NAME"
echo "DATABASE_URL=postgresql://$USER_NAME:$PASSWORD@localhost:5432/$DB_NAME"
