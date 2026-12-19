#!/usr/bin/env sh
set -eu

# Prepara únicamente los archivos públicos que necesita Gasoil Campo.
# No copia documentación interna, SQL, backups ni borradores de trabajo.
OUT=".cloudflare-dist"
rm -rf "$OUT"
mkdir -p "$OUT"

for file in \
  index.html app.js admin.js plat.js cuenta.js instalar.js pago.js \
  alertas.js resumen.js reporte.js sw.js manifest.json \
  icon-192.png icon-512.png xlsx.js términos.html privacidad.html
do
  if [ ! -f "$file" ]; then
    echo "Falta archivo requerido: $file" >&2
    exit 1
  fi
  cp "$file" "$OUT/$file"
done

echo "Preparación correcta: $(find "$OUT" -type f | wc -l | tr -d ' ') archivos."
