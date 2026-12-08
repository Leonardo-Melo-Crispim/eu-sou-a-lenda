@echo off
chcp 65001 >nul
title Publicar Eu Sou a Lenda: Cimarron no GitHub Pages
echo ============================================================
echo   PUBLICADOR AUTOMATICO - EU SOU A LENDA: CIMARRON (WEB)
echo ============================================================
echo.

if not exist "docs\index.html" (
    echo [ERRO] O arquivo "docs\index.html" ainda nao foi encontrado!
    echo.
    echo Antes de rodar este script:
    echo  1. Abra "project.godot" no Godot 4.
    echo  2. Va em Projeto ^> Exportar... ^> Web ^> Exportar Projeto...
    echo  3. Salve dentro da pasta "docs" com o nome "index.html".
    echo.
    pause
    exit /b 1
)

set /p REPO_URL="Cole a URL do seu repositorio vazio no GitHub (ex: https://github.com/usuario/jogo.git): "
if "%REPO_URL%"=="" (
    echo [ERRO] Nenhuma URL informada. Operacao cancelada.
    pause
    exit /b 1
)

echo.
echo [1/4] Inicializando repositorio Git...
if not exist ".git" git init

echo [2/4] Adicionando todos os arquivos do jogo e da pasta docs/...
git add .
git commit -m "Publica Eu Sou a Lenda: Cimarron (Web v3.0)"

echo [3/4] Configurando branch main e repositorio remoto...
git branch -M main
git remote remove origin 2>nul
git remote add origin %REPO_URL%

echo [4/4] Enviando para o GitHub (faca login na janela que abrir, se pedido)...
git push -u origin main

echo.
echo ============================================================
echo   CONCLUIDO! Agora ative o GitHub Pages:
echo   1. Abra seu repositorio no GitHub ^> Settings ^> Pages
echo   2. Em Branch, escolha "main" e a pasta "/docs" ^> Save
echo ============================================================
pause
