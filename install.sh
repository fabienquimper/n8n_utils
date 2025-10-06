#!/bin/bash
set -e

echo "🔧 Installation des prérequis (images & dossiers)"

# Options
WANT_APT=false
for arg in "$@"; do
  case "$arg" in
    --apt)
      WANT_APT=true
      shift
      ;;
  esac
done

# Optionnel: installation via apt (Debian/Ubuntu)
if [ "$WANT_APT" = true ]; then
  if command -v apt-get >/dev/null 2>&1; then
    echo "📦 Installation des dépendances via apt (sudo requis)"
    sudo apt-get update -y
    # Outils utiles + Docker (paquets distro) + compose plugin
    sudo apt-get install -y \
      ca-certificates curl gnupg lsb-release \
      jq tar \
      docker.io docker-compose-plugin
    echo "ℹ️  Si nécessaire, ajoutez votre utilisateur au groupe docker: sudo usermod -aG docker $USER"
    echo "ℹ️  Vous devrez peut-être ouvrir une nouvelle session pour que cela prenne effet."
  else
    echo "⚠️  apt-get introuvable. Ignorer l'étape d'installation apt."
  fi
fi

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

# Création des répertoires nécessaires
mkdir -p n8n_data models pgadmin_data
echo "📁 Répertoires créés/présents: n8n_data, models, pgadmin_data"

# Pré-pull d'images pour accélérer le premier lancement
echo "⬇️  Récupération des images Docker..."
docker pull postgres:15
docker pull n8nio/n8n:latest
docker pull dpage/pgadmin4:latest
docker pull ollama/ollama:latest
docker pull busybox:latest

echo "✅ Installation terminée. Vous pouvez lancer: ./launch.sh"


