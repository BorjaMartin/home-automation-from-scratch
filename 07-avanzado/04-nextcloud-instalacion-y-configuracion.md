# Instalación y Configuración de Nextcloud

## Introducción

**Nextcloud** es tu alternativa privada y de código abierto a Google Drive, Dropbox e iCloud. Con Nextcloud puedes tener tu propia nube privada con sincronización de archivos, galería de fotos, calendario, contactos y mucho más, todo funcionando en tu propio servidor.

---

## ¿Qué es Nextcloud?

Nextcloud es una plataforma completa de colaboración que incluye:

- ✅ **Google Drive alternativa** - Almacenamiento y sincronización de archivos
- ✅ **Google Photos alternativa** - Galería de fotos con auto-upload
- ✅ **Google Calendar alternativa** - Calendario sincronizado
- ✅ **Google Contacts alternativa** - Contactos sincronizados
- ✅ **Colaboración** - Office online para editar documentos
- ✅ **Sincronización automática** - Móvil, PC, tablet siempre sincronizados
- ✅ **Compartir archivos** - Enlaces seguros para compartir
- ✅ **100% privado** - Tus datos, tu servidor, tu control

---

## Requisitos Previos

Antes de comenzar, asegúrate de tener:

- ✅ Docker y Docker Compose instalados ([Guía de instalación](../03-docker-y-docker-compose/03-instalacion-docker-compose.md))
- ✅ Al menos 20 GB de espacio libre en disco
- ✅ 2 GB de RAM mínimo (4 GB recomendado)
- ✅ Acceso SSH al servidor
- ✅ Firewall configurado

---

## Paso 1: Añadir Nextcloud al docker-compose.yml

Edita tu archivo `docker-compose.yml`:

```bash
nano ~/servidor/docker-compose.yml
```

Añade este bloque antes de la sección `networks:`:

```yaml
  # ============================================
  # NEXTCLOUD - Nube privada
  # ============================================
  nextcloud-db:
    image: mariadb:11
    container_name: nextcloud-db
    restart: unless-stopped
    command: --transaction-isolation=READ-COMMITTED --log-bin=binlog --binlog-format=ROW
    volumes:
      - ./nextcloud/db:/var/lib/mysql
    environment:
      - MYSQL_ROOT_PASSWORD=nextcloud_root_pass_CHANGE_THIS
      - MYSQL_PASSWORD=nextcloud_pass_CHANGE_THIS
      - MYSQL_DATABASE=nextcloud
      - MYSQL_USER=nextcloud
    networks:
      - servidor_network

  nextcloud:
    image: nextcloud:latest
    container_name: nextcloud
    restart: unless-stopped
    ports:
      - "8081:80"
    volumes:
      - ./nextcloud/html:/var/www/html
      - ./nextcloud/data:/var/www/html/data
      - ./nextcloud/config:/var/www/html/config
      - ./nextcloud/apps:/var/www/html/custom_apps
    environment:
      - MYSQL_HOST=nextcloud-db
      - MYSQL_DATABASE=nextcloud
      - MYSQL_USER=nextcloud
      - MYSQL_PASSWORD=nextcloud_pass_CHANGE_THIS
      - NEXTCLOUD_ADMIN_USER=admin
      - NEXTCLOUD_ADMIN_PASSWORD=admin_CHANGE_THIS
      - NEXTCLOUD_TRUSTED_DOMAINS=localhost 192.168.1.33
      - OVERWRITEPROTOCOL=http
    depends_on:
      - nextcloud-db
    networks:
      - servidor_network
```

**⚠️ IMPORTANTE**: Cambia las contraseñas antes de guardar:

```yaml
MYSQL_ROOT_PASSWORD=TuContraseñaSegura123!
MYSQL_PASSWORD=TuContraseñaSegura456!
NEXTCLOUD_ADMIN_PASSWORD=TuContraseñaAdmin789!
```

**Nota sobre NEXTCLOUD_TRUSTED_DOMAINS**: 
- Si usas Tailscale, añade tu IP de Tailscale: `100.81.249.99`
- Si accedes desde red local, añade tu IP local: `192.168.1.33`
- Ejemplo: `NEXTCLOUD_TRUSTED_DOMAINS=localhost 192.168.1.33 100.81.249.99`

Guarda el archivo: `Ctrl+O`, `Enter`, `Ctrl+X`

---

## Paso 2: Crear Directorios y Levantar Servicios

Crea las carpetas necesarias:

```bash
# Crear carpetas
mkdir -p ~/servidor/nextcloud/{db,html,data,config,apps}

# Configurar permisos correctos (usuario www-data = UID 33)
sudo chown -R 33:33 ~/servidor/nextcloud/html
sudo chown -R 33:33 ~/servidor/nextcloud/data
sudo chown -R 33:33 ~/servidor/nextcloud/config
sudo chown -R 33:33 ~/servidor/nextcloud/apps
```

Inicia los servicios:

```bash
cd ~/servidor
docker compose up -d nextcloud-db nextcloud
```

Espera a que Nextcloud termine de inicializar. Verifica los logs:

```bash
docker logs -f nextcloud
```

**Espera a ver este mensaje:**
```
Nextcloud was successfully installed
```

Presiona `Ctrl+C` para salir de los logs.

---

## Paso 3: Abrir Puerto en Firewall

Permite el acceso al puerto de Nextcloud:

```bash
sudo ufw allow 8081/tcp
sudo ufw status
```

---

## Paso 4: Acceder a Nextcloud

### Desde navegador (con Tailscale activo):
```
http://TU_IP_TAILSCALE:8081
```

### Desde red local:
```
http://TU_IP_LOCAL:8081
```

Ejemplo:
- Tailscale: `http://100.81.249.99:8081`
- Red local: `http://192.168.1.33:8081`

---

## Paso 5: Primer Acceso

Deberías ver la pantalla de bienvenida de Nextcloud.

**Iniciar sesión con:**
- **Usuario**: `admin`
- **Contraseña**: La que configuraste en `NEXTCLOUD_ADMIN_PASSWORD`

---

## Paso 6: Configuración Inicial

### Instalar aplicaciones recomendadas

Después del login, verás un wizard de configuración. Instala las aplicaciones recomendadas:

- ✅ **Calendar** (Calendario)
- ✅ **Contacts** (Contactos)
- ✅ **Talk** (Videollamadas)
- ✅ **Mail** (Cliente email)
- ✅ **Deck** (Gestión de proyectos tipo Trello)

Haz clic en **"Install recommended apps"**

### Configurar usuario

Puedes configurar tu nombre completo y email ahora, o hacerlo después desde Settings.

**Skip** si prefieres configurarlo después.

---

## Paso 7: Configuración de Seguridad

### Configurar servidor de email (SMTP)

Para recibir notificaciones y recuperar contraseñas, configura el servidor de email:

**Settings → Administration → Basic settings**

Configuración para Gmail:

```
Email server:
SMTP: smtp.gmail.com
Port: 587
Encryption: STARTTLS
From address: tu-email@gmail.com
Authentication: Login
Credentials: tu-email@gmail.com / [app password]
```

**⚠️ Para Gmail, necesitas crear "App Password":**

1. Ve a https://myaccount.google.com/security
2. Activa **2-Step Verification** si no está activado
3. Ve a **App passwords**
4. Genera una contraseña para "Nextcloud"
5. Usa esa contraseña en lugar de tu contraseña normal

### Configuración de seguridad

**Settings → Administration → Security**

- ✅ **Enforce HTTPS** (después de configurar SSL)
- ✅ **Enable two-factor authentication** (recomendado)
- **Rate limiting**: Enabled
- **Trusted domains**: Ya configurado en docker-compose

---

## Paso 8: Instalar Apps Esenciales

Ve a **Apps** y busca las siguientes aplicaciones:

### Photos (reemplazo de Google Photos)
```
Search: "Photos"
Click "Download and enable"
```

### Memories (línea de tiempo de fotos)
```
Search: "Memories"
Click "Download and enable"
```

### Notes (notas tipo Google Keep)
```
Search: "Notes"
Click "Download and enable"
```

### Tasks (tareas tipo Google Tasks)
```
Search: "Tasks"
Click "Download and enable"
```

### Backup (backups automáticos)
```
Search: "Backup"
Click "Download and enable"
```

---

## Paso 9: Configurar Sincronización Automática

### Móvil - Android/iOS

**1. Instalar app oficial:**
- **Android**: Play Store → "Nextcloud"
- **iOS**: App Store → "Nextcloud"

**2. Configurar conexión:**

Abre la app y configura:
```
Server address: http://TU_IP_TAILSCALE:8081
(Asegúrate que Tailscale está activo)

Username: admin
Password: [tu contraseña]
```

**3. Activar auto-upload de fotos:**

```
Settings → Auto upload
Source folder: Camera
Destination folder: /Photos
Upload via: WiFi + Mobile data (o solo WiFi)
```

### PC - Windows/Mac/Linux

**1. Descargar cliente:**
```
https://nextcloud.com/install/#install-clients
```

**2. Configurar:**

```
Server: http://TU_IP_TAILSCALE:8081
User: admin
Password: [tu contraseña]

Select folders to sync:
✅ Documents
✅ Photos
✅ [carpetas que quieras]

Local folder: C:\Users\TuUsuario\Nextcloud (o la que quieras)
```

---

## Paso 10: Personalización

### Apariencia

**Settings → Personal → Appearance:**
```
Theme: Dark (o Light)
Language: Español
Locale: Spain
```

### Perfil

**Settings → Personal → Profile:**
```
Full name: Tu nombre
Email: tu-email@gmail.com
Phone: [opcional]
Address: [opcional]
Avatar: Upload foto
```

---

## Paso 11: Añadir Monitor en Uptime Kuma

Si tienes Uptime Kuma configurado, añade un monitor para Nextcloud:

**Uptime Kuma → Add New Monitor:**

```
Monitor Type: HTTP(s)
Friendly Name: Nextcloud
URL: http://localhost:8081
Heartbeat Interval: 60 seconds
Expected Status Code: 200
```

**Save**

---

## Paso 12: Seguridad Avanzada (Recomendado)

### Crear usuario normal para uso diario

Es buena práctica crear un usuario normal y reservar "admin" solo para administración.

**Settings → Users → Add user:**

```
Username: tu-nombre (ej: borja)
Display name: Tu Nombre
Email: tu-email@gmail.com
Password: [contraseña segura]
Groups: admin (o crear grupo "family")
```

**Usar este usuario para el día a día.**  
**Reservar "admin" solo para administración.**

### Habilitar 2FA (autenticación de dos factores)

**Settings → Personal → Security:**

```
Two-Factor Authentication:
→ Enable TOTP (Google Authenticator, Authy)
→ Escanear QR con app
→ Introducir código de verificación
→ Guardar códigos de backup en lugar seguro
```

---

## Paso 13: Estructura de Carpetas Recomendada

Crea una estructura organizada:

**Files → Create folders:**

```
📁 Documents/
   ├── 📁 Personal/
   ├── 📁 Work/
   └── 📁 Scans/

📁 Photos/
   ├── 📁 2024/
   ├── 📁 2025/
   └── 📁 Family/

📁 Backup/
   ├── 📁 Phone/
   └── 📁 PC/

📁 Shared/
   └── (compartir con otros)
```

---

## Paso 14: Compartir Archivos con Enlaces

Para compartir archivos con otras personas:

**Click derecho en archivo/carpeta → Share:**

```
Share link:
✅ Set expiration date (opcional)
✅ Set password (recomendado)
✅ Allow editing (opcional)
✅ Hide download (opcional)

Copy link → Compartir con quien quieras
```

Incluso sin Nextcloud, pueden ver/descargar archivos usando el enlace.

---

## Paso 15: Configuración de Rendimiento (Opcional)

Para mejorar el rendimiento, puedes añadir Redis como cache.

### Editar config.php

```bash
nano ~/servidor/nextcloud/config/config.php
```

Añade antes del último `);`:

```php
  'memcache.local' => '\\OC\\Memcache\\APCu',
  'memcache.distributed' => '\\OC\\Memcache\\Redis',
  'memcache.locking' => '\\OC\\Memcache\\Redis',
  'redis' => 
  array (
    'host' => 'nextcloud-redis',
    'port' => 6379,
  ),
```

Guarda: `Ctrl+O`, `Enter`, `Ctrl+X`

### Añadir Redis al docker-compose.yml

```bash
nano ~/servidor/docker-compose.yml
```

Añade este servicio:

```yaml
  nextcloud-redis:
    image: redis:alpine
    container_name: nextcloud-redis
    restart: unless-stopped
    networks:
      - servidor_network
```

Guarda y recrea:

```bash
docker compose up -d nextcloud-redis
docker compose restart nextcloud
```

---

## Paso 16: Mantenimiento

### Configurar Cron para tareas en segundo plano

Nextcloud necesita ejecutar tareas periódicamente. Configura un cron job:

```bash
# Editar crontab
crontab -e
```

Añade esta línea:

```bash
# Nextcloud cron - cada 5 minutos
*/5 * * * * docker exec -u www-data nextcloud php cron.php
```

Guarda: `Ctrl+O`, `Enter`, `Ctrl+X`

### Configurar en Nextcloud

**Settings → Administration → Basic settings:**

```
Background jobs: Cron (en lugar de AJAX)
```

---

## Verificación Final

### Checklist:

```
✅ Nextcloud accesible: http://TU_IP:8081
✅ Login con admin funciona
✅ Apps instaladas (Photos, Calendar, etc.)
✅ Usuario personal creado
✅ 2FA habilitado (recomendado)
✅ App móvil instalada y sincronizando
✅ Cliente PC instalado y sincronizando
✅ Monitor en Uptime Kuma activo
✅ Cron configurado
✅ SMTP configurado
```

---

## Resumen

Ya tienes Nextcloud funcionando con:

**ACCESO:**
```
http://TU_IP_TAILSCALE:8081 (vía Tailscale)
http://TU_IP_LOCAL:8081 (red local)
```

**USUARIOS:**
```
admin / [tu-contraseña-admin]
[tu-usuario] / [tu-contraseña]
```

**APPS INSTALADAS:**
- ✅ Files (archivos)
- ✅ Photos (galería)
- ✅ Calendar (calendario)
- ✅ Contacts (contactos)
- ✅ Notes (notas)
- ✅ Tasks (tareas)

**SINCRONIZACIÓN:**
- ✅ App móvil configurada
- ✅ Cliente PC configurado
- ✅ Auto-upload fotos activo

**SEGURIDAD:**
- ✅ 2FA habilitado
- ✅ Contraseñas seguras
- ✅ Monitored por Uptime Kuma

---

## Solución de Problemas

### Nextcloud no inicia

```bash
# Ver logs
docker logs nextcloud

# Verificar permisos
sudo chown -R 33:33 ~/servidor/nextcloud/html
sudo chown -R 33:33 ~/servidor/nextcloud/data

# Verificar base de datos
docker logs nextcloud-db
```

### Error de conexión a base de datos

```bash
# Verificar que la base de datos está corriendo
docker ps | grep nextcloud-db

# Verificar logs de la base de datos
docker logs nextcloud-db

# Reiniciar servicios
docker compose restart nextcloud-db nextcloud
```

### No puedo acceder desde fuera

- Verifica que Tailscale esté activo
- Verifica firewall: `sudo ufw status`
- Verifica que el servicio esté corriendo: `docker ps`
- Verifica NEXTCLOUD_TRUSTED_DOMAINS en docker-compose.yml

### Problemas de rendimiento

- Añade Redis para cache (Paso 15)
- Verifica espacio en disco: `df -h`
- Revisa uso de memoria: `docker stats`

---

## Próximos Pasos

1. ✅ **Nextcloud configurado** - Ya tienes tu nube privada funcionando
2. ⏭️ **Configura acceso remoto seguro** - [Tailscale VPN](./02-tailscale-vpn.md) o [Cloudflare Tunnel](./01-cloudflare-tunnel.md)
3. ⏭️ **Añade más servicios NAS** - Jellyfin, PhotoPrism según tus necesidades
4. ⏭️ **Configura backups automáticos** - Protege tus datos
5. ⏭️ **Explora más apps** - Nextcloud tiene cientos de aplicaciones disponibles

---

## Recursos Adicionales

- [Documentación oficial de Nextcloud](https://docs.nextcloud.com/)
- [Apps disponibles para Nextcloud](https://apps.nextcloud.com/)
- [Comunidad Nextcloud](https://help.nextcloud.com/)
- [Guía de sincronización](https://docs.nextcloud.com/desktop/)

---

**¡Disfruta de tu nube privada con Nextcloud! ☁️**

