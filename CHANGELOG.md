## 0.9.8 — revisión del instalador
- Configuración Studio local integrada en el asistente de Ubuntu LXC; opción S/n y CORS restringido a studio-api.php.
- Comprobación local de GET y OPTIONS; orígenes no autorizados rechazados en pruebas Apache/PHP.
- update.sh --studio-config para instalaciones existentes, sin migración de SQLite ni cambios en el túnel.
- Versión de aplicación 0.9.8 sin cambios; validación integral en LXC pendiente.

## 0.9.8
- Bloqueo de nuevas subidas mientras el aviso de privacidad sea provisional, incluido Studio y borradores.
- Configuración compartida por el aviso y los controles de servidor; prueba de aprobación estricta.
- Excepción HTTP local restringida a PHP CLI-server.
- Distribución completa pendiente de sincronización. Pruebas HTTP bloqueadas por dependencias ausentes.

## 0.9.7
- Eliminación de bytecode de Python del ZIP y del manifiesto.
- Rechazo de cachés y rutas privadas en el manifiesto.
- Verificación del árbol Git antes del push mediante el script externo de publicación.
- Distribución completa pendiente de sincronización; el repositorio aún no es instalable.
- Pendiente la prueba HTTP con PDO SQLite y ZipArchive.

## 0.9.6
- Rediseño responsive de portada, tarjetas, filtros, logo y estadísticas.
- Preferencias locales de tema y vista; sin registro ni seguimiento adicional.
- Se mantiene la moderación y la API de Studio.
- Distribución completa pendiente de sincronización; este repositorio aún no es instalable.

## 0.9.5
- Verificación de manifiesto obligatorio y rechazo de enlaces, rutas inseguras y duplicados.
- Bloqueo de instalaciones simultáneas, comprobación previa de correo y extensiones PHP.
- Pruebas de integridad negativas y comprobación en CI.

## 0.9.4
- Condiciones de aportación y aviso de privacidad configurable; mantiene el acceso abierto.
- El instalador conserva el VirtualHost y la configuración local de privacidad.
- Pruebas de aviso público y flujo de CI para la distribución completa.

## 0.9.2
- Aportaciones públicas por lotes y descarga conjunta de ejercicios sin cuenta.
- Cuota pública independiente, accesos destacados en portada, logotipo provisional.
- Tres recursos ficticios, prueba HTTP integral, manifiesto SHA-256 y comprobación previa del instalador/actualizador.
- Validación HTTP bloqueada por falta de PDO SQLite y ZipArchive.

## 0.9.1 — Acceso libre y estadísticas

- Aportaciones y descargas sin registro, moderación obligatoria, métricas agregadas y Studio sin token obligatorio.

# 0.9.0

- HTTPS obligatorio para acceso docente y API; sesiones limitadas y revocables.
- Caducidad de tokens, límites de acceso, cambio de contraseña y recuperación CLI.
- Cuota lógica por cuenta y comprobación de espacio libre.
- Copias SQLite WAL verificadas con SHA-256, restauración en destino nuevo y temporizador opcional.
- Pruebas de regresión; pendiente validación PHP/SQLite autenticada.

# 0.8.0

- Rúbricas de calidad versionadas, historial y control de concurrencia.
- Ficha documental e informes individuales y de grupo imprimibles.
- Migración aditiva, revisión de permisos y estilos de impresión.

# Historial de versiones

## 0.7.0
- Perfiles voluntarios, favoritos personales y seguimiento de autores.
- Colecciones privadas o compartidas entre docentes verificados.
- Grupos de trabajo por módulo y ciclo, con solicitudes y aprobación de miembros.
- Propuestas privadas de mejora por versión, actividad y estadísticas.
- Migración SQLite aditiva y actualización del instalador.

## 0.6.0
- Asistente de cobertura por unidad, CE y fase; reserva de preguntas para examen.
- Reutilización del banco local y consulta de Biblioteca con selección explícita.
- Déficits exportables, enlace al asistente IA, configuración persistente.
- Creación conjunta y archivado de instrumentos con cobertura completa.
- Actualizador desde el repositorio oficial (requiere distribución publicada).

## 0.5.0
- API de integración con Studio, publicación e importación.
## 0.4.0
- Previsualización, cesta de actividades, exportación JSON.
## 0.3.0
- Borradores y moderación masiva, desglose ZIP.
## 0.2.0
- Catálogo curricular y extracción de ejercicios.
## 0.1.0
- Catálogo y almacenamiento con SQLite.
