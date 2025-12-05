# Servidor NAS con Docker

## Introducción

Un **NAS (Network Attached Storage)** es un servidor de almacenamiento en red que permite centralizar tus archivos, fotos, documentos y medios, accesibles desde cualquier dispositivo en tu red local o remotamente.

Con Docker, puedes crear un servidor NAS completo con múltiples servicios que reemplazan a soluciones comerciales como Google Drive, Dropbox o iCloud, manteniendo tus datos 100% privados en tu propio servidor.

---

## ¿Qué es un NAS?

Un NAS te permite:

- ✅ **Almacenamiento centralizado**: Todos tus archivos en un solo lugar
- ✅ **Acceso desde cualquier dispositivo**: PC, móvil, tablet
- ✅ **Sincronización automática**: Tus archivos siempre actualizados
- ✅ **Backup centralizado**: Respaldos automáticos de todos tus dispositivos
- ✅ **Compartir archivos**: Enlaces seguros para compartir con otros
- ✅ **Servicios multimedia**: Streaming de música y video
- ✅ **100% privado**: Tus datos, tu servidor, tu control

---

## Stack de Servicios NAS

### Nextcloud - Nube Privada Completa

**Nextcloud** es la alternativa de código abierto a Google Drive, Dropbox e iCloud. Incluye:

- 📁 **Almacenamiento de archivos** con sincronización
- 📸 **Galería de fotos** (alternativa a Google Photos)
- 📅 **Calendario** y **Contactos**
- 📝 **Notas** y **Tareas**
- 💬 **Videollamadas** (Talk)
- 📧 **Cliente de email**
- 📊 **Gestión de proyectos** (Deck)
- 🔗 **Compartir archivos** con enlaces seguros

**Guía completa**: [Instalación y Configuración de Nextcloud](./04-nextcloud-instalacion-y-configuracion.md)

### Otros Servicios NAS Comunes

#### Jellyfin - Servidor Multimedia
- Streaming de películas y series
- Biblioteca de música
- Transmisión a cualquier dispositivo
- Alternativa a Plex/Jellyfin

#### PhotoPrism - Gestión de Fotos con IA
- Organización automática con IA
- Búsqueda facial
- Etiquetado inteligente
- Alternativa avanzada a Google Photos

#### Samba - Compartir Archivos en Red Local
- Acceso tipo Windows compartido
- Compatible con Windows, Mac, Linux
- Para acceso directo desde explorador de archivos

#### Syncthing - Sincronización P2P
- Sincronización entre dispositivos
- Sin servidor central
- Cifrado de extremo a extremo

---

## Arquitectura Recomendada

```
┌─────────────────────────────────────┐
│     Servidor NAS (Docker)           │
│                                     │
│  ┌──────────┐  ┌──────────┐       │
│  │ Nextcloud│  │ Jellyfin  │       │
│  │ (Puerto  │  │ (Puerto   │       │
│  │  8081)   │  │  8096)    │       │
│  └──────────┘  └──────────┘       │
│                                     │
│  ┌──────────┐  ┌──────────┐       │
│  │PhotoPrism│  │  Samba    │       │
│  │ (Puerto  │  │ (Puerto   │       │
│  │  2342)   │  │  445)     │       │
│  └──────────┘  └──────────┘       │
│                                     │
│  ┌──────────────────────────┐       │
│  │   Base de Datos (MariaDB)│      │
│  └──────────────────────────┘       │
│                                     │
│  ┌──────────────────────────┐       │
│  │   Redis (Cache)          │       │
│  └──────────────────────────┘       │
└─────────────────────────────────────┘
```

---

## Requisitos Previos

Antes de comenzar, asegúrate de tener:

- ✅ Docker y Docker Compose instalados ([Guía de instalación](../03-docker-y-docker-compose/03-instalacion-docker-compose.md))
- ✅ Al menos 50 GB de espacio libre en disco
- ✅ 4 GB de RAM mínimo (8 GB recomendado)
- ✅ Acceso SSH al servidor
- ✅ Firewall configurado ([Guía de firewall](../02-servidor-local/recursos/setup-servidor.sh))

---

## Estructura de Directorios

Crea la siguiente estructura para organizar tus servicios NAS:

```bash
mkdir -p ~/servidor/{nextcloud,jellyfin,photoprism,samba}/{data,config}
```

O usando el script de configuración:

```bash
# El script setup-servidor.sh ya crea estas carpetas
~/servidor/
├── nextcloud/
│   ├── db/          # Base de datos
│   ├── html/        # Archivos de Nextcloud
│   ├── data/        # Datos de usuarios
│   ├── config/      # Configuración
│   └── apps/        # Apps personalizadas
├── jellyfin/
│   ├── config/      # Configuración
│   └── data/        # Medios (películas, música)
└── photoprism/
    ├── storage/     # Fotos originales
    ├── import/      # Importación
    └── cache/       # Cache e índices
```

---

## Servicios Principales

### 1. Nextcloud

**Puerto**: 8081  
**Descripción**: Nube privada completa con sincronización, calendario, contactos y más.

**Guía completa**: [Instalación y Configuración de Nextcloud](./04-nextcloud-instalacion-y-configuracion.md)

**Características principales**:
- Sincronización de archivos multiplataforma
- Galería de fotos con auto-upload desde móvil
- Calendario y contactos sincronizados
- Apps adicionales (Notes, Tasks, Deck, etc.)
- Compartir archivos con enlaces seguros
- Cliente de escritorio y móvil oficial

### 2. Jellyfin (Opcional)

**Puerto**: 8096  
**Descripción**: Servidor de medios para streaming de películas y música.

**Uso típico**:
- Biblioteca de películas y series
- Streaming a TV, móvil, tablet
- Transcodificación automática
- Subtítulos y metadatos automáticos

### 3. PhotoPrism (Opcional)

**Puerto**: 2342  
**Descripción**: Gestión avanzada de fotos con reconocimiento facial e IA.

**Características**:
- Organización automática con IA
- Reconocimiento facial
- Búsqueda por objetos, lugares, personas
- Mapas y líneas de tiempo

### 4. Samba (Opcional)

**Puerto**: 445  
**Descripción**: Compartir archivos en red local (acceso tipo Windows).

**Uso típico**:
- Acceso directo desde explorador de archivos
- Compatible con Windows, Mac, Linux
- Para uso en red local

---

## Configuración del Firewall

Asegúrate de abrir los puertos necesarios:

```bash
# Nextcloud
sudo ufw allow 8081/tcp

# Jellyfin (si lo usas)
sudo ufw allow 8096/tcp

# PhotoPrism (si lo usas)
sudo ufw allow 2342/tcp

# Samba (si lo usas)
sudo ufw allow 445/tcp

# Verificar
sudo ufw status
```

---

## Docker Compose Base

Ejemplo de estructura básica para múltiples servicios NAS:

```yaml
version: '3.8'

services:
  # Nextcloud Database
  nextcloud-db:
    image: mariadb:11
    container_name: nextcloud-db
    restart: unless-stopped
    volumes:
      - ./nextcloud/db:/var/lib/mysql
    environment:
      - MYSQL_ROOT_PASSWORD=CHANGE_THIS
      - MYSQL_PASSWORD=CHANGE_THIS
      - MYSQL_DATABASE=nextcloud
      - MYSQL_USER=nextcloud
    networks:
      - nas_network

  # Nextcloud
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
    environment:
      - MYSQL_HOST=nextcloud-db
      - MYSQL_DATABASE=nextcloud
      - MYSQL_USER=nextcloud
      - MYSQL_PASSWORD=CHANGE_THIS
      - NEXTCLOUD_ADMIN_USER=admin
      - NEXTCLOUD_ADMIN_PASSWORD=CHANGE_THIS
    depends_on:
      - nextcloud-db
    networks:
      - nas_network

networks:
  nas_network:
    name: nas_network
```

**⚠️ IMPORTANTE**: Cambia todas las contraseñas antes de usar en producción.

---

## Recomendaciones de Seguridad

1. **Contraseñas seguras**: Usa contraseñas únicas y complejas para cada servicio
2. **HTTPS**: Configura SSL/TLS después de la instalación inicial
3. **Autenticación de dos factores**: Habilita 2FA en Nextcloud
4. **Backups regulares**: Configura backups automáticos de tus datos
5. **Firewall**: Solo abre los puertos necesarios
6. **Actualizaciones**: Mantén los contenedores actualizados

---

## Acceso Remoto

Para acceder a tus servicios NAS desde fuera de casa:

### Opción 1: Tailscale VPN (Recomendado)
- VPN mesh fácil de configurar
- Acceso seguro sin abrir puertos
- [Guía de Tailscale](./02-tailscale-vpn.md)

### Opción 2: Cloudflare Tunnel
- Acceso web sin VPN
- SSL automático
- [Guía de Cloudflare Tunnel](./01-cloudflare-tunnel.md)

---

## Mantenimiento

### Backups

Configura backups regulares de:
- Bases de datos (MariaDB)
- Archivos de configuración
- Datos de usuarios

Ejemplo de script de backup:

```bash
#!/bin/bash
# Backup de Nextcloud

BACKUP_DIR="/backups/nextcloud"
DATE=$(date +%Y%m%d_%H%M%S)

# Backup de base de datos
docker exec nextcloud-db mysqldump -u nextcloud -pPASSWORD nextcloud | gzip > "$BACKUP_DIR/db_$DATE.sql.gz"

# Backup de datos
tar -czf "$BACKUP_DIR/data_$DATE.tar.gz" ~/servidor/nextcloud/data

# Eliminar backups antiguos (más de 30 días)
find "$BACKUP_DIR" -name "*.gz" -mtime +30 -delete
```

### Actualizaciones

Actualiza los contenedores regularmente:

```bash
# Ver imágenes desactualizadas
docker images

# Actualizar Nextcloud
cd ~/servidor
docker compose pull nextcloud
docker compose up -d nextcloud

# Verificar que funciona
docker logs -f nextcloud
```

---

## Solución de Problemas Comunes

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

### Problemas de rendimiento

- Añade Redis para cache (ver guía de Nextcloud)
- Verifica espacio en disco: `df -h`
- Revisa uso de memoria: `docker stats`

### No puedo acceder desde fuera

- Verifica que Tailscale/Cloudflare Tunnel esté activo
- Verifica firewall: `sudo ufw status`
- Verifica que el servicio esté corriendo: `docker ps`

---

## Próximos Pasos

1. ✅ **Instala Nextcloud**: Sigue la [guía completa de Nextcloud](./04-nextcloud-instalacion-y-configuracion.md)
2. ⏭️ **Configura acceso remoto**: [Tailscale VPN](./02-tailscale-vpn.md) o [Cloudflare Tunnel](./01-cloudflare-tunnel.md)
3. ⏭️ **Añade más servicios**: Jellyfin, PhotoPrism según tus necesidades
4. ⏭️ **Configura backups**: Automatiza backups regulares
5. ⏭️ **Monitorea**: Añade servicios a Uptime Kuma para monitorización

---

## Recursos Adicionales

- [Documentación oficial de Nextcloud](https://docs.nextcloud.com/)
- [Documentación oficial de Jellyfin](https://jellyfin.org/docs/)
- [Documentación oficial de PhotoPrism](https://docs.photoprism.org/)
- [Comunidad Nextcloud](https://help.nextcloud.com/)

---

**¡Comienza con Nextcloud siguiendo la [guía completa de instalación](./04-nextcloud-instalacion-y-configuracion.md)!**

