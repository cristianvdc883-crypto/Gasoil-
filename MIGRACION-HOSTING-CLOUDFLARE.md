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

## Condición comercial, plan gratuito y pagos
- GitHub Pages no es un alojamiento permitido para un sitio cuyo objetivo principal sea ofrecer un SaaS comercial, incluso con un plan GitHub pago; la migración sí resuelve esa incompatibilidad.
- Cloudflare Workers Free publica 100.000 requests diarios y hosting de assets estáticos, con límites de CPU y otros productos. Es adecuado para preparar y probar el staging sin contratar un plan pago; no se debe tratar como garantía de continuidad o SLA para el negocio. Revisar límites vigentes antes de cualquier uso real.
- Cloudflare Self-Serve Subscription Agreement §2.2.1(h) prohíbe procesar o recopilar datos de tarjetas de crédito en cualquier propiedad web que reciba Free Services. La app redirige al checkout externo de Mercado Pago mediante `checkout_url` y no contiene campos propios para capturar números de tarjeta. No se habilitarán cobros ni se harán pruebas con tarjetas en el staging gratuito. Antes de comercializar cobros desde la nueva infraestructura, obtener confirmación escrita de Cloudflare sobre el checkout externo o evaluar Workers Paid (mínimo publicado USD 5/mes), que requiere autorización expresa del titular.
- El plan Workers Paid incluye 10 millones de requests mensuales y 30 millones de CPU milliseconds; el consumo por encima de los límites puede generar cargos. No activarlo ni agregar método de pago sin aprobación expresa. Configurar alertas y límites antes de cualquier plan pago.
- Dominio propio: se posterga hasta antes de iniciar una nueva etapa de ventas. Para pruebas se usa la URL temporal `workers.dev`.

## Secuencia de migración sin corte
1. El titular crea su propia cuenta Cloudflare en el plan gratuito, con su correo y contraseña; activar autenticación de dos factores. No compartir contraseñas ni códigos.
2. Preparar el proyecto Workers Static Assets con solo los archivos de ejecución (no desplegar documentos internos, archivos SQL, borradores legales, backups ni notas).
3. Publicar en URL de prueba de Cloudflare, sin modificar DNS ni GitHub Pages.
4. Agregar URL de prueba y luego dominio final a Supabase Auth Redirect URLs (con autorización y comprobación previa; no cambiar otros ajustes).
5. Probar: login existente, alta con invitación/código, restablecer contraseña, sesiones, roles ADMIN/maquinista, cargas online/offline, sincronización, stock/ingresos, panel, Excel, backup JSON, OCR, geolocalización opcional, pagos y retorno Mercado Pago, términos/privacidad y actualización PWA.
6. Confirmar que no hay datos locales pendientes en la versión antigua; instruir reinstalación desde la URL nueva.
7. Solo después de aprobación, decidir cambio de enlace/dominio. Mantener GitHub Pages y la URL antigua temporalmente como contingencia; no borrar ni despublicar durante la transición.
8. Comprar dominio propio únicamente antes de abrir la nueva etapa comercial; no es necesario para el staging.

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
No se creó cuenta ni proyecto Cloudflare: requiere registro y aceptación de condiciones por parte del titular. No se conectó GitHub a Cloudflare, no se desplegó ningún archivo, no se cambió Supabase, no se modificó main, no se alteró la app usada por los clientes y no se generó ningún costo. Próximo paso: el titular crea la cuenta gratuita y comunica cuando vea el panel; continuar sin introducir tarjeta ni activar productos pagos. Antes del primer despliegue se debe validar la configuración con Wrangler y resolver la condición contractual de pagos (confirmación escrita de Cloudflare o aprobación del plan Workers Paid).
