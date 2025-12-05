# Monitorización y Recuperación Automática

## Introducción

En un entorno de producción, es crucial tener sistemas que monitoreen el estado de tus contenedores y servicios, y que puedan recuperarse automáticamente ante fallos. Este documento cubre tres componentes esenciales:

1. **Autoheal** - Reinicio automático de contenedores que fallen
2. **Uptime Kuma** - Monitorización de servicios con notificaciones
3. **Watchdog del sistema** - Reinicio automático del servidor ante fallos críticos

---

## 1. Autoheal para Docker

### ¿Qué es Autoheal?

**Autoheal** es un contenedor que monitorea otros contenedores Docker y los reinicia automáticamente si detecta que están en estado "unhealthy" (no saludable) o si se detienen inesperadamente.

### ¿Por qué es importante?

- **Alta disponibilidad**: Tus servicios se recuperan automáticamente sin intervención manual
- **Detección proactiva**: Detecta problemas antes de que afecten a los usuarios
- **Menos trabajo manual**: No necesitas estar pendiente de reiniciar servicios caídos

### Instalación con Docker Compose

Crea o actualiza tu `docker-compose.yml`:

```yaml
version: '3.8'

services:
  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=all
      - CURL_TIMEOUT=30
      - WEBHOOK_URL=
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
    networks:
      - default

networks:
  default:
    name: docker_default
```

### Configuración avanzada

#### Opción 1: Monitorear todos los contenedores

```yaml
services:
  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=all
      - CURL_TIMEOUT=30
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
```

#### Opción 2: Monitorear solo contenedores específicos

Primero, añade una etiqueta a los contenedores que quieres monitorear:

```yaml
services:
  homeassistant:
    image: ghcr.io/home-assistant/home-assistant:stable
    container_name: homeassistant
    restart: unless-stopped
    labels:
      - "autoheal=true"  # Etiqueta para Autoheal
    # ... resto de configuración

  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=autoheal=true  # Solo monitorea contenedores con esta etiqueta
      - CURL_TIMEOUT=30
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
```

### Variables de entorno

| Variable | Descripción | Valor por defecto |
|----------|-------------|-------------------|
| `AUTOHEAL_CONTAINER_LABEL` | Etiqueta para filtrar contenedores (`all` = todos) | `all` |
| `AUTOHEAL_INTERVAL` | Intervalo de verificación (segundos) | `5` |
| `CURL_TIMEOUT` | Timeout para healthchecks (segundos) | `30` |
| `WEBHOOK_URL` | URL para notificaciones webhook (opcional) | - |

### Verificar funcionamiento

```bash
# Iniciar Autoheal
docker compose up -d autoheal

# Ver logs
docker compose logs -f autoheal

# Probar: detener un contenedor manualmente
docker stop homeassistant

# Autoheal debería detectarlo y reiniciarlo automáticamente
docker ps | grep homeassistant
```

### Ejemplo completo con otros servicios

```yaml
version: '3.8'

services:
  homeassistant:
    image: ghcr.io/home-assistant/home-assistant:stable
    container_name: homeassistant
    restart: unless-stopped
    labels:
      - "autoheal=true"
    volumes:
      - ./home-assistant:/config
    ports:
      - "8123:8123"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8123"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s

  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=autoheal=true
      - CURL_TIMEOUT=30
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
```

---

## 2. Uptime Kuma - Monitorización con Notificaciones

### ¿Qué es Uptime Kuma?

**Uptime Kuma** es una herramienta de monitorización de código abierto que permite monitorear servicios HTTP(s), TCP, ping y más. Incluye un dashboard web y soporte para múltiples canales de notificación, incluyendo Telegram.

### Características principales

- ✅ Monitorización de múltiples servicios
- ✅ Dashboard web intuitivo
- ✅ Notificaciones en tiempo real (Telegram, Email, Discord, etc.)
- ✅ Historial de disponibilidad
- ✅ Alertas configurables
- ✅ Certificados SSL automáticos

### Instalación con Docker Compose

```yaml
version: '3.8'

services:
  uptime-kuma:
    image: louislam/uptime-kuma:latest
    container_name: uptime-kuma
    restart: unless-stopped
    volumes:
      - ./uptime-kuma:/app/data
    ports:
      - "3001:3001"
    networks:
      - default

networks:
  default:
    name: docker_default
```

### Configuración inicial

1. **Iniciar el contenedor**:
```bash
docker compose up -d uptime-kuma
```

2. **Acceder al dashboard**:
   - Abre tu navegador en `http://TU_IP:3001`
   - Crea una cuenta de administrador

3. **Configurar tu primer monitor**:
   - Haz clic en "Add New Monitor"
   - Selecciona el tipo (HTTP(s), TCP, Ping, etc.)
   - Introduce la URL o IP a monitorear
   - Configura el intervalo de verificación

### Configurar notificaciones via Telegram

#### Paso 1: Crear un bot en Telegram

1. Abre Telegram y busca **@BotFather**
2. Envía el comando `/newbot`
3. Sigue las instrucciones para crear tu bot
4. Guarda el **Token** que te proporciona BotFather (ejemplo: `123456789:ABCdefGHIjklMNOpqrsTUVwxyz`)

#### Paso 2: Obtener tu Chat ID

1. Busca tu bot en Telegram (el que acabas de crear)
2. Envía cualquier mensaje al bot (ej: `/start`)
3. Abre esta URL en tu navegador (reemplaza `TU_TOKEN` con el token de tu bot):
```
https://api.telegram.org/botTU_TOKEN/getUpdates
```

4. Busca el número en `"chat":{"id":123456789}` - ese es tu Chat ID

**Alternativa más fácil**: Busca `@userinfobot` en Telegram y envíale `/start` - te mostrará tu ID directamente.

#### Paso 3: Configurar en Uptime Kuma

1. En Uptime Kuma, ve a **Settings** → **Notifications**
2. Haz clic en **Add New Notification**
3. Selecciona **Telegram**
4. Completa los campos:
   - **Telegram Bot Token**: El token que obtuviste de BotFather
   - **Telegram Chat ID**: Tu Chat ID
   - **Telegram Notification Title**: Título para las notificaciones (ej: "Mi Servidor")
5. Haz clic en **Test** para verificar que funciona
6. Guarda la configuración

#### Paso 4: Asignar notificación a un monitor

1. Edita cualquier monitor existente
2. En la sección **Notifications**, selecciona tu notificación de Telegram
3. Guarda los cambios

### Ejemplo de configuración completa

```yaml
version: '3.8'

services:
  uptime-kuma:
    image: louislam/uptime-kuma:latest
    container_name: uptime-kuma
    restart: unless-stopped
    volumes:
      - ./uptime-kuma:/app/data
    ports:
      - "3001:3001"
    labels:
      - "autoheal=true"
    healthcheck:
      test: ["CMD", "node", "/app/extra/healthcheck.js"]
      interval: 60s
      timeout: 10s
      retries: 3

  # Otros servicios que quieres monitorear
  homeassistant:
    image: ghcr.io/home-assistant/home-assistant:stable
    container_name: homeassistant
    restart: unless-stopped
    volumes:
      - ./home-assistant:/config
    ports:
      - "8123:8123"
    labels:
      - "autoheal=true"

  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=autoheal=true
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
```

### Tipos de monitores en Uptime Kuma

| Tipo | Descripción | Ejemplo |
|------|-------------|---------|
| **HTTP(s)** | Monitorea sitios web | `https://homeassistant.local:8123` |
| **TCP Port** | Verifica si un puerto está abierto | `192.168.1.100:8123` |
| **Ping** | Verifica conectividad de red | `192.168.1.100` |
| **Keyword** | Busca palabras clave en la respuesta | Busca "Home Assistant" en la página |
| **Docker Container** | Monitorea estado de contenedores | `homeassistant` |
| **Push** | Recibe notificaciones push | Para servicios que envían updates |

### Mejores prácticas

1. **Monitorea servicios críticos**: Home Assistant, bases de datos, servicios de red
2. **Configura intervalos apropiados**: 
   - Servicios críticos: 60 segundos
   - Servicios menos críticos: 5 minutos
3. **Usa healthchecks**: Asegúrate de que tus contenedores tengan healthchecks configurados
4. **Configura múltiples notificaciones**: No dependas solo de Telegram, añade email como respaldo
5. **Revisa el dashboard regularmente**: Identifica patrones de fallos

---

## 3. Watchdog del Sistema - Reinicio Automático

### ¿Qué es el Watchdog?

El **watchdog** (perro guardián) es un mecanismo de hardware/software que reinicia automáticamente el sistema si detecta que el kernel o el sistema operativo se ha bloqueado o no responde.

### ¿Por qué es importante?

- **Recuperación ante bloqueos**: Si el sistema se congela, se reinicia automáticamente
- **Alta disponibilidad**: Reduce el tiempo de inactividad
- **Protección ante fallos críticos**: Útil para servidores sin supervisión constante

### Verificar soporte de hardware

Primero, verifica si tu hardware tiene soporte para watchdog:

```bash
# Verificar si existe el dispositivo watchdog
ls -l /dev/watchdog*

# Ver información del watchdog
dmesg | grep -i watchdog
```

### Configurar Watchdog en Ubuntu Server

#### Paso 1: Instalar el paquete watchdog

```bash
sudo apt update
sudo apt install -y watchdog
```

#### Paso 2: Configurar el watchdog

Edita el archivo de configuración:

```bash
sudo nano /etc/watchdog.conf
```

Descomenta y configura las siguientes líneas:

```conf
# Intervalo de verificación (segundos)
watchdog-timeout = 60

# Archivo de prueba (el watchdog escribirá aquí periódicamente)
test-binary = /usr/sbin/watchdog-test

# Archivo de log
log-dir = /var/log/watchdog

# Reiniciar si el sistema se queda sin memoria
max-load-1 = 24
```

#### Paso 3: Habilitar y iniciar el servicio

```bash
# Habilitar el servicio para que inicie al arranque
sudo systemctl enable watchdog

# Iniciar el servicio
sudo systemctl start watchdog

# Verificar el estado
sudo systemctl status watchdog
```

#### Paso 4: Verificar que funciona

```bash
# Ver logs del watchdog
sudo journalctl -u watchdog -f

# Verificar que está escribiendo en el dispositivo
sudo tail -f /var/log/watchdog/watchdog.log
```

### Configuración avanzada

#### Configurar umbrales de recursos

Edita `/etc/watchdog.conf`:

```conf
# Reiniciar si la carga del sistema es muy alta
max-load-1 = 24
max-load-5 = 18
max-load-15 = 12

# Reiniciar si el sistema se queda sin memoria
min-memory = 1

# Reiniciar si el disco se llena
test-binary = /usr/sbin/watchdog-test
```

#### Configurar notificaciones por email (opcional)

```conf
# Email para notificaciones
admin = tu-email@ejemplo.com

# Configuración SMTP
mailto = tu-email@ejemplo.com
smtp-server = smtp.gmail.com
smtp-port = 587
smtp-username = tu-email@gmail.com
smtp-password = tu-contraseña-app
```

### Probar el watchdog (¡CUIDADO!)

⚠️ **ADVERTENCIA**: El siguiente comando reiniciará tu servidor. Solo ejecútalo si estás seguro.

```bash
# Simular un bloqueo del sistema (reiniciará el servidor)
echo 1 | sudo tee /proc/sys/kernel/sysrq
echo c | sudo tee /proc/sysrq-trigger
```

### Verificar que el watchdog está activo

```bash
# Ver estado del servicio
sudo systemctl status watchdog

# Ver si el dispositivo está siendo usado
sudo lsof /dev/watchdog

# Ver logs
sudo journalctl -u watchdog --since "1 hour ago"
```

### Integración con Uptime Kuma

Puedes monitorear el estado del watchdog con Uptime Kuma:

1. Crea un monitor de tipo **Ping** para tu servidor
2. Si el ping falla por más de 5 minutos, el watchdog debería haber reiniciado el servidor
3. Configura alertas en Uptime Kuma para notificarte cuando el servidor se reinicie

---

## Integración Completa: Stack de Monitorización

### Docker Compose completo con todos los servicios

```yaml
version: '3.8'

services:
  # Autoheal - Reinicio automático de contenedores
  autoheal:
    image: willfarrell/autoheal:latest
    container_name: autoheal
    restart: always
    environment:
      - AUTOHEAL_CONTAINER_LABEL=autoheal=true
      - CURL_TIMEOUT=30
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
    networks:
      - default

  # Uptime Kuma - Monitorización
  uptime-kuma:
    image: louislam/uptime-kuma:latest
    container_name: uptime-kuma
    restart: unless-stopped
    volumes:
      - ./uptime-kuma:/app/data
    ports:
      - "3001:3001"
    labels:
      - "autoheal=true"
    healthcheck:
      test: ["CMD", "node", "/app/extra/healthcheck.js"]
      interval: 60s
      timeout: 10s
      retries: 3

  # Home Assistant (ejemplo)
  homeassistant:
    image: ghcr.io/home-assistant/home-assistant:stable
    container_name: homeassistant
    restart: unless-stopped
    volumes:
      - ./home-assistant:/config
    ports:
      - "8123:8123"
    labels:
      - "autoheal=true"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8123"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s

networks:
  default:
    name: docker_default
```

### Flujo de trabajo completo

1. **Uptime Kuma** monitorea todos tus servicios
2. Si un servicio falla, **Uptime Kuma** te envía una notificación por Telegram
3. **Autoheal** detecta que el contenedor está "unhealthy" y lo reinicia automáticamente
4. Si el problema persiste, **Autoheal** sigue intentando reiniciar
5. Si el servidor completo se bloquea, el **Watchdog** reinicia el sistema
6. Después del reinicio, todos los servicios se inician automáticamente (gracias a `restart: unless-stopped`)

---

## Solución de problemas

### Autoheal no reinicia contenedores

```bash
# Verificar logs
docker logs autoheal

# Verificar que tiene acceso al socket de Docker
docker exec autoheal ls -la /var/run/docker.sock

# Verificar etiquetas de contenedores
docker inspect homeassistant | grep -i label
```

### Uptime Kuma no envía notificaciones

1. Verifica que el bot de Telegram esté funcionando:
   - Envía un mensaje al bot manualmente
   - Verifica que el token y chat ID sean correctos

2. Revisa los logs:
```bash
docker logs uptime-kuma
```

3. Prueba la notificación manualmente desde Uptime Kuma

### Watchdog no funciona

```bash
# Verificar que el servicio está corriendo
sudo systemctl status watchdog

# Verificar logs
sudo journalctl -u watchdog -n 50

# Verificar que el dispositivo existe
ls -l /dev/watchdog*
```

---

## Checklist de configuración

- [ ] Autoheal instalado y configurado
- [ ] Contenedores tienen etiquetas `autoheal=true`
- [ ] Uptime Kuma instalado y accesible
- [ ] Bot de Telegram creado y configurado
- [ ] Notificaciones de Telegram funcionando en Uptime Kuma
- [ ] Monitores configurados en Uptime Kuma
- [ ] Watchdog del sistema instalado y activo
- [ ] Servicio watchdog habilitado para iniciar al arranque
- [ ] Todos los servicios tienen `restart: unless-stopped`
- [ ] Healthchecks configurados en contenedores críticos

---

## Recursos adicionales

- [Autoheal en GitHub](https://github.com/willfarrell/docker-autoheal)
- [Uptime Kuma en GitHub](https://github.com/louislam/uptime-kuma)
- [Documentación de Watchdog](https://wiki.ubuntu.com/Watchdog)
- [Telegram Bot API](https://core.telegram.org/bots/api)

---

**Próximos pasos**: Una vez configurado todo, asegúrate de probar cada componente para verificar que funciona correctamente antes de confiar completamente en ellos.

