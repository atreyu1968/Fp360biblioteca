# Instalación piloto en Ubuntu LXC desde GitHub

El autoinstalador completo 0.9.8 ya está publicado en la rama main y contiene la aplicación íntegra. No requiere Git, curl ni transferencia manual de archivos. El resto del árbol de código fuente todavía no está sincronizado; utilizar este instalador para instalaciones nuevas y el nuevo update.sh para comprobar la versión o reparar el código. No utilizar el antiguo install.sh.

## Instalación
Ejecutar como root dentro de un LXC nuevo Ubuntu 24.04 LTS:

```bash
apt-get update
apt-get install -y --no-install-recommends wget ca-certificates
wget -O /root/instalar-fp360-ubuntu.sh https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/5bde1c503051c1374ec557218ad9b456392cd51d/instalar-fp360-ubuntu.sh
printf '%s  %s\n' '3f732c5610448ed0f5856a2e89b4cf74980f2cbd74aae40b6f0b1d9f54e18170' /root/instalar-fp360-ubuntu.sh | sha256sum -c - && bash /root/instalar-fp360-ubuntu.sh
```

El enlace se fija al commit verificado para garantizar que la huella coincide. El asistente pide dominio, correo, IP de origen del host Proxmox, contraseña y confirmación de Studio local (S por defecto). Instala las dependencias con APT, sin ejecutar apt upgrade y sin instalar Git, curl ni cloudflared. No sobrescribe instalaciones existentes.

## Cloudflare Tunnel existente en Proxmox
- Hostname público: biblioteca.redfp360.net (o el dominio seleccionado).
- Servicio HTTP: IP del contenedor, puerto 80. No localhost.
- HTTP Host Header: dominio seleccionado.
- Redirigir HTTP público a HTTPS y evitar la caché del hostname, especialmente API y descargas.
- No abrir puertos del router. Aislar el segmento del origen y limitar conexiones al host Proxmox. El tramo host-contenedor es HTTP.

Apache confía en CF-Connecting-IP y X-Forwarded-Proto exclusivamente cuando la conexión física procede de la IP configurada del host. El acceso directo de otros equipos se deniega. La recepción de aportaciones permanece cerrada hasta aprobar la configuración de privacidad.

## Verificación
La huella Git del autoinstalador publicado coincide con la original: 74622961e5665cb0ad7a6f160253b0cfc720e685. El instalador verifica el paquete, la versión PHP, PDO SQLite, ZipArchive, el estado de SQLite y las peticiones HTTP locales. Se ha probado la configuración Apache/PHP con un proxy simulado y el rechazo de cabeceras falsificadas desde orígenes no autorizados. Falta validar la instalación completa en Ubuntu LXC y el túnel real. No se declara producción estable. El actualizador está publicado y descarga el paquete íntegro 0.9.8. Se ha comprobado su sintaxis, extracción y rechazo de paquetes alterados. Su ejecución sobre una instalación real y las migraciones a futuras versiones siguen pendientes de validación.

## Actualización y manual completo

```bash
cd /root
wget -O update.sh https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/main/update.sh && bash update.sh
```

La versión publicada sigue siendo 0.9.8; el comando no modifica una instalación que ya está en esa versión. Para verificar sin modificar: `bash update.sh --check`. Para reparar 0.9.8: `bash update.sh --reinstall`, previa copia externa y en ventana de mantenimiento. Consultar el [README completo](README.md) para requisitos, preservación de datos, recuperación, pruebas y límites.

## Studio local incluido

El instalador configura los orígenes CORS de studio-api.php y comprueba GET y OPTIONS cuando se elige S. No hay que descargar otro script. Origin null autoriza también otros orígenes opacos. Para instalaciones anteriores ejecutar el update.sh publicado con --studio-config --local; no reinstalar. La configuración posterior se realiza con fp360-installer --studio-config --local, --disable o un origen HTTPS exacto. Consultar [README](README.md#conexión-con-studio-aed-rama-de-desarrollo). No se modifica Cloudflare ni SQLite. Prueba del túnel real pendiente.
