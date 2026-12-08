#!/usr/bin/env bash
set -e

echo "============================================================"
echo "  PUBLICADOR AUTOMATICO - EU SOU A LENDA: CIMARRON (WEB)"
echo "============================================================"
echo ""

if [ ! -f "docs/index.html" ]; then
  echo "[ERRO] O arquivo 'docs/index.html' ainda nao foi encontrado!"
  echo ""
  echo "Antes de rodar este script:"
  echo "  1. Abra 'project.godot' no Godot 4."
  echo "  2. Va em Projeto > Exportar... > Web > Exportar Projeto..."
  echo "  3. Salve dentro da pasta 'docs' com o nome 'index.html'."
  exit 1
fi

read -p "Cole a URL do seu repositorio vazio no GitHub (ex: https://github.com/usuario/jogo.git): " REPO_URL
if [ -z "$REPO_URL" ]; then
  echo "[ERRO] Nenhuma URL informada. Operacao cancelada."
  exit 1
fi

[ ! -d ".git" ] && git init
git add .
git commit -m "Publica Eu Sou a Lenda: Cimarron (Web v3.0)" || true
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin "$REPO_URL"
git push -u origin main

echo ""
echo "============================================================"
echo "  CONCLUIDO! Agora ative o GitHub Pages:"
echo "  1. Abra seu repositorio no GitHub > Settings > Pages"
echo "  2. Em Branch, escolha 'main' e a pasta '/docs' > Save"
echo "============================================================"
