#!/bin/bash
set -e

# Option pour ignorer le backup des modèles
BACKUP_MODEL=true
if [ "$1" == "--no-model" ]; then
    BACKUP_MODEL=false
fi

# Répertoire de backup
NOW=$(date +%F_%H-%M-%S)
BACKUP_DIR="./backup_$NOW"
mkdir -p "$BACKUP_DIR"

echo "🚀 Backup démarré dans $BACKUP_DIR..."

# Chemin courant
PWD_DIR=$(pwd)

# 1️⃣ Backup Postgres (SQL dump)
docker exec -i dev-postgres-1 pg_dump -U n8n n8n > "$BACKUP_DIR/n8n_db.sql"
echo "✅ Base Postgres sauvegardée."

# 2️⃣ Backup volume n8n_data (compressé)
docker run --rm -v "$PWD_DIR/n8n_data":/data -v "$BACKUP_DIR":/backup busybox \
    tar czf /backup/n8n_data.tar.gz -C /data .
echo "✅ n8n_data sauvegardé."

# 3️⃣ Backup LLM models (simple copy)
if [ "$BACKUP_MODEL" = true ]; then
    mkdir -p "$BACKUP_DIR/models"
    cp -r "$PWD_DIR/models/"* "$BACKUP_DIR/models/"
    echo "✅ LLM models copiés (sans compression)."
else
    echo "⚠️ Backup des modèles ignoré (--no-model)."
fi

echo "🎉 Backup terminé !"
