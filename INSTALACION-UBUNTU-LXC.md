# Instalación piloto en Ubuntu LXC con Cloudflare Tunnel

El instalador autocontenido `instalar-fp360-ubuntu.sh` se distribuye por separado con el paquete íntegro 0.9.8 incorporado. No debe confundirse con el instalador normal del repositorio, que todavía no contiene todos los archivos de la aplicación.

## Requisitos
- LXC nuevo Ubuntu 24.04 LTS en Proxmox, IPv4 fija, conectividad a los repositorios Ubuntu.
- Cloudflared ya operativo en el host Proxmox. No instalar otra instancia en el contenedor.
- Conocer la IP de origen del host Proxmox vista desde el contenedor y disponer del dominio público.

Desde el host Proxmox, una vez copiado allí el archivo autocontenido:
```bash
pct push 123 /root/instalar-fp360-ubuntu.sh /root/instalar-fp360-ubuntu.sh
pct enter 123
bash /root/instalar-fp360-ubuntu.sh
```
Sustituir 123 por el CTID real. El asistente pide dominio, correo, IP del proxy y contraseña. Instala dependencias con APT, sin ejecutar una actualización general ni instalar Git o curl. No sobrescribe instalaciones existentes.

## Ruta en el túnel existente
- Hostname público: biblioteca.redfp360.net (o el seleccionado durante la instalación).
- Servicio: HTTP, IP del contenedor:80, no localhost.
- HTTP Host Header: el dominio elegido.
- Redirigir HTTP público a HTTPS y evitar la caché del hostname, especialmente API y descargas.
- No abrir puertos del router. Aislar el segmento del origen y limitar conexiones al host Proxmox. El tramo host-contenedor es HTTP.

Apache confía en CF-Connecting-IP y X-Forwarded-Proto exclusivamente cuando la conexión física procede de la IP configurada del host. El acceso directo de otros equipos se deniega. La recepción de aportaciones permanece cerrada hasta aprobar la configuración de privacidad.

## Verificación
El instalador verifica el paquete, la versión PHP, PDO SQLite, ZipArchive, el estado de SQLite y las peticiones HTTP locales. Se ha probado la configuración Apache/PHP con un proxy simulado y el rechazo de cabeceras falsificadas desde orígenes no autorizados. Falta validar la instalación completa en Ubuntu LXC y el túnel real. No se declara producción estable.
