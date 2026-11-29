#!/usr/bin/env bash
# =============================================================================
# 03 - Generar el informe en DOCX y PDF
# MAQUINA : host (Arch, dueño del repo)
# ORDEN   : al final
# RESULT  : 04-informe/informe.docx e informe.pdf
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")/../../../04-informe"
python3 build_informe.py          # python-docx arma el documento
rm -f informe.pdf
soffice --headless --convert-to pdf informe.docx >/dev/null 2>&1
pdfinfo informe.pdf | grep Pages   # debe ser <= 6
