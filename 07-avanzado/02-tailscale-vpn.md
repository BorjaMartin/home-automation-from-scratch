# Tailscale VPN

## ¿Qué es Tailscale?

Tailscale es una VPN de malla (mesh VPN) moderna que crea una red privada segura entre tus dispositivos sin necesidad de configurar puertos, firewalls o servidores VPN tradicionales. Utiliza WireGuard bajo el capó y simplifica enormemente la configuración de acceso remoto seguro.

## Características principales

- **Zero-config VPN**: Configuración automática sin necesidad de abrir puertos
- **Acceso remoto seguro**: Accede a tu Home Assistant desde cualquier lugar
- **Mullti-plataforma**: Disponible para Linux, Windows, macOS, iOS y Android
- **Red privada**: Crea una red privada entre todos tus dispositivos
- **Alta velocidad**: Basado en WireGuard para máximo rendimiento

## Instalación con Docker Compose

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

```yaml
cap_add:
  - NET_ADMIN
  - NET_RAW
```

**¿Qué son las capabilities?**
En Linux, el usuario `root` tiene superpoderes divididos en "capacidades" (capabilities).

**NET_ADMIN:** Permite administrar configuración de red:
- Crear interfaces de red
- Configurar rutas
- Modificar firewall

**NET_RAW:** Permite crear paquetes de red "crudos" (raw sockets):
- Necesario para VPN
- Ping
- Traceroute


```yaml
volumes:
  - ./tailscale/data:/var/lib/tailscale
  - /dev/net/tun:/dev/net/tun
```

**`/dev/net/tun`:**
Dispositivo especial de Linux para crear interfaces de red virtuales (TUN/TAP).

**¿Qué es TUN?**
- **TUN** = Network TUNnel
- Dispositivo virtual que simula una tarjeta de red
- Usado por VPNs (OpenVPN, WireGuard, Tailscale)

**Flujo:**

App → Escribe en /dev/net/tun → Kernel lo envía como si fuera red real

```yaml
environment:
  - TS_STATE_DIR=/var/lib/tailscale
  - TS_USERSPACE=false
  - TS_AUTH_ONCE=true
```

`TS_STATE_DIR`: Dónde guardar configuración y claves de Tailscale.

`TS_USERSPACE=false`: Usar el stack de red del kernel (más rápido).
Alternativa: true = Usar implementación en Go (más portable, más lento)

`TS_AUTH_ONCE=true`: Solo pedir autenticación una vez (no re-autenticar en cada reinicio).


## Obtener la clave de autenticación

1. Accede a [Tailscale Admin Console](https://login.tailscale.com/admin/settings/keys)
2. Genera una nueva clave de autenticación (Auth key)
3. **Recomendado**: Marca la opción "Reusable" y "Ephemeral" según tus necesidades
4. Copia la clave generada y añádela a tu archivo `.env`

## Configuración inicial

### 1. Levantar el contenedor

```bash
docker compose up -d tailscale
```

### 2. Verificar el estado

```bash
docker ps -f name=tailscale
```

### 3. Ver logs de Tailscale

```bash
docker logs tailscale
```

**Verás algo como:**
```bash
To authenticate, visit:
https://login.tailscale.com/a/abc123def456
```


### 4. Ver la IP asignada

```bash
docker exec tailscale tailscale ip
```

## Configuración avanzada

### Habilitar como exit node

Si quieres que tu servidor actúe como punto de salida (para enrutar todo tu tráfico a través de tu red doméstica):


### Compartir con otros usuarios

En la consola de Tailscale puedes invitar a otros usuarios y compartir acceso a dispositivos específicos sin darles acceso completo a tu red.


## Acceder a Home Assistant a través de Tailscale

Una vez configurado Tailscale:

1. Instala Tailscale en tu dispositivo móvil/ordenador
2. Conéctate a tu red Tailscale
3. Accede a Home Assistant usando la IP de Tailscale: `http://100.x.x.x:8123`


## Ventajas sobre otros métodos de acceso remoto

- ✅ No necesitas exponer puertos al exterior
- ✅ No necesitas configurar port forwarding
- ✅ No necesitas un dominio o DNS dinámico
- ✅ Cifrado end-to-end automático
- ✅ Autenticación robusta
- ✅ Funciona detrás de NAT y firewalls restrictivos


## 🐛 Solución de problemas

### El contenedor no arranca

Verifica que el módulo TUN esté disponible:
```bash
ls -l /dev/net/tun
```

### No puedo conectarme

1. Verifica que el contenedor esté corriendo: `docker ps | grep tailscale`
2. Revisa los logs: `docker logs tailscale`
3. Verifica el estado: `docker exec tailscale tailscale status`

### La clave de autenticación ha expirado

Genera una nueva clave en la consola de Tailscale y actualiza tu archivo `.env`.

## Recursos adicionales

- [Documentación oficial de Tailscale](https://tailscale.com/kb/)
- [Tailscale GitHub](https://github.com/tailscale/tailscale)
- [Guía de Docker](https://tailscale.com/kb/1282/docker/)


## 🔐 Seguridad

- Mantén tu clave de autenticación segura y nunca la compartas públicamente
- Revisa regularmente los dispositivos conectados en la consola de Tailscale
- Considera usar claves ephemeral para contenedores temporales
- Habilita la autenticación de dos factores en tu cuenta de Tailscale
