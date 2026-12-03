# FP360 Biblioteca

**Biblioteca abierta y colaborativa de recursos educativos para Formación Profesional.**

Versión disponible: **0.9.8 — piloto** · PHP + SQLite · Ubuntu 24.04 LTS / Proxmox LXC · Cloudflare Tunnel.

FP360 Biblioteca permite compartir, localizar, previsualizar y reutilizar ejercicios, bancos de actividades, portafolios, pruebas objetivas, unidades didácticas y módulos completos. Está orientada inicialmente a Administración y Gestión y se integra con AulaFP360 Studio. El catálogo es ampliable a otras familias profesionales.

> **Instalación directa desde GitHub disponible.** El archivo [instalar-fp360-ubuntu.sh](instalar-fp360-ubuntu.sh) contiene la distribución completa. El [actualizador](update.sh) descarga y verifica este paquete sin volver a ejecutar el instalador. No se necesita Git, curl, Docker, MariaDB ni una actualización general previa de Ubuntu. El árbol de fuentes del repositorio continúa parcialmente sincronizado; el paquete autocontenido es la distribución operativa. No utilizar el antiguo install.sh.

## Índice

- [Características](#características)
- [Arquitectura y requisitos](#arquitectura-y-requisitos)
- [Instalación desde GitHub](#instalación-desde-github)
- [Configurar Cloudflare Tunnel](#configurar-cloudflare-tunnel)
- [Primera puesta en marcha](#primera-puesta-en-marcha)
- [Guía de utilización](#guía-de-utilización)
- [Administración y seguridad](#administración-y-seguridad)
- [Copias de seguridad y restauración](#copias-de-seguridad-y-restauración)
- [Actualizaciones desde GitHub](#actualizaciones-desde-github)
- [Diagnóstico de incidencias](#diagnóstico-de-incidencias)
- [Pruebas y estado del proyecto](#pruebas-y-estado-del-proyecto)

## Características

| Área | Funciones |
| --- | --- |
| Catálogo | Búsqueda textual FTS5, filtros por familia, ciclo, módulo, resultado de aprendizaje (RA), criterio de evaluación (CE), tipo de recurso y dificultad. |
| Interfaz | Tarjetas y listado compacto, categorías, filtros laterales, tema claro/oscuro y diseño adaptable a móviles. |
| Recursos | Ejercicios, bancos, portafolios, pruebas objetivas, unidades y módulos; paquetes JSON y ZIP compatibles con los formatos admitidos. |
| Fichas | Descripción, autoría, licencia, versión, criterios, actividades, dificultad, contador de descargas y previsualización compatible. |
| Aportaciones | Envío individual o por lotes sin cuenta; validación y moderación previa, control de versiones y detección de archivos idénticos. |
| Descargas | Acceso libre al recurso publicado; selección de varios ejercicios de una página para obtener un banco JSON. |
| Estadísticas | Contadores por recurso, fecha y tipo, evolución diaria y materiales más descargados; no se necesita identificar al descargador. |
| Studio | Edición web integrada, consulta e importación de recursos, aportaciones y asistente de cobertura curricular. |
| Colaboración opcional | Cuentas docentes, borradores persistentes, favoritos, colecciones y grupos de trabajo. |
| Calidad | Revisión técnica y pedagógica, rúbricas, historial por versión e informes imprimibles. No equivale a certificación oficial. |
| Administración | Moderación, usuarios y permisos, seguridad, copias verificadas y recuperación administrativa. |

### Modelo de acceso

Consultar, previsualizar y descargar recursos publicados no exige registro. Aportar tampoco exige una cuenta, una vez habilitadas las subidas. Administradores y revisores sí deben autenticarse. Las cuentas docentes adicionales son voluntarias para las funciones personales.

Las pruebas objetivas publicadas y sus soluciones son abiertas: no deben subirse exámenes reservados ni información del alumnado. El catálogo curricular inicial debe contrastarse con el currículo vigente antes de utilizarlo en una programación oficial.

## Arquitectura y requisitos

~~~text
Internet (HTTPS)
    |
Cloudflare
    | túnel existente
Host Proxmox / cloudflared
    | HTTP :80 por red local protegida
Contenedor Ubuntu LXC
    |-- Apache + PHP
    |-- SQLite local (WAL y FTS5)
    |-- Objetos JSON/ZIP fuera del directorio web
    +-- Copias de seguridad
~~~

| Elemento | Configuración recomendada |
| --- | --- |
| Sistema | Ubuntu 24.04 LTS, LXC nuevo sin privilegios |
| CPU / RAM | 4 vCPU / 4 GiB; swap orientativa 512 MiB |
| Disco | 40 GiB iniciales, ampliables; prever espacio adicional para copias |
| Red | Bridge según instalación, IPv4 fija, DNS y salida HTTPS a GitHub y repositorios Ubuntu |
| PHP | 8.2 o superior, PDO SQLite, ZipArchive y Fileinfo |
| Proxy | Cloudflared ya operativo en el host Proxmox; conocer su IPv4 de origen hacia el LXC |
| Dominio de ejemplo | biblioteca.redfp360.net (debe estar gestionado en Cloudflare) |

El instalador exige Ubuntu 24.04 dentro de LXC. No ejecutarlo en el host Proxmox. No requiere nesting. Mantener SQLite en disco local, no en un montaje SMB/NFS; usar almacenamiento adicional para recursos o copias solo tras diseñar y verificar permisos y recuperación.

## Instalación desde GitHub

### 1. Crear el contenedor

En Proxmox, descargar la plantilla Ubuntu 24.04, crear un LXC nuevo con la configuración anterior, iniciar el contenedor y abrir su consola como root. No hace falta instalar servicios ni ejecutar apt upgrade previamente.

En el host Proxmox, puede consultarse la dirección de origen que utilizará hacia el LXC con **ip route get IP_DEL_LXC**, sustituyendo IP_DEL_LXC por la dirección real. El campo src indica la dirección de origen elegida por el sistema; confirmar que corresponde a cloudflared. No confundirla con la IP del contenedor ni con la IP pública.

### 2. Descargar y ejecutar el instalador

Ejecutar **dentro del LXC**, como root. El enlace fijo y la huella corresponden a la versión piloto publicada y verificada:

~~~bash
apt-get update && apt-get install -y --no-install-recommends wget ca-certificates
cd /root
wget -O instalar.sh https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/5bde1c503051c1374ec557218ad9b456392cd51d/instalar-fp360-ubuntu.sh
printf '%s  %s\n' '3f732c5610448ed0f5856a2e89b4cf74980f2cbd74aae40b6f0b1d9f54e18170' instalar.sh | sha256sum -c - && bash instalar.sh
~~~

La comprobación debe indicar instalar.sh: OK antes de ejecutar. Si wget o la huella fallan, detenerse. La huella comprueba identidad con el artefacto publicado, no sustituye una auditoría ni una firma digital.

El archivo también está disponible en [la rama main](https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/main/instalar-fp360-ubuntu.sh). La huella anterior corresponde exclusivamente al commit fijo.

### 3. Responder al asistente

| Pregunta | Respuesta |
| --- | --- |
| Dominio | biblioteca.redfp360.net, o el dominio elegido |
| Correo del administrador | Dirección real de la persona autorizada |
| IPv4 del host Proxmox | IP de origen desde la que cloudflared llega al LXC |
| Contraseña inicial | Entre 12 y 72 bytes, robusta y confirmada; no se muestra en pantalla |
| Habilitar Studio HTML local / escritorio | S por defecto; N si solo se utilizará el Studio web del mismo dominio o se prefiere un origen HTTPS específico |

Alternativamente se pueden pasar dominio, correo e IP como argumentos; la contraseña siempre se solicita interactivamente. No incluir contraseñas en comandos ni publicarlas en GitHub.

### 4. Qué hace el instalador

1. Valida sistema, entorno LXC, parámetros e inexistencia de instalación previa; bloquea ejecuciones concurrentes.
2. Comprueba el ZIP incorporado mediante SHA-256 e instala las dependencias APT: Apache, PHP CLI, módulo PHP para Apache, PDO SQLite, ZipArchive, SQLite3, Python3, unzip y certificados CA.
3. Verifica los componentes y copia la aplicación, crea los directorios privados e inicializa SQLite y el administrador.
4. Configura Apache con el dominio y el proxy autorizado; si se acepta la opción Studio local, activa CORS solo en studio-api.php. Valida la configuración y arranca el servicio.
5. Ejecuta el diagnóstico de SQLite y las peticiones HTTP locales de portada y API health; si se habilitó Studio local, verifica CORS con GET y OPTIONS.
6. Muestra las instrucciones del túnel y las copias opcionales.

No ejecuta apt upgrade ni apt full-upgrade. No instala Git, curl, cloudflared, Certbot, MySQL ni MariaDB. No modifica Proxmox ni Cloudflare. Si detecta una instalación o intento previo, se detiene sin sobrescribir datos; no borrar directorios para forzar una repetición sin revisar y respaldar.

## Configurar Cloudflare Tunnel

Utilizar el túnel existente en el host Proxmox; no crear otro dentro del LXC. En el [panel Cloudflare](https://dash.cloudflare.com/) o [Cloudflare One](https://one.dash.cloudflare.com/), seleccionar el túnel y añadir una ruta de aplicación publicada. Los nombres de los menús pueden variar.

| Campo | Ejemplo |
| --- | --- |
| Subdominio | biblioteca |
| Dominio | redfp360.net |
| Path | Vacío, para todo el hostname |
| Service URL | http://192.168.1.150:80 (sustituir por la IP real del LXC) |
| HTTP Host Header | biblioteca.redfp360.net |

El HTTP Host Header se establece en los ajustes adicionales HTTP del origen cuando sea necesario. No usar localhost: cloudflared está en el host y Apache en el contenedor. Para un túnel administrado mediante YAML local, añadir la ruta al ingress existente antes de la regla final, conservando las demás aplicaciones. Consultar la documentación oficial antes de recargar.

Configuración adicional:

- Redirigir HTTP público a HTTPS para este hostname en Cloudflare; activar HSTS únicamente tras verificar HTTPS y su alcance.
- Crear una regla de caché que omita el almacenamiento en caché para este hostname, especialmente API y descargas. De otro modo el contador podría no reflejar solicitudes que no llegan a Apache.
- No exigir Cloudflare Access a todo el hostname si se pretende acceso público sin registro. Si se protege administración mediante reglas adicionales, probar que no bloquean el catálogo ni Studio.
- No abrir puertos del router. Restringir el origen a la IP autorizada del host y proteger el segmento local (el tramo host-LXC es HTTP). Si existen réplicas del túnel con distinta IP, la configuración actual requiere adaptación expresa.
- Revisar límites de tamaño de petición y WAF de Cloudflare; pueden ser más restrictivos que Apache.

Documentación oficial: [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/).

## Primera puesta en marcha

1. Abrir https://biblioteca.redfp360.net (o el dominio configurado). Comprobar la portada y https://biblioteca.redfp360.net/studio-api.php?route=health; health debe devolver version 0.9.8 y protocol 1.
2. Entrar desde la opción de acceso docente con el administrador inicial. Probar moderación y estadísticas. No hay recursos de demostración cargados automáticamente.
3. Revisar la privacidad antes de aceptar materiales reales. El catálogo y descargas siguen disponibles, pero las nuevas aportaciones permanecen bloqueadas por defecto.
4. Ejecutar el protocolo de pruebas de aceptación y activar las copias de seguridad.

### Habilitar aportaciones

Editar como root /etc/fp360-biblioteca/privacy.json con un editor disponible. No subir este archivo al repositorio. Debe contener estos campos:

~~~json
{
  "aprobado": false,
  "responsable": "",
  "contacto": "",
  "finalidades_base": "",
  "conservacion": "",
  "destinatarios": "",
  "derechos": ""
}
~~~

Completar cada campo con información real de la entidad responsable. Determinar las finalidades, base jurídica, conservación, destinatarios, contacto y procedimiento de ejercicio de derechos, con la revisión de protección de datos que corresponda. Cambiar aprobado a true únicamente después de dicha aprobación. El aviso provisional no acredita cumplimiento normativo. Conservar propietario root, grupo www-data y permisos 0640.

~~~bash
python3 -m json.tool /etc/fp360-biblioteca/privacy.json >/dev/null
chown root:www-data /etc/fp360-biblioteca/privacy.json
chmod 0640 /etc/fp360-biblioteca/privacy.json
~~~

Comprobar el aviso público desde la web. El control de aportaciones se aplica también a API y borradores. Para cerrar temporalmente nuevas subidas, volver a marcar aprobado como false. No se retiran los materiales ya publicados.

## Guía de utilización

### Consultar y descargar

- Abrir el catálogo sin iniciar sesión. Seleccionar familia, ciclo, módulo, RA, CE, dificultad o tipo; buscar por palabras.
- Abrir la ficha para comprobar título, contenido, autoría, licencia, versión y criterios. Usar la previsualización cuando esté disponible.
- Descargar el archivo y abrirlo o importarlo con la aplicación compatible. Para obtener un banco conjunto, marcar ejercicios individuales de la página y descargar la selección.
- Las preferencias de tema y vista se conservan en el navegador; no se necesita una cuenta.

### Compartir materiales

- Exportar desde Studio el JSON de actividades o instrumento, o el ZIP docente de unidad o módulo. No se admiten archivos arbitrarios.
- Elegir Aportar recurso o la opción de subida múltiple. Completar los metadatos solicitados, autoría, licencia y confirmación de derechos y ausencia de datos privados.
- Hasta cinco archivos por lote; máximo conjunto de 80 MB, sujeto a las restricciones del servidor. Cada archivo se valida de manera independiente.
- El recurso queda pendiente de moderación hasta su aprobación. Para corregir una aportación sin cuenta, enviar una nueva y solicitar al moderador retirar o sustituir la anterior.

### Moderación y calidad

El administrador o revisor autorizado examina los paquetes pendientes, comprueba los datos curriculares y los derechos de publicación y decide aprobar, rechazar o retirar. Se mantienen los estados y las versiones. Las rúbricas técnica y pedagógica se registran por versión, con observaciones e historial. Una valoración favorable no equivale a certificación de la Consejería.

### Estadísticas

El contador se incrementa al servir una descarga autorizada. En un banco conjunto se registra una por cada recurso incluido. El panel administrativo muestra totales, evolución y clasificación. Son solicitudes de descarga, no visitantes únicos ni constancia de que la transferencia haya terminado. No se identifica al descargador en la tabla de estadísticas; los controles antiabuso y registros técnicos son tratamientos separados que deben figurar en la política de privacidad cuando proceda.

### AulaFP360 Studio

Abrir Studio desde la barra del portal (ruta /studio.html). Desde la sección Biblioteca, conectar con la URL pública del portal; seleccionar e importar los recursos compatibles. Los materiales públicos no requieren token; las funciones privadas pueden necesitar cuenta y autorización. Revisar las actividades, criterios y soluciones antes de utilizarlos. El asistente permite detectar déficit de cobertura curricular por criterio y fase. Los exámenes reservados deben prepararse con bancos privados o preguntas nuevas.

La API disponible utiliza /studio-api.php?route=...:

| Método | Ruta | Función |
| --- | --- | --- |
| GET | health | Versión y protocolo |
| GET | catalog | Recursos publicados |
| GET | curriculum | Catálogo curricular |
| GET | me | Identidad autorizada o acceso libre |
| GET | download&id=ID&version=N | Descargar una versión autorizada |
| POST | selection | Combinar ejercicios compatibles |
| POST | publish | Enviar una aportación multipart/form-data |

Las llamadas deben usar HTTPS, respetar los límites, las confirmaciones de derechos y la validación del paquete. En Studio externo, revisar el origen permitido mediante FP360_STUDIO_ORIGINS según la implementación; no abrir CORS indiscriminadamente. La compatibilidad con las ediciones más recientes de Studio y AED está pendiente de validación integral.

## Administración y seguridad

### Directorios

| Ruta | Contenido |
| --- | --- |
| /var/www/fp360-biblioteca | Código de aplicación, herramientas CLI |
| /var/www/fp360-biblioteca/public | Único DocumentRoot |
| /var/lib/fp360-biblioteca/biblioteca.sqlite | SQLite local |
| /var/lib/fp360-biblioteca/objects | Archivos de recursos |
| /var/lib/fp360-biblioteca/backups | Copias |
| /etc/fp360-biblioteca/privacy.json | Configuración privada |
| /etc/apache2/sites-available/fp360-biblioteca.conf | VirtualHost del túnel |
| /var/log/apache2/fp360-biblioteca-error.log | Registro de errores |
| /var/log/apache2/fp360-biblioteca-access.log | Registro de acceso reducido |

No publicar la base de datos, copias, configuraciones privadas, contraseñas ni claves. Mantener el código propiedad de root y los datos accesibles al servicio www-data.

### Protección

- HTTPS obligatorio para operaciones protegidas; Apache confía en las cabeceras del túnel exclusivamente desde la IPv4 de origen configurada.
- Caducidad de sesión tras 30 minutos de inactividad o 8 horas absolutas; tokens de 90 días con máximo de 10 simultáneos.
- Limitación inicial de inicios de sesión: 20 por IP y 8 por correo en 15 minutos. API: 180 por IP y 120 por cuenta por minuto. Aportaciones públicas: 5 archivos/hora/IP y 100/hora global.
- Cuota lógica pública inicial de 20 GiB (FP360_PUBLIC_QUOTA_BYTES), personal de 2 GiB (FP360_QUOTA_BYTES); controlar también espacio real y copias.
- Los límites son configuraciones iniciales, no una defensa completa contra abuso distribuido. Revisar el WAF y la configuración de red.
- El registro de acceso reduce datos, pero el registro de errores y los mecanismos antiabuso pueden tratar datos técnicos. Definir retención y acceso.
- No existe recuperación automática por correo ni verificación automática de direcciones. Las cuentas opcionales requieren la gestión que corresponda.

### Recuperar contraseña o revocar sesiones

Como root dentro del LXC, verificar previamente la identidad y sustituir el correo de ejemplo:

~~~bash
read -rsp 'Nueva contraseña temporal: ' PASS; echo
printf '%s\n' "$PASS" | runuser -u www-data -- php /var/www/fp360-biblioteca/account-admin.php reset-password administrador@ejemplo.es
unset PASS
~~~

La contraseña debe respetar el límite de 12 a 72 bytes. Para revocar sesiones y tokens sin cambiarla:

~~~bash
runuser -u www-data -- php /var/www/fp360-biblioteca/account-admin.php revoke administrador@ejemplo.es
~~~

## Copias de seguridad y restauración

### Copia manual

~~~bash
runuser -u www-data -- bash /var/www/fp360-biblioteca/backup.sh
ls -lh /var/lib/fp360-biblioteca/backups/
~~~

Genera un archivo tar.gz con una copia consistente de SQLite y los objetos referenciados. Comprueba integridad, claves externas y huellas SHA-256. No contiene el código, el VirtualHost ni el aviso de privacidad. Respaldar también esas configuraciones de forma segura, así como la configuración del túnel en Proxmox/Cloudflare por separado. Guardar copias adicionales cifradas fuera del contenedor y definir retención; no se eliminan automáticamente.

### Activar copia diaria opcional

~~~bash
install -m 0644 /var/www/fp360-biblioteca/ops/fp360-backup.{service,timer} /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now fp360-backup.timer
systemctl list-timers fp360-backup.timer
~~~

Hora prevista: 03:15 local del servidor. Comprobar la zona horaria con timedatectl. Si se quiere usar la de Canarias: timedatectl set-timezone Atlantic/Canary. La copia se ejecuta como www-data.

### Verificar y restaurar

Sustituir las rutas de ejemplo por el archivo real. El destino de restauración no puede existir previamente.

~~~bash
python3 /var/www/fp360-biblioteca/maintenance.py verify /ruta/copia.tar.gz
python3 /var/www/fp360-biblioteca/maintenance.py restore /ruta/copia.tar.gz /var/lib/fp360-restaurada
~~~

Este procedimiento **no sustituye la instalación activa**. Antes de intercambiar directorios: validar en un entorno aislado, conservar la copia actual, detener Apache y cualquier escritor o copia programada, revisar propietario y permisos, comprobar compatibilidad de esquema y revocar sesiones y tokens restaurados. No eliminar la base anterior hasta confirmar el resultado. Una restauración antigua puede perder cambios posteriores; no ejecutarla a ciegas. No copiar una base SQLite activa al NAS.

## Actualizaciones desde GitHub

### Procedimiento habitual

Dentro del LXC, como root, descargar el actualizador publicado cada vez. No volver a ejecutar el autoinstalador.

~~~bash
cd /root
wget -O update.sh https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/main/update.sh && bash update.sh
~~~

El actualizador actual está fijado al paquete íntegro 0.9.8 y acepta instalaciones Ubuntu LXC de esa versión. Si ya está instalada, informa de ello y sale sin modificar datos. Las futuras versiones deberán publicarse con un paquete íntegro y un actualizador que declare y pruebe la compatibilidad con la versión de origen. No se descarga automáticamente una versión de desarrollo no validada.

### Comprobar sin modificar la instalación

~~~bash
bash /root/update.sh --check
~~~

### Reparar la misma versión (solo si se necesita)

~~~bash
bash /root/update.sh --reinstall
~~~

Programar una ventana de mantenimiento, comprobar espacio suficiente y cerrar cualquier otro proceso que escriba en SQLite, incluidas tareas CLI. El script comprueba el SHA-256 del autoinstalador y de la carga ZIP, extrae el paquete sin ejecutar el instalador, comprueba el manifiesto y valida el PHP. Bloquea actualizaciones concurrentes, detiene Apache y temporalmente el temporizador si está activo, genera una copia completa, prepara el código y comprueba el esquema sobre una copia de SQLite. Después cambia el código y la base comprobada; mantiene archivos de recursos, configuración de privacidad, VirtualHost y cuenta administrativa. Conserva el código y SQLite anteriores y reactiva Apache. No actualiza el sistema operativo ni instala dependencias nuevas.

Si falla antes de reabrir el servicio, intenta recuperar el código y base anteriores; si no puede hacerlo, mantiene Apache detenido y muestra los directorios de recuperación. Tras iniciar Apache no revierte automáticamente la base para evitar perder escrituras posteriores. Revisar los mensajes y no eliminar las copias. No hay todavía garantía de actualización de extremo a extremo en LXC; probar en un clon antes de usar con recursos reales.

Para verificar el actualizador publicado en esta revisión: [commit 1dd9c71](https://github.com/atreyu1968/Fp360biblioteca/commit/1dd9c71e17e631ef365e61ec738aa6d429f4ecc8). Huella SHA-256 del archivo de ese commit: 99b972ea2b0a1cf7bd9af915ead6857ca7b09a1b9c8117ac413a4ece2833863a.

## Diagnóstico de incidencias

~~~bash
runuser -u www-data -- php /var/www/fp360-biblioteca/diagnostico.php
apache2ctl configtest
systemctl status apache2 --no-pager
tail -n 100 /var/log/apache2/fp360-biblioteca-error.log
df -h
~~~

| Problema | Qué comprobar |
| --- | --- |
| wget no descarga | DNS del LXC, salida a Internet y certificados CA; comprobar el enlace y no omitir TLS |
| APT falla | Conectividad, repositorios Ubuntu, reloj y espacio libre |
| Error 502 de Cloudflare | Apache activo, IP y puerto del LXC, conectividad desde Proxmox y ruta del túnel |
| Error 403 | IP de origen del proxy autorizada, Host Header exacto y cabecera HTTPS del túnel |
| No permite subir | Aviso aprobado, HTTPS, tamaño y formato del paquete, cuotas, WAF y espacio |
| No aparece un recurso | Estado de moderación, clasificación y filtros |
| No aumenta el contador | Caché de Cloudflare, descarga real, recurso publicado |
| No permite acceder al administrador | HTTPS reconocido, cuenta activa, credenciales y límites de intentos |
| SQLite ocupado o sin espacio | Procesos concurrentes, disco local, permisos, copias y estado del WAL |
| Actualizador cancela | Versión de origen, huella, dependencias o copia en curso; revisar el mensaje antes de repetir |

No desactivar controles de seguridad ni aplicar chmod 777 para resolver problemas. No compartir públicamente logs que contengan información personal o credenciales.

## Pruebas y estado del proyecto

### Protocolo de aceptación

En un LXC aislado con materiales ficticios, verificar catálogo sin cuenta, aportación individual y por lotes, moderación, previsualización, descargas y recuentos, Studio, retirada de recursos, permisos, privacidad, copias y restauración. Probar en móvil y ordenador. Comprobar también actualización en un clon con recursos, estadísticas y configuración existentes. No abrir el servicio al público antes de completar estas verificaciones.

- Distribución 0.9.8: 73 componentes verificados; 16 bloques locales superados, uno bloqueado (pruebas HTTP completas con PDO SQLite y ZipArchive).
- Se han renderizado las plantillas en Chromium con datos ficticios. No son capturas de producción.
- Configuración Apache/PHP comprobada con proxy simulado y rechazo de orígenes no autorizados.
- Autoinstalador publicado: identidad comprobada con su original.
- Actualizador publicado: sintaxis Bash, extracción del paquete, 73 componentes y rechazo de instalador manipulado comprobados. Sustitución real de código y SQLite, recuperación y túnel en Ubuntu LXC todavía pendientes de ensayo.
- Pendientes: instalación completa en Ubuntu LXC, pruebas de extremo a extremo, validación con las versiones actuales de Studio/AED, revisión jurídica del aviso, auditoría independiente y sincronización íntegra del árbol de fuentes.

No se declara versión estable 1.0.0. No se ha desplegado automáticamente en un servidor.

### Documentación complementaria

- [Instalación Ubuntu LXC](INSTALACION-UBUNTU-LXC.md)
- [Historial de cambios](CHANGELOG.md)
- [Autoinstalador publicado](instalar-fp360-ubuntu.sh)
- [Actualizador publicado](update.sh)
- Ayuda integrada en la aplicación: /ayuda.html

### Autoría y licencias

Respetar las licencias y derechos de cada recurso. La disponibilidad pública del repositorio no implica por sí sola una licencia de software de código abierto ni autorización ilimitada de redistribución. No se atribuye al proyecto carácter oficial de la Consejería de Educación ni certificación de materiales. Utilizar las licencias y condiciones que correspondan a cada aportación, con la autorización de sus titulares.


## Conexión con Studio AED (rama de desarrollo)

La integración de la edición independiente de Studio se ha publicado en [studioFP360, rama desarrollo/aed-reconstruccion](https://github.com/atreyu1968/studioFP360/tree/desarrollo/aed-reconstruccion). El HTML y las fuentes incorporan Biblioteca FP360. No se ha sustituido la rama estable main de Studio ni el Studio 0.3.2 incluido en Biblioteca 0.9.8.

### Instalaciones nuevas

El autoinstalador ya incluye la configuración de conexión. Tras pedir los datos de instalación, pregunta **¿Habilitar Studio HTML local / escritorio? [S/n]**. Al confirmar, crea y activa /etc/apache2/conf-available/fp360-studio-origins.conf con FP360_STUDIO_ORIGINS=null únicamente para studio-api.php. Comprueba GET y OPTIONS antes de dar por terminada la instalación. No se descarga un segundo script.

Origin null también permite otros orígenes opacos, no exclusivamente Studio. La API sigue sujeta a HTTPS, moderación, límites y permisos; no se envían cookies ni tokens desde el conector. Si solo se usa el Studio alojado en la Biblioteca, elegir N. Para un Studio web externo, es preferible autorizar su origen HTTPS exacto.

### Instalaciones existentes

No repetir el autoinstalador. Descargar el actualizador y ejecutar su modo específico:

~~~bash
cd /root
wget -O update.sh https://raw.githubusercontent.com/atreyu1968/Fp360biblioteca/main/update.sh && bash update.sh --studio-config --local
~~~

El actualizador verifica la huella del instalador publicado y llama exclusivamente a su modo de configuración de Studio. Solicita confirmación; conserva el VirtualHost, SQLite, recursos y configuración de privacidad. Si la configuración o recarga de Apache falla, intenta recuperar la configuración anterior.

### Modificar o desactivar la conexión

En instalaciones nuevas, o después del procedimiento anterior, queda disponible una copia local del instalador como herramienta administrativa:

~~~bash
fp360-installer --studio-config --local
# Autorizar un origen HTTPS exacto en lugar de null:
fp360-installer --studio-config https://studio.ejemplo.es
# Deshabilitar los orígenes adicionales:
fp360-installer --studio-config --disable
~~~

Cada comando reemplaza la lista de orígenes adicionales; se pueden indicar varios orígenes HTTPS y/o --local en la misma ejecución. No utilizar comodines. Se mantiene la conexión del Studio servido en el mismo dominio. El antiguo habilitar-studio.sh ya no es necesario.

### Utilización

En Studio: menú **Biblioteca FP360**, Conectar / buscar; importa actividades, bancos, instrumentos y paquetes docentes compatibles. Comparte ejercicios de un módulo, instrumento activo o unidad/módulo con confirmación de derechos y publicación de soluciones. El servidor predeterminado es https://biblioteca.redfp360.net/studio-api.php. Las aportaciones requieren privacidad aprobada y moderación.

**Comprobaciones:** sintaxis Bash, integridad de 73 archivos, GET y OPTIONS con Origin null y un origen HTTPS autorizado, rechazo de un origen no autorizado y ausencia de la variable en otros PHP, mediante Apache y la API original en un entorno de prueba. Instalación completa Ubuntu LXC, CORS a través del túnel real, compatibilidad de plantillas AED recientes y prueba integral de subida/descarga siguen pendientes. La versión de la aplicación permanece en 0.9.8; se ha actualizado el procedimiento de instalación y configuración, no el esquema de datos.
