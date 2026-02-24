#!/bin/zsh
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

echo "Configuration Git simple pour: $PROJECT_DIR"
echo ""

if ! command -v git >/dev/null 2>&1; then
  echo "Erreur: git n'est pas installe sur ce Mac."
  read -r "X?Appuie sur Entree pour fermer..."
  exit 1
fi

if [ ! -d .git ]; then
  git init
  echo "Depot Git initialise."
else
  echo "Depot Git deja present."
fi

if [ ! -f .gitignore ]; then
  cat > .gitignore <<'EOF'
# macOS
.DS_Store

# Python
__pycache__/
*.pyc

# Unity
Library/
Temp/
Obj/
Build/
Builds/
Logs/
UserSettings/
MemoryCaptures/
EOF
  echo ".gitignore cree."
else
  echo ".gitignore deja present, conserve tel quel."
fi

if ! git config user.name >/dev/null 2>&1; then
  echo "Ton nom Git n'est pas configure."
  read -r "GIT_NAME?Entre ton nom Git: "
  if [ -n "${GIT_NAME:-}" ]; then
    git config user.name "$GIT_NAME"
  fi
fi

if ! git config user.email >/dev/null 2>&1; then
  echo "Ton email Git n'est pas configure."
  read -r "GIT_EMAIL?Entre ton email Git: "
  if [ -n "${GIT_EMAIL:-}" ]; then
    git config user.email "$GIT_EMAIL"
  fi
fi

if ! git config user.name >/dev/null 2>&1 || ! git config user.email >/dev/null 2>&1; then
  echo "Nom/email Git manquants. Impossible de faire un commit."
  echo "Relance le fichier et remplis les infos quand demande."
  read -r "X?Appuie sur Entree pour fermer..."
  exit 1
fi

git add -A

if git diff --cached --quiet; then
  echo "Aucun changement a committer."
else
  git commit -m "Initial commit"
  echo "Premier commit cree."
fi

if git remote get-url origin >/dev/null 2>&1; then
  echo "Remote origin deja configure: $(git remote get-url origin)"
else
  echo ""
  echo "Si tu veux connecter GitHub tout de suite:"
  read -r "REMOTE_URL?Colle l'URL GitHub (.git), ou Enter pour sauter: "
  if [ -n "${REMOTE_URL:-}" ]; then
    git remote add origin "$REMOTE_URL"
    git branch -M main
    echo "Remote origin configure."
    read -r "PUSH_NOW?Pousser maintenant vers GitHub? (o/n): "
    if [[ "${PUSH_NOW:l}" == "o" ]]; then
      git push -u origin main
    else
      echo "Push saute. Tu pourras le faire plus tard avec: git push -u origin main"
    fi
  fi
fi

echo ""
echo "Etat final:"
git status -sb
echo ""
echo "Termine."
read -r "X?Appuie sur Entree pour fermer..."
