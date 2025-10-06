#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <backup_folder>"
    exit 1
fi

BACKUP_DIR="$(pwd)/$1"
echo "🚀 Restauration depuis $BACKUP_DIR ..."

# 0️⃣ Vider la base existante
echo "⚠️ Vider la base Postgres existante..."
docker exec -i dev-postgres-1 psql -U n8n -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"
echo "✅ Base vide."

# 1️⃣ Restaurer la base Postgres
echo "🔄 Restauration de la base Postgres..."
docker exec -i dev-postgres-1 psql -U n8n -d n8n < "$BACKUP_DIR/n8n_db.sql"
echo "✅ Base Postgres restaurée."

# 2️⃣ Restaurer n8n_data
if [ -f "$BACKUP_DIR/n8n_data.tar.gz" ]; then
    echo "🔄 Restauration de n8n_data..."
    docker run --rm -v "$(pwd)/n8n_data":/data -v "$BACKUP_DIR":/backup busybox \
        sh -c "rm -rf /data/* && tar xzf /backup/n8n_data.tar.gz -C /data"
    echo "✅ n8n_data restauré."
fi

# 3️⃣ Restaurer modèles
if [ -d "$BACKUP_DIR/models" ]; then
    echo "🔄 Restauration des modèles..."
    mkdir -p "$(pwd)/models"
    cp -r "$BACKUP_DIR/models/"* "$(pwd)/models/"
    echo "✅ Modèles restaurés."
fi

echo "🎉 Restauration terminée !"
