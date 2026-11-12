#!/usr/bin/env bash
# Gerbang verifikasi Fase 1. Jalankan ini, bukan `flutter analyze` seorang diri:
# `flutter analyze` tidak memuat plugin custom_lint, jadi desain bisa bocor ke
# widget sambil analyzer tetap hijau.
set -euo pipefail

cd "$(dirname "$0")/.."

echo "== custom_lint (aturan token desain) =="
dart run custom_lint

echo "== flutter analyze (set lint + strictness) =="
flutter analyze

echo "== flutter test (kontras WCAG, widget, golden, responsive) =="
flutter test

echo "Semua gerbang lolos."
