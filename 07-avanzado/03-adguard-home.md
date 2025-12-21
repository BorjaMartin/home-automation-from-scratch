# AdGuard Home

## ¿Qué es AdGuard Home?

AdGuard Home es un servidor DNS que actúa como bloqueador de anuncios y rastreadores a nivel de red. Protege toda tu red doméstica bloqueando anuncios, malware y rastreadores antes de que lleguen a tus dispositivos.

## Características principales

- **Bloqueo de anuncios a nivel DNS**: Bloquea anuncios en todos los dispositivos de tu red
- **Protección contra rastreadores**: Bloquea dominios de seguimiento y analítica
- **Protección familiar**: Bloquea contenido para adultos y sitios maliciosos
- **DNS sobre HTTPS/TLS**: Cifra tus consultas DNS para mayor privacidad
- **Estadísticas detalladas**: Visualiza todas las consultas DNS y bloqueos
- **Interfaz web moderna**: Configuración sencilla mediante navegador

## Ventajas sobre Pi-hole

- Interfaz más moderna y amigable
- Configuración más sencilla
- Mejor soporte para DNS-over-HTTPS y DNS-over-TLS
- Reescritura de DNS integrada
- Menor uso de recursos

## Instalación con Docker Compose

### Configuración en docker-compose.yml

```yaml
services:
  adguardhome:
    image: adguard/adguardhome:latest
    container_name: adguardhome
    restart: unless-stopped
    ports:
      - "53:53/tcp"      # DNS
      - "53:53/udp"      # DNS
      - "3000:3000/tcp"  # Instalación inicial
      - "3001:80/tcp"    # Web UI (cambiado para evitar conflicto)
      - "853:853/tcp"    # DNS-over-TLS
      - "784:784/udp"    # DNS-over-QUIC
      - "8853:8853/udp"  # DNS-over-QUIC
      - "5443:5443/tcp"  # DNSCrypt
      - "5443:5443/udp"  # DNSCrypt
    volumes:
      - ./adguardhome/work:/opt/adguardhome/work
      - ./adguardhome/conf:/opt/adguardhome/conf
```

### Configuración alternativa (sin conflicto de puerto 53)

Si tienes otro servicio DNS corriendo en el puerto 53:

```yaml
services:
  adguardhome:
    image: adguard/adguardhome:latest
    container_name: adguardhome
    hostname: adguardhome
    restart: unless-stopped
    ports:
      - "5353:53/tcp"    # DNS alternativo
      - "5353:53/udp"    # DNS alternativo
      - "3000:3000/tcp"  # Configuración inicial
      - "3001:3001/tcp"  # Panel de administración
    volumes:
      - ./adguardhome/work:/opt/adguardhome/work
      - ./adguardhome/conf:/opt/adguardhome/conf
```

## Configuración inicial

### 1. Levantar el contenedor

```bash
docker compose up -d adguardhome
```

# Ver logs de AdGuard Home
```bash
docker logs adguardhome
```


> ⚠️  POSIBLE ERROR CON EL PUERTO 53: 
> [Consulta la sección **El puerto 53 está ocupado**](#el-puerto-53-está-ocupado)


### 2. Ver si el contenedor está corriendo
docker ps | grep adguard

### 3. Acceder al asistente de configuración

Abre tu navegador y accede a:
```
http://IP-DE-TU-SERVIDOR:3000
```

### 4. Configurar la interfaz web

1. **Puerto de administración**: Deja el puerto 3001 o cambialo según tu preferencia
2. **Puerto DNS**: Usa el puerto 53 (o 5353 si elegiste la configuración alternativa)
3. **Nombre de usuario y contraseña**: Crea tus credenciales de administrador

> 🎉 ¡PERFECTO! AdGuard Home funcionando
>  Ahora vamos a configurarlo correctamente para que empiece a bloquear anuncios.

### 5. ⚙️ CONFIGURACIÓN INICIAL

1. Configurar DNS Upstream

- `Settings` → `DNS Settings` → `Upstream DNS servers`

Borra lo que hay y añade esto:
```
https://dns.cloudflare.com/dns-query
https://dns.google/dns-query
1.1.1.1
8.8.8.8
```
Click "Test upstreams" (para verificar que funcionan)
Click "Apply" o "Save"





### 5. Configurar listas de bloqueo

AdGuard Home viene con listas predeterminadas, pero puedes añadir más:

1. Ve a **Filtros** → **Listas de bloqueo DNS**
2. Añade listas populares como:
   - [Steven Black's Unified Hosts](https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts)
   - [HaGeZi's Pro DNS Blocklist](https://raw.githubusercontent.com/hagezi/dns-blocklists/main/domains/pro.txt)
   - [OISD Big List](https://big.oisd.nl/)

## Configuración del router

Para que todos los dispositivos de tu red usen AdGuard Home:

### Opción 1: Configurar en el router (recomendado)

1. Accede a la configuración de tu router
2. Busca la sección de **DHCP** o **DNS**
3. Establece como servidor DNS primario la IP de tu servidor
4. Guarda y reinicia el router si es necesario

### Opción 2: Configurar dispositivo por dispositivo

En cada dispositivo, configura manualmente el DNS:
- **DNS primario**: IP de tu servidor
- **DNS secundario**: 1.1.1.1 o 8.8.8.8 (opcional)

## Configuración avanzada

### DNS-over-HTTPS (DoH)

Para cifrar tus consultas DNS:

1. Ve a **Configuración** → **Cifrado**
2. Habilita **DNS-over-HTTPS**
3. Configura un certificado SSL (puedes usar Let's Encrypt)

### Upstream DNS servers

Configura servidores DNS upstream confiables:

```
# DNS rápidos y privados
https://dns.cloudflare.com/dns-query
https://dns.google/dns-query
https://dns.quad9.net/dns-query

# DNS alternativos
tls://1.1.1.1
tls://8.8.8.8
```

### Reescritura DNS personalizada

Para acceder a servicios locales por nombre:

1. Ve a **Filtros** → **Reescritura DNS**
2. Añade reglas, por ejemplo:
   - `homeassistant.local` → `192.168.1.100`
   - `nas.local` → `192.168.1.101`

### Listas blancas y negras personalizadas

#### Lista negra personalizada
Bloquea dominios específicos:
1. Ve a **Filtros** → **Reglas de filtrado personalizadas**
2. Añade dominios a bloquear:
```
||ejemplo-ads.com^
||tracker.com^
```

#### Lista blanca personalizada
Permite dominios específicos que están siendo bloqueados:
1. Ve a **Filtros** → **Reglas de filtrado personalizadas**
2. Añade excepciones:
```
@@||sitio-necesario.com^
```

## Integración con Home Assistant

### Addon vs Container Docker

Si prefieres usar el addon oficial de Home Assistant en lugar del contenedor Docker:

1. Ve a **Configuración** → **Complementos**
2. Busca "AdGuard Home"
3. Instala y configura

### Monitorización

Puedes monitorizar estadísticas de AdGuard Home en Home Assistant usando la integración oficial:

1. Ve a **Configuración** → **Dispositivos y servicios**
2. Añade la integración "AdGuard Home"
3. Introduce la URL y credenciales

## Estadísticas y monitorización

El panel de AdGuard Home muestra:
- **Consultas DNS**: Total de consultas procesadas
- **Consultas bloqueadas**: Porcentaje de anuncios/rastreadores bloqueados
- **Top clientes**: Dispositivos que más consultas realizan
- **Top dominios**: Dominios más consultados y bloqueados
- **Registro de consultas**: Historial detallado en tiempo real


## 🐛 Solución de problemas

### No puedo acceder a ciertos sitios

1. Revisa el **Registro de consultas** para ver si están siendo bloqueados
2. Añade el dominio a la lista blanca si es necesario
3. Desactiva temporalmente el filtrado para diagnosticar

### El puerto 53 está ocupado

Si tienes `systemd-resolved` u otro servicio DNS:

```bash
# Verificar qué usa el puerto 53
sudo lsof -i :53

# Desactivar systemd-resolved (Ubuntu/Debian)
sudo systemctl disable systemd-resolved
sudo systemctl stop systemd-resolved
```

**¿Es seguro desactivar systemd-resolved?**

✅ SÍ, porque:
- AdGuard Home hará el mismo trabajo (mejor)
- Configuramos DNS alternativo en /etc/resolv.conf
- El servidor seguirá teniendo conectividad

### Permisos incorrectos

- Problemas con los permisos de tu ruta de conf de AdGuard? 

`~/NOMBRE_CARPETA/adguardhome/conf/AdGuardHome.yaml`

# Cambiar propietario de las carpetas
`sudo chown -R 1000:1000 ~/servidor/adguardhome`

# O dar permisos totales
`sudo chmod -R 777 ~/servidor/adguardhome`



### Los dispositivos no usan AdGuard Home

1. Verifica que el router tenga la IP correcta configurada
2. Reinicia los dispositivos o renueva el DHCP
3. Verifica con: `nslookup google.com IP-DE-TU-SERVIDOR`

### Consultas lentas

1. Optimiza los upstream DNS servers
2. Reduce el número de listas de bloqueo
3. Aumenta la memoria cache DNS

## Mejores prácticas

- ✅ Usa múltiples upstream DNS para redundancia
- ✅ Actualiza las listas de bloqueo regularmente
- ✅ Revisa periódicamente los registros para ajustar filtros
- ✅ Mantén una lista blanca de dominios importantes
- ✅ Habilita el cifrado DNS cuando sea posible
- ✅ Haz backups regulares de la configuración

## Backup y restauración

### Crear backup

1. Ve a **Configuración** → **General**
2. Click en **Exportar configuración**
3. Guarda el archivo JSON

### Restaurar backup

Los archivos de configuración están en:
```
./adguardhome/conf/
```

Copia de seguridad regular:
```bash
cp -r ./adguardhome/conf ./adguardhome/conf.backup
```

## Recursos adicionales

- [Documentación oficial de AdGuard Home](https://github.com/AdguardTeam/AdGuardHome/wiki)
- [Comparación con Pi-hole](https://github.com/AdguardTeam/AdGuardHome#how-does-adguard-home-compare-to-pi-hole)
- [Listas de filtros recomendadas](https://filterlists.com/)

## Rendimiento

AdGuard Home es ligero y eficiente:
- **RAM**: ~20-50 MB en reposo
- **CPU**: Mínima, picos durante consultas
- **Disco**: ~100-200 MB de datos

Ideal para Raspberry Pi y servidores de bajo consumo.
