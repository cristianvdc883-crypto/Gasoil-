# Revisión de proveedores tecnológicos — Gasoil Campo

**Fecha:** 19 de diciembre de 2026  
**Alcance:** revisión documental y técnica de solo lectura.  
**Rama:** `borradores-legales-2026-12-19`  
**Estado:** notas internas; no publicar ni considerar dictamen legal.

## Hallazgos prioritarios

### 1. GitHub Pages — bloqueo para comercialización

- El repositorio de la aplicación es público y el servicio actual se sirve mediante GitHub Pages.
- La documentación oficial de GitHub establece que Pages no está destinado ni permitido como alojamiento gratuito para operar un negocio online, comercio electrónico o un servicio SaaS cuyo propósito principal sea ofrecer software como servicio.
- Gasoil Campo se comercializa como aplicación por suscripción. Por lo tanto, el alojamiento actual no debe darse por válido para escalar ventas.
- GitHub Pages informa que registra y almacena la IP de cada visitante por motivos de seguridad.
- **Acción:** antes de ampliar ventas, elegir un alojamiento compatible con uso comercial/SaaS, revisar sus condiciones y probar la migración sin tocar producción hasta tener respaldo y plan de reversión. No se contrató ni migró ningún servicio.

Fuentes oficiales:
- https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits
- https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages

### 2. Supabase — ubicación y plan actuales

- Proyecto verificado: `Gasoil-control`.
- Región informada por el proyecto: `sa-east-1` (AWS São Paulo, Brasil).
- Estado del proyecto: activo y saludable.
- Organización: plan **Free**.
- Supabase indica que la base principal, Auth y Storage se alojan en la región elegida. Sin embargo, metadatos del proyecto, logs, telemetría, soporte y algunos procesos/subprocesadores pueden tratarse en otras ubicaciones.
- El DPA de Supabase contempla el procesamiento por subprocesadores y las transferencias internacionales conforme a sus términos.
- La documentación de backups indica que las copias automáticas diarias corresponden a planes Pro, Team y Enterprise. No asumir que el proyecto Free tiene backup diario administrado.
- **Acción:** antes de prometer copias o plazos de eliminación, confirmar el comportamiento aplicable al plan Free; definir un procedimiento propio de exportación/restauración y una política verificable de eliminación. No se cambió el plan ni se tocaron datos.

Fuentes oficiales:
- https://supabase.com/docs/guides/platform/regions
- https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq
- https://supabase.com/docs/guides/platform/backups
- https://supabase.com/legal/customer-resources/data-processing-addendum
- https://supabase.com/terms

### 3. jsDelivr y Tesseract.js

- La app carga Supabase JS 2.45.4 y Tesseract.js 5.1.1 desde jsDelivr.
- Tesseract.js carga además su worker/core y datos de idioma desde servicios CDN externos; el service worker contempla `tessdata.projectnaptha.com`.
- La documentación de Tesseract.js confirma que worker, core y modelos de idioma se descargan externamente si no están disponibles en caché.
- jsDelivr declara que su CDN puede recibir IP y datos técnicos de las solicitudes del navegador; su tráfico se sirve mediante subprocesadores/CDN como Cloudflare, Fastly y Gcore.
- El OCR de esta app recibe la imagen desde el navegador y la procesa localmente. La inspección del código de carga indica que la miniatura queda en almacenamiento local y no se incluye en el registro que se sincroniza con Supabase. No se encontró un envío de la foto a jsDelivr/tessdata para procesarla.
- **Acción:** mantener versiones fijadas (actualmente sí están fijadas en el HTML), revisar periódicamente dependencias y decidir si conviene autoalojar los recursos OCR para reducir terceros.

Fuentes:
- https://www.jsdelivr.com/terms/acceptable-use-policy
- https://www.jsdelivr.com/terms/privacy-policy
- https://github.com/jsdelivr/jsdelivr/blob/master/Sub-Processors.md
- https://www.jsdelivr.com/documents/data-processing-agreement.pdf
- https://github.com/naptha/tesseract.js/blob/master/docs/local-installation.md

### 4. Mercado Pago — integración actualmente presente

- Aunque antes se había considerado postergar su uso comercial, el código actual incluye botones de contratación/renovación con Mercado Pago.
- Se verificó que las Edge Functions `smart-processor` y `swift-responder` están desplegadas y activas en Supabase.
- El código de creación de pago crea una orden en Mercado Pago con concepto, importe e identificador de referencia; el estado se consulta y confirma mediante una función de servidor.
- La app no debe describirse como si Mercado Pago fuera sólo una posibilidad futura mientras los botones y funciones sigan activos. Confirmar si se quiere ofrecer efectivamente este medio a los clientes y verificar su cuenta/condiciones antes de anunciarlo.
- Mercado Pago trata los datos de pago y del comprador según su declaración de privacidad y anexo argentino.
- **Acción:** si se mantiene el medio, describirlo con precisión en Privacidad y Términos; verificar el flujo, las notificaciones y el tratamiento de datos. No se hicieron pagos ni cambios.

Fuentes oficiales:
- https://www.mercadopago.com.ar/privacidad/declaracion-privacidad
- https://www.mercadopago.com.ar/privacidad/declaracion-privacidad/anexo-aplicable-tu-pais_31199

## Ajustes realizados en el borrador de Privacidad

- Se especificó la región de Supabase (São Paulo) sin afirmar que todos los tratamientos ocurren allí.
- Se incorporó el registro de IP informado por GitHub Pages y se dejó señalado que el alojamiento actual debe resolverse antes de escalar ventas.
- Se describieron jsDelivr, Tesseract y los CDN auxiliares, aclarando el procesamiento local de imágenes conforme al código revisado.
- Se aclaró que el código actual tiene integración de pagos Mercado Pago activa.
- Se evitó prometer backups automáticos diarios o eliminación inmediata de copias sin evidencia.

## Pendientes antes de abrir ventas a mayor escala

1. Resolver el alojamiento de la aplicación por la restricción de GitHub Pages para SaaS.
2. Definir exportación, respaldo, restauración y eliminación de datos; probar el procedimiento.
3. Confirmar entidades legales y subprocesadores de los proveedores y documentar transferencias internacionales con asesoramiento profesional.
4. Decidir si Mercado Pago queda habilitado como medio ofrecido; comprobar cuenta, importes, comprobantes y tratamiento fiscal con contador.
5. Confirmar si el servicio se ofrece sólo a empresas/contratistas o también a personas consumidoras, para que el abogado revise el marco contractual correspondiente.
6. Completar la revisión legal de Términos y Privacidad antes de publicarlos.

## Límites de esta revisión

- No se modificó el proyecto de Supabase, sus políticas, tablas, usuarios ni datos de clientes.
- No se cambió el alojamiento ni se publicó ninguna versión.
- No se crearon servicios, no se contrataron planes y no se generaron costos.
- La revisión de condiciones de proveedores no sustituye la revisión de un abogado/contador ni una auditoría técnica completa.
