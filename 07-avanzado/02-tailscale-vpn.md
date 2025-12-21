# Tailscale VPN

## 📋 Requisitos Previos

- Ubuntu Server instalado y configurado
- Acceso SSH al servidor
- Cuenta en Tailscale (gratuita): https://tailscale.com

## 🎯 Objetivo

Configurar Tailscale VPN para acceder de forma segura a tu servidor domótico desde cualquier lugar sin necesidad de abrir puertos, configurar port forwarding o usar servicios en la nube.

---

## ¿Qué es Tailscale?

Tailscale es una VPN de malla (mesh VPN) moderna que crea una red privada segura entre tus dispositivos sin necesidad de configurar puertos, firewalls o servidores VPN tradicionales. Utiliza WireGuard bajo el capó y simplifica enormemente la configuración de acceso remoto seguro.

### Características principales

- **Zero-config VPN**: Configuración automática sin necesidad de abrir puertos
- **Acceso remoto seguro**: Accede a tu Home Assistant desde cualquier lugar
- **Multi-plataforma**: Disponible para Linux, Windows, macOS, iOS y Android
- **Red privada**: Crea una red privada entre todos tus dispositivos
- **Alta velocidad**: Basado en WireGuard para máximo rendimiento
- **Gratuito para uso personal**: Hasta 100 dispositivos sin coste

---

## 🚀 Instalación Nativa (Recomendada)

La instalación nativa es la forma recomendada porque:
- ✅ Más eficiente (menos overhead)
- ✅ Se integra mejor con el sistema
- ✅ Arranque automático con systemd
- ✅ Mejor rendimiento
- ✅ Más fácil de mantener

### Paso 1: Instalar Tailscale

**Opción A: Instalación automatizada (Recomendada)**

El repositorio incluye un script de instalación completa:

```bash
# Desde el directorio del repositorio
chmod +x 07-avanzado/scripts/instalar-tailscale.sh
./07-avanzado/scripts/instalar-tailscale.sh
```

**Opción B: Instalación manual**

```bash
# Actualizar el sistema
sudo apt update && sudo apt upgrade -y

# Instalar Tailscale usando el método oficial
curl -fsSL https://tailscale.com/install.sh | sh
```

### Paso 2: Autenticar el servidor

```bash
# Iniciar Tailscale (te dará una URL para autenticar)
sudo tailscale up

# Si quieres desactivar el DNS management (recomendado)
sudo tailscale up --accept-dns=false
```

**Verás algo como:**
```
To authenticate, visit:
https://login.tailscale.com/a/xxxxx
```

1. Abre la URL en tu navegador
2. Inicia sesión con tu cuenta de Tailscale (Google, Microsoft, GitHub, etc.)
3. Autoriza el dispositivo
4. Listo ✅

### Paso 3: Verificar la instalación

```bash
# Ver el estado de Tailscale
tailscale status

# Ver tu IP de Tailscale
tailscale ip -4

# Ver todas las IPs (IPv4 e IPv6)
tailscale ip
```

### Paso 4: Configurar autoarranque

Tailscale se instala como servicio systemd y debería iniciarse automáticamente. Verifica:

```bash
# Verificar que el servicio está habilitado
sudo systemctl status tailscaled

# Si no está habilitado, habilítalo
sudo systemctl enable tailscaled
sudo systemctl start tailscaled
```

---

## 📍 Comprender las IPs: ¿Cuándo usar cada una?

Tu servidor tiene **3 tipos de direcciones IP**:

| Tipo | Ejemplo | Cuándo usar | Alcance |
|------|---------|-------------|---------|
| **IP Local** | `192.168.1.XXX` | Cuando estás en casa (WiFi) | Solo red local |
| **IP Tailscale** | `100.XX.XX.XX` | Cuando estás fuera de casa | Cualquier lugar |
| **IP Docker** | `172.17.0.x` | Solo desde SSH en el servidor | Interna |

### Regla simple

```
EN CASA (conectado al WiFi)
→ Usar: [IP-LOCAL]:PUERTO
→ Más rápido, sin VPN
→ Ejemplo: http://192.168.1.XXX:8123

FUERA DE CASA (4G/5G/Otro WiFi)
→ Usar: [IP-TAILSCALE]:PUERTO
→ Requiere Tailscale ACTIVO en tu dispositivo
→ Ejemplo: http://100.XX.XX.XX:8123

DENTRO DEL SERVIDOR (SSH)
→ Usar: localhost:PUERTO
→ O nombres Docker (ej: homeassistant:8123)
```

---

## 🔧 Configuración Avanzada

### Configurar hostname personalizado

```bash
# Ver hostname actual
tailscale status

# Configurar hostname (debe hacerse durante el primer setup o desde la web)
# Visita: https://login.tailscale.com/admin/machines
# Edita el nombre de tu dispositivo
```

### Desactivar DNS Management (Recomendado)

Si usas AdGuard Home o otro DNS local, desactiva el DNS de Tailscale:

```bash
sudo tailscale up --accept-dns=false
```

O edita la configuración permanente:

```bash
# Editar el archivo de configuración
sudo nano /etc/default/tailscaled

# Añadir o modificar:
TAILSCALE_ARGS="--accept-dns=false"
```

Luego reinicia el servicio:

```bash
sudo systemctl restart tailscaled
```

### Configurar como Exit Node (Opcional)

Si quieres que tu servidor actúe como punto de salida (para enrutar todo tu tráfico a través de tu red doméstica):

```bash
# En el servidor
sudo tailscale up --advertise-exit-node

# Luego en la web: https://login.tailscale.com/admin/machines
# Habilita "Use as exit node" para ese dispositivo
```

---

## 🛡️ Configurar Watchdog (Vigilancia Automática)

Para asegurar que Tailscale siempre esté funcionando, configura un script watchdog que lo reinicie automáticamente si detecta un fallo.

### Instalar el script watchdog

El repositorio incluye un script completo y mejorado. Para instalarlo:

```bash
# Copiar el script al sistema
sudo cp 07-avanzado/scripts/tailscale-watchdog.sh /usr/local/bin/tailscale-watchdog.sh
sudo chmod +x /usr/local/bin/tailscale-watchdog.sh
```

**O si estás en el directorio del repositorio:**

```bash
sudo cp ./07-avanzado/scripts/tailscale-watchdog.sh /usr/local/bin/tailscale-watchdog.sh
sudo chmod +x /usr/local/bin/tailscale-watchdog.sh
```

### Configurar cron para ejecución periódica

```bash
sudo crontab -e
```

Añade esta línea para ejecutar cada 5 minutos:

```
*/5 * * * * /usr/local/bin/tailscale-watchdog.sh
```

### Características del script

El script watchdog incluido:
- ✅ Verifica que el servicio `tailscaled` esté corriendo
- ✅ Verifica que Tailscale tenga conexión activa
- ✅ Reinicia automáticamente si detecta problemas
- ✅ Rota logs automáticamente (máximo 10 MB)
- ✅ Registra todas las acciones en `/var/log/tailscale-watchdog.log`

### Ver logs del watchdog

```bash
sudo tail -f /var/log/tailscale-watchdog.log
```

### Scripts adicionales disponibles

En el directorio `07-avanzado/scripts/` encontrarás también:
- `instalar-tailscale.sh` - Instalación automatizada de Tailscale
- `ver-info-tailscale.sh` - Información rápida de estado y servicios
- `README.md` - Documentación completa de los scripts

Ver la [documentación de scripts](./scripts/README.md) para más detalles.

---

## 📱 Configurar Cliente (Tu Dispositivo)

### En tu móvil/tablet

1. **Instalar la app:**
   - iOS: [App Store - Tailscale](https://apps.apple.com/app/tailscale/id1470499037)
   - Android: [Google Play - Tailscale](https://play.google.com/store/apps/details?id=com.tailscale.ipn)

2. **Iniciar sesión:**
   - Abre la app
   - Inicia sesión con la misma cuenta que usaste en el servidor
   - Activa Tailscale

3. **Conectar:**
   - Una vez activado, ya puedes acceder a tus servicios usando la IP de Tailscale

### En tu ordenador

#### Linux

```bash
# Instalar
curl -fsSL https://tailscale.com/install.sh | sh

# Conectar
tailscale up
```

#### macOS

```bash
# Instalar con Homebrew
brew install tailscale

# O descargar desde: https://tailscale.com/download
```

#### Windows

Descarga el instalador desde: https://tailscale.com/download

---

## 🌐 Acceder a Servicios a través de Tailscale

### Desde casa (WiFi local)

Usa la IP local de tu servidor (reemplaza `[IP-LOCAL]` con tu IP real):

```
Home Assistant:     http://[IP-LOCAL]:8123
Portainer:          https://[IP-LOCAL]:9443
AdGuard Home:       http://[IP-LOCAL]:3001
Nextcloud:          http://[IP-LOCAL]:8081
```

### Desde fuera (con Tailscale activo)

Usa la IP de Tailscale (obténla con `tailscale ip -4` en el servidor):

```
Home Assistant:     http://[IP-TAILSCALE]:8123
Portainer:          https://[IP-TAILSCALE]:9443
AdGuard Home:       http://[IP-TAILSCALE]:3001
Nextcloud:          http://[IP-TAILSCALE]:8081
```

### SSH remoto

**Desde casa:**
```bash
ssh usuario@192.168.1.33  # Reemplaza 'usuario' con tu usuario y la IP con tu IP local
```

**Desde fuera:**
```bash
ssh usuario@[IP-TAILSCALE]  # Reemplaza 'usuario' y [IP-TAILSCALE] con tus valores
```

---

## 🐳 Instalación con Docker (Alternativa)

Si prefieres usar Docker en lugar de instalación nativa, aquí tienes la configuración:

### Configuración en docker-compose.yml

```yaml
tailscale:
    image: tailscale/tailscale:latest
    container_name: tailscale
    hostname: servidor-casa
    restart: unless-stopped
    privileged: true
    network_mode: host
    cap_add:
      - NET_ADMIN
      - NET_RAW
    volumes:
      - ./tailscale/data:/var/lib/tailscale
      - /dev/net/tun:/dev/net/tun
    environment:
      - TS_STATE_DIR=/var/lib/tailscale
      - TS_USERSPACE=false
      - TS_AUTH_ONCE=true
```

**¿Por qué `privileged: true`?**
Tailscale necesita crear interfaces de red virtuales (tunelado).

**¿Por qué `network_mode: host`?**
Para que Tailscale pueda gestionar el tráfico de red del servidor completo.

**Capabilities:**
- `NET_ADMIN`: Permite administrar configuración de red
- `NET_RAW`: Permite crear paquetes de red "crudos" (raw sockets)

**Volúmenes:**
- `./tailscale/data`: Guarda la configuración y claves
- `/dev/net/tun`: Dispositivo especial para crear interfaces de red virtuales (TUN/TAP)

**Variables de entorno:**
- `TS_STATE_DIR`: Dónde guardar configuración y claves
- `TS_USERSPACE=false`: Usar el stack de red del kernel (más rápido)
- `TS_AUTH_ONCE=true`: Solo pedir autenticación una vez

### Obtener la clave de autenticación (para Docker)

1. Accede a [Tailscale Admin Console](https://login.tailscale.com/admin/settings/keys)
2. Genera una nueva clave de autenticación (Auth key)
3. **Recomendado**: Marca la opción "Reusable" según tus necesidades
4. Copia la clave y úsala al levantar el contenedor:

```bash
docker compose run --rm tailscale tailscale up --authkey=tskey-xxxxx
```

---

## 💻 Comandos Útiles

### Script de información rápida

Para ver un resumen completo del estado de Tailscale y servicios:

```bash
# Ejecutar el script de información
./07-avanzado/scripts/ver-info-tailscale.sh

# O crear un alias (añadir a ~/.bashrc o ~/.zshrc)
alias tailscale-info='~/ruta/completa/home-automation-from-scratch/07-avanzado/scripts/ver-info-tailscale.sh'
```

### Gestión básica

```bash
# Ver estado
tailscale status

# Ver IP de Tailscale
tailscale ip -4
tailscale ip -6

# Ver información detallada
tailscale status --json

# Ping a otro dispositivo en la red Tailscale
tailscale ping [hostname-o-ip]

# Reiniciar el servicio
sudo systemctl restart tailscaled

# Ver logs del servicio
sudo journalctl -u tailscaled -f

# Verificar que está habilitado al arranque
sudo systemctl is-enabled tailscaled
```

### Desconectar/Reconectar

```bash
# Desconectar (mantiene la configuración)
sudo tailscale down

# Reconectar
sudo tailscale up

# Reconectar sin DNS management
sudo tailscale up --accept-dns=false
```

### Información de red

```bash
# Ver todas las rutas
tailscale status --json | jq '.Self'

# Ver dispositivos conectados
tailscale status

# Ver IPs asignadas
hostname -I  # IPs locales
tailscale ip # IPs Tailscale
```

---

## 🐛 Solución de Problemas

### Tailscale no se conecta

**Verificar estado del servicio:**
```bash
sudo systemctl status tailscaled
sudo journalctl -u tailscaled -n 50
```

**Reiniciar servicio:**
```bash
sudo systemctl restart tailscaled
tailscale status
```

**Si sigue sin funcionar, reconectar:**
```bash
sudo tailscale down
sudo tailscale up --accept-dns=false
```

### No puedo acceder a servicios desde fuera

1. **Verifica que Tailscale está activo en tu dispositivo cliente:**
   - Móvil: Abre la app Tailscale y verifica que está "On"
   - Ordenador: `tailscale status` debe mostrar dispositivos conectados

2. **Verifica la IP de Tailscale del servidor:**
   ```bash
   ssh usuario@[IP-LOCAL]  # Acceso local (reemplaza con tu IP)
   tailscale ip -4
   ```

3. **Prueba conectividad:**
   ```bash
   # Desde tu dispositivo cliente
   ping [IP-TAILSCALE]  # Usa la IP de Tailscale de tu servidor
   ```

4. **Verifica el firewall:**
   - El firewall local puede bloquear Tailscale
   - Tailscale usa el puerto UDP 41641 por defecto

### La IP de Tailscale cambia

Es normal que la IP cambie ocasionalmente. Para usar un nombre fijo:

1. Ve a https://login.tailscale.com/admin/machines
2. Configura un MagicDNS o usa el hostname de tu dispositivo
3. Accede usando: `http://nombre-dispositivo:8123` en lugar de la IP

### Servicio no arranca al inicio

```bash
# Habilitar autoarranque
sudo systemctl enable tailscaled

# Verificar
sudo systemctl is-enabled tailscaled

# Reiniciar para probar
sudo reboot
```

### Logs y diagnóstico

```bash
# Logs del servicio
sudo journalctl -u tailscaled -f

# Logs del watchdog (si lo configuraste)
sudo tail -f /var/log/tailscale-watchdog.log

# Información de diagnóstico
tailscale status --json
```

---

## 🔐 Seguridad

### Buenas prácticas

- ✅ **Mantén tu cuenta segura**: Usa autenticación de dos factores en tu cuenta de Tailscale
- ✅ **Revisa dispositivos conectados**: Revisa regularmente en https://login.tailscale.com/admin/machines
- ✅ **Usa claves de autenticación con expiración**: Para dispositivos temporales
- ✅ **Desactiva dispositivos no usados**: Desde el panel de administración
- ✅ **Usa ACLs**: Configura reglas de acceso en `https://login.tailscale.com/admin/acls`

### Configurar ACLs (Access Control Lists)

Para controlar qué dispositivos pueden comunicarse entre sí:

1. Ve a https://login.tailscale.com/admin/acls
2. Edita el archivo ACL para definir reglas
3. Guarda y aplica los cambios

Ejemplo de ACL básico:
```json
{
  "groups": {
    "group:admins": ["usuario@ejemplo.com"],
  },
  "hosts": {
    "servidor": "100.XX.XX.XX",  // Reemplaza con la IP de Tailscale de tu servidor
  },
  "acls": [
    {
      "action": "accept",
      "src": ["group:admins"],
      "dst": ["servidor:*"],
    },
  ],
}
```

---

## ✅ Verificación

Para verificar que todo funciona correctamente:

1. **En el servidor:**
   ```bash
   tailscale status  # Debe mostrar dispositivos conectados
   tailscale ip -4   # Debe mostrar una IP tipo 100.x.x.x
   ```

2. **En tu dispositivo cliente:**
   - Verifica que Tailscale está activo
   - Intenta acceder a un servicio: `http://[IP-TAILSCALE]:8123` (reemplaza con tu IP de Tailscale)
   - Verifica SSH: `ssh usuario@[IP-TAILSCALE]`

3. **Desde la web:**
   - Accede a https://login.tailscale.com/admin/machines
   - Debes ver tu servidor y dispositivo cliente conectados

---

## 📚 Recursos Adicionales

### Scripts incluidos

Este módulo incluye scripts útiles en el directorio `scripts/`:
- `tailscale-watchdog.sh` - Vigilancia automática y recuperación
- `instalar-tailscale.sh` - Instalación automatizada
- `ver-info-tailscale.sh` - Información rápida del estado
- `README.md` - Documentación completa de los scripts

Ver [documentación de scripts](./scripts/README.md) para más detalles.

### Enlaces externos

- [Documentación oficial de Tailscale](https://tailscale.com/kb/)
- [Tailscale GitHub](https://github.com/tailscale/tailscale)
- [Guía de instalación en Linux](https://tailscale.com/kb/1039/install-linux/)
- [Guía de Docker](https://tailscale.com/kb/1282/docker/)
- [Configuración de ACLs](https://tailscale.com/kb/1018/acls/)

---

## ➡️ Siguiente Paso

Ahora que tienes acceso remoto configurado, puedes:

- **Monitorear tu servidor**: Configura Uptime Kuma para verificar el estado de tus servicios
- **Configurar backups remotos**: Accede a tus backups desde cualquier lugar
- **Compartir acceso**: Invita a otros usuarios a tu red Tailscale de forma segura

---

## Ventajas sobre otros métodos de acceso remoto

- ✅ No necesitas exponer puertos al exterior
- ✅ No necesitas configurar port forwarding en tu router
- ✅ No necesitas un dominio o DNS dinámico
- ✅ Cifrado end-to-end automático
- ✅ Autenticación robusta
- ✅ Funciona detrás de NAT y firewalls restrictivos
- ✅ Gratuito para uso personal (hasta 100 dispositivos)
- ✅ Fácil de configurar y mantener
