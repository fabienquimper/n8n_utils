#!/bin/bash
set -e

echo "🚀 Lancement de la stack n8n + Postgres + pgAdmin + LLM"

# Vérification Docker
if ! command -v docker >/dev/null 2>&1; then
  echo "❌ Docker n'est pas installé ou non disponible dans le PATH."
  exit 1
fi

# Vérification docker compose
if ! docker compose version >/dev/null 2>&1; then
  echo "❌ Docker Compose n'est pas disponible (docker compose)."
  exit 1
fi

# Vérification des fichiers et dossiers
for d in n8n_data models pgadmin_data; do
  if [ ! -d "$d" ]; then
    echo "ℹ️  Création du dossier manquant: $d"
    mkdir -p "$d"
  fi
done

if [ ! -f docker-compose.yml ]; then
  echo "❌ Fichier docker-compose.yml introuvable dans le dossier courant."
  exit 1
fi

echo "📦 Démarrage en arrière-plan..."
docker compose up -d

echo "✅ Services démarrés. Accès:" 
echo "- n8n:       http://localhost:5678"
echo "- pgAdmin:   http://localhost:5050"
echo "- Ollama:    http://localhost:11434"

echo "🔎 État des services:"
docker compose ps


