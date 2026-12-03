# FP360 Biblioteca 0.9.3 — lista de aceptación del piloto

No es una versión estable. Probar primero en un LXC Debian separado, con PHP 8.2+, PDO SQLite, ZipArchive y HTTPS. No utilizar expedientes reales. El acceso libre y la moderación no cambian.

## Instalación

1. Extraer la distribución y comprobar `sha256sum --strict -c SHA256SUMS`.
2. Ejecutar `sudo bash install.sh biblioteca.redfp360.net correo-admin` sustituyendo dominio y correo por los reales. Mantener el dominio de pruebas aislado si aún no está publicado.
3. Configurar TLS en Apache o en un proxy de confianza conforme al README. No confiar en cabeceras de clientes; no habilitar el modo de HTTP local en producción.
4. Ejecutar `sudo -u www-data php /var/www/fp360-biblioteca/diagnostico.php`. Resolver los errores. El diagnóstico no prueba por sí solo el acceso público, ni realiza copias ni repara datos.
5. Consultar `https://DOMINIO/studio-api.php?route=health`; debe indicar la versión 0.9.3. Abrir `https://DOMINIO/ayuda.html`.

## Pruebas de aceptación (registrar fecha, resultado y evidencia)

- En ventana privada, abrir catálogo y ayuda sin cuenta.
- Aportar los tres ejemplos de `demo/` en un lote; verificar que no aparecen hasta aprobación.
- Entrar como administrador, aprobar y comprobar que las fichas y la previsualización son públicas.
- Descargar un recurso una vez; verificar que aumenta exactamente en uno. Descargar dos mediante selección conjunta; comprobar el recuento individual y total.
- Importar JSON desde Studio, comprobar la solución y que no se requiere token para recursos abiertos.
- Retirar un recurso; verificar que deja de estar disponible desde web y API.
- Comprobar que un visitante no puede acceder a la moderación, ni a las estadísticas generales.
- Realizar una copia y restaurarla en un directorio nuevo según README; verificar integridad antes de utilizarla.
- Probar desde móvil y ordenador, y ejecutar las pruebas automáticas desde el código fuente: `bash tests/run-pilot.sh` (requiere también Node.js y python3-requests). El código 77 significa bloqueo por dependencias, no éxito. No utiliza datos reales.

La aprobación del piloto requiere todos los puntos y una revisión de seguridad. Las estadísticas contabilizan solicitudes, no usuarios únicos. Los registros técnicos del servidor pueden contener IP; aplicar su política de retención. No subir soluciones de exámenes reservados.
