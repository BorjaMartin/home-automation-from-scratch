# Scripts de Tailscale VPN

Este directorio contiene scripts útiles para la gestión y configuración de Tailscale VPN.

## 📋 Scripts Disponibles

### 🛡️ tailscale-watchdog.sh

Script de vigilancia automática que verifica y reinicia Tailscale si es necesario.

**Instalación:**
```bash
# Copiar el script al sistema
sudo cp tailscale-watchdog.sh /usr/local/bin/tailscale-watchdog.sh
sudo chmod +x /usr/local/bin/tailscale-watchdog.sh

# Configurar en crontab para ejecutar cada 5 minutos
sudo crontab -e
# Añadir esta línea:
*/5 * * * * /usr/local/bin/tailscale-watchdog.sh
```

**Características:**
- Verifica que el servicio `tailscaled` esté corriendo
- Verifica que Tailscale tenga conexión activa
- Reinicia automáticamente si detecta problemas
- Rota logs automáticamente (máximo 10 MB)
- Registra todas las acciones en `/var/log/tailscale-watchdog.log`

**Ver logs:**
```bash
sudo tail -f /var/log/tailscale-watchdog.log
```

---

### 📥 instalar-tailscale.sh

Script de instalación automatizada de Tailscale en Ubuntu Server.

**Uso:**
```bash
chmod +x instalar-tailscale.sh
./instalar-tailscale.sh
```

**Características:**
- Instala Tailscale usando el método oficial
- Instala dependencias necesarias (curl, jq)
- Opción de iniciar Tailscale inmediatamente
- Opción de desactivar DNS management
- Habilita autoarranque automático
- Muestra información del estado final

---

### 📊 ver-info-tailscale.sh

Script de información rápida que muestra el estado de Tailscale y servicios.

**Uso:**
```bash
chmod +x ver-info-tailscale.sh
./ver-info-tailscale.sh
```

**Muestra:**
- IPs del servidor (local y Tailscale)
- Estado del servicio Tailscale
- Dispositivos conectados
- Contenedores Docker activos
- URLs de acceso a servicios (local y Tailscale)
- Información del sistema
- Estado del watchdog

**Alias recomendado:**
```bash
# Añadir a ~/.bashrc o ~/.zshrc
alias tailscale-info='~/ruta/a/scripts/ver-info-tailscale.sh'
```

---

## 🔧 Requisitos

### Para tailscale-watchdog.sh:
- Tailscale instalado
- Permisos sudo
- `jq` instalado (opcional, pero recomendado): `sudo apt install jq`

### Para instalar-tailscale.sh:
- Ubuntu/Debian
- Permisos sudo
- Conexión a internet

### Para ver-info-tailscale.sh:
- Tailscale instalado
- Docker (opcional, para ver contenedores)

---

## 📝 Notas

- Todos los scripts están diseñados para Ubuntu Server 22.04 LTS
- Los scripts pueden necesitar ajustes según tu configuración específica
- Los logs del watchdog se almacenan en `/var/log/tailscale-watchdog.log`
- Para más información, consulta la documentación en `02-tailscale-vpn.md`

---

## 🔐 Permisos

Asegúrate de dar permisos de ejecución a los scripts:

```bash
chmod +x *.sh
```

Los scripts que requieren sudo mostrarán mensajes claros cuando los necesiten.

---

## 🐛 Troubleshooting

### El watchdog no funciona

1. Verifica los permisos:
   ```bash
   ls -l /usr/local/bin/tailscale-watchdog.sh
   sudo chmod +x /usr/local/bin/tailscale-watchdog.sh
   ```

2. Verifica el crontab:
   ```bash
   sudo crontab -l
   ```

3. Revisa los logs:
   ```bash
   sudo tail -f /var/log/tailscale-watchdog.log
   ```

### El script de instalación falla

1. Verifica conexión a internet
2. Verifica que estás en Ubuntu/Debian
3. Verifica permisos sudo
4. Revisa los mensajes de error

---

## 📚 Documentación Relacionada

- [Guía completa de Tailscale VPN](../02-tailscale-vpn.md)
- [Documentación oficial de Tailscale](https://tailscale.com/kb/)

