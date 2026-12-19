# Plan de migración de alojamiento — Gasoil Campo
Fecha: 2026-12-19
Estado: preparación técnica; NO desplegado; NO modifica producción.

## Decisión técnica preliminar
Evaluar Cloudflare Workers Static Assets como destino (no crear una app nueva ni mover la base de datos). La documentación actual de Cloudflare recomienda Workers Static Assets para proyectos nuevos; Pages sigue funcionando, pero el desarrollo nuevo se orienta a Workers.

## Infraestructura que se conserva
- Repositorio GitHub: `cristianvdc883-crypto/Gasoil-`.
- Supabase existente: proyecto `wzozpqcsypdszueitpzo`; no mover ni modificar datos, tablas, políticas RLS o funciones.
- Código funcional actual y estructura PWA.
- Proveedor de pagos Mercado Pago / transferencia: no cambiar en esta migración.

## Hallazgos de compatibilidad del código
- Aplicación estática en raíz del repositorio: `index.html`, archivos JS, `sw.js`, `manifest.json`, iconos, `xlsx.js`, términos y privacidad.
- `index.html` carga Supabase JS y Tesseract desde jsDelivr.
- `app.js` registra `sw.js` con ruta relativa; el manifiesto usa `start_url: ./index.html` y `scope: ./`. En un dominio raíz nuevo esas rutas relativas deberían conservar el comportamiento, sujeto a prueba.
- `pago.js` construye la URL de retorno usando `location.origin + location.pathname`; el retorno de Mercado Pago se adaptará al nuevo dominio sin hardcodear el dominio anterior.
- `app.js` usa `location.origin + location.pathname` en el restablecimiento de contraseña de Supabase. El nuevo origen deberá agregarse a Supabase Auth > URL Configuration > Redirect URLs antes de probar recuperación de contraseña.
- No se debe asumir que la sesión/localStorage ni la instalación PWA se trasladan automáticamente al nuevo origen. Cada origen tiene su propio almacenamiento y service worker. Los usuarios deberán instalar la nueva dirección; los registros locales pendientes deben sincronizarse o exportarse/importarse antes de abandonar el origen viejo.

## Condición comercial y pagos
- GitHub Pages no es un alojamiento permitido para un sitio cuyo objetivo principal sea ofrecer un SaaS comercial, incluso con un plan GitHub pago; la migración sí resuelve esa incompatibilidad.
- Cloudflare Self-Serve Subscription Agreement §2.2.1(h) prohíbe procesar o recopilar datos de tarjetas de crédito en una propiedad que reciba Free Services. La app actualmente deriva al checkout de Mercado Pago mediante `checkout_url` y no contiene campos propios para capturar números de tarjeta. Aun así, antes de producción hay que confirmar por escrito con Cloudflare que un checkout externo alojado por Mercado Pago no cae dentro de esa restricción; alternativa conservadora: Workers Paid (mínimo USD 5/mes), que requiere aprobación expresa del titular. No introducir formularios de tarjeta en la app.
- El plan Workers Paid tiene mínimo publicado de USD 5/mes e incluye 10 millones de requests mensuales; los pedidos de assets estáticos son gratuitos e ilimitados. El consumo dinámico adicional puede generar cargos. Configurar límites/alertas de gasto antes de publicar.

## Secuencia de migración sin corte
1. Confirmar cuenta Cloudflare del titular y plan elegido; no contratar ni activar plan pago sin aprobación expresa.
2. Preparar el proyecto Workers Static Assets con solo los archivos de ejecución (no desplegar documentos internos, archivos SQL, borradores legales, backups ni notas).
3. Publicar en URL de prueba de Cloudflare, sin modificar DNS ni GitHub Pages.
4. Agregar URL de prueba y luego dominio final a Supabase Auth Redirect URLs (con autorización y comprobación previa; no cambiar otros ajustes).
5. Probar: login existente, alta con invitación/código, restablecer contraseña, sesiones, roles ADMIN/maquinista, cargas online/offline, sincronización, stock/ingresos, panel, Excel, backup JSON, OCR, geolocalización opcional, pagos y retorno Mercado Pago, términos/privacidad y actualización PWA.
6. Confirmar que no hay datos locales pendientes en la versión antigua; instruir reinstalación desde la URL nueva.
7. Solo después de aprobación, decidir cambio de enlace/dominio. Mantener GitHub Pages y la URL antigua temporalmente como contingencia; no borrar ni despublicar durante la transición.

## Riesgos y controles
- Cambio de origen rompe continuidad automática de localStorage, cookies y PWA instalada.
- Supabase debe permitir el nuevo origen en redirect allowlist.
- Los retornos de pago deben validarse en ambiente de prueba y con pago real solo cuando el titular autorice.
- No cambiar la base ni credenciales; no exponer secretos. La clave Supabase anon pública existente se conserva como está; nunca incluir service_role ni tokens privados en el frontend.
- Confirmar que el despliegue contiene únicamente archivos públicos de runtime.

## Fuentes oficiales consultadas
- GitHub Pages limits: https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits
- Cloudflare Workers Static Assets: https://developers.cloudflare.com/workers/static-assets/
- Cloudflare Workers best practices: https://developers.cloudflare.com/workers/best-practices/
- Cloudflare Workers pricing: https://developers.cloudflare.com/workers/platform/pricing/
- Cloudflare Self-Serve Subscription Agreement: https://www.cloudflare.com/terms-update/

## Preparación agregada en esta rama
- `wrangler.jsonc`: configura un proyecto separado llamado `gasoil-campo-staging` usando Workers Static Assets.
- `scripts/prepare-cloudflare-assets.sh`: prepara un directorio temporal con 18 archivos públicos de ejecución. Excluye documentación interna, SQL, copias y notas.
- No se añadió despliegue automático ni secretos. La configuración está separada de la rama principal.

## Estado actual
No se creó proyecto Cloudflare, no se conectó GitHub a Cloudflare, no se desplegó ningún archivo, no se cambió Supabase, no se modificó main, no se alteró la app usada por los clientes y no se generó ningún costo. Antes del primer despliegue se debe validar la configuración con Wrangler y resolver la condición contractual de pagos (confirmación escrita de Cloudflare o aprobación del plan Workers Paid).
