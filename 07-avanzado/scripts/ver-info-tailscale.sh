#!/bin/bash

################################################################################
# Script: ver-info-tailscale.sh
# Descripción: Muestra información rápida sobre Tailscale y servicios
# Uso: ./ver-info-tailscale.sh
# Autor: Home Automation From Scratch
################################################################################

echo "========================================="
echo "INFORMACIÓN DE TAILSCALE Y SERVICIOS"
echo "========================================="
echo ""

# Verificar si Tailscale está instalado
if ! command -v tailscale &> /dev/null; then
    echo "❌ Tailscale no está instalado"
    echo "Instala con: curl -fsSL https://tailscale.com/install.sh | sh"
    exit 1
fi

# Información de IPs
echo "📡 IPs del servidor:"
LOCAL_IP=$(hostname -I | awk '{print $1}')
TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "No disponible")

echo "   Local:     $LOCAL_IP"
echo "   Tailscale: $TAILSCALE_IP"
echo ""

# Estado de Tailscale
echo "🔌 Estado de Tailscale:"
if systemctl is-active --quiet tailscaled; then
    echo "   Servicio: ✅ Activo"
else
    echo "   Servicio: ❌ Inactivo"
fi

TAILSCALE_STATUS=$(tailscale status 2>/dev/null)
if [ -n "$TAILSCALE_STATUS" ]; then
    echo "   Conexión: ✅ Conectado"
    echo ""
    echo "   Dispositivos conectados:"
    tailscale status --peers=false | grep -v "^#" | head -n 5 | sed 's/^/   - /'
else
    echo "   Conexión: ❌ Sin conexión"
fi
echo ""

# Información de servicios (si Docker está disponible)
if command -v docker &> /dev/null; then
    echo "🐳 Contenedores activos:"
    docker ps --format "table {{.Names}}\t{{.Status}}" | head -n 6 | sed 's/^/   /'
    echo ""
fi

# URLs de acceso
if [ -n "$TAILSCALE_IP" ] && [ "$TAILSCALE_IP" != "No disponible" ]; then
    echo "🌐 URLs de acceso (Tailscale):"
    echo "   Home Assistant:  http://$TAILSCALE_IP:8123"
    echo "   Portainer:       https://$TAILSCALE_IP:9443"
    echo "   AdGuard Home:    http://$TAILSCALE_IP:3001"
    echo "   Uptime Kuma:     http://$TAILSCALE_IP:3003"
    echo "   Nextcloud:       http://$TAILSCALE_IP:8081"
    echo "   Zigbee2MQTT:     http://$TAILSCALE_IP:8080"
    echo "   ESPHome:         http://$TAILSCALE_IP:6052"
    echo ""
    
    echo "🔗 URLs de acceso (Local):"
    echo "   Home Assistant:  http://$LOCAL_IP:8123"
    echo "   Portainer:       https://$LOCAL_IP:9443"
    echo "   AdGuard Home:    http://$LOCAL_IP:3001"
    echo "   Uptime Kuma:     http://$LOCAL_IP:3003"
    echo "   Nextcloud:       http://$LOCAL_IP:8081"
    echo "   Zigbee2MQTT:     http://$LOCAL_IP:8080"
    echo "   ESPHome:         http://$LOCAL_IP:6052"
    echo ""
fi

# Información del sistema
echo "💻 Información del sistema:"
echo "   Hostname: $(hostname)"
echo "   Uptime:   $(uptime -p | sed 's/up //')"
echo ""

# Estado del watchdog (si existe)
if [ -f /usr/local/bin/tailscale-watchdog.sh ]; then
    echo "🛡️  Watchdog: ✅ Configurado"
    if [ -f /var/log/tailscale-watchdog.log ]; then
        LAST_LOG=$(tail -n 1 /var/log/tailscale-watchdog.log 2>/dev/null)
        if [ -n "$LAST_LOG" ]; then
            echo "   Última verificación: $(echo "$LAST_LOG" | cut -d']' -f1 | tr -d '[')"
        fi
    fi
else
    echo "🛡️  Watchdog: ❌ No configurado"
    echo "   Configura con: sudo cp tailscale-watchdog.sh /usr/local/bin/"
fi
echo ""

echo "========================================="

