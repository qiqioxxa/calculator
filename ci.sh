#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

echo "=== [1/5] Загрузка актуального состояния с сервера ==="
git checkout main
git pull origin main

echo "=== [2/5] Сборка проекта и сборка unittest ==="
mkdir -p "$ROOT_DIR/build"
go build -o "$ROOT_DIR/build/GoCalculator-bin" .
go test -c -o "$ROOT_DIR/build/calculator.test" .

echo "=== [3/5] Выполнение unittest ==="
"$ROOT_DIR/build/calculator.test" -test.v

echo "=== [4/5] Создание установщика (.pkg) ==="
"$ROOT_DIR/packaging/build_pkg.sh"

echo "=== [5/5] Установка приложения ==="
sudo installer -pkg "$ROOT_DIR/build/GoCalculator-1.0.pkg" -target /

echo "=== Проверка установленного пакета ==="
pkgutil --pkg-info com.kb3.gocalculator
echo "=== CI-цикл успешно завершён! ==="
