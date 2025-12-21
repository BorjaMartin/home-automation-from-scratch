#!/bin/bash

################################################################################
# Script: tailscale-watchdog.sh
# Descripción: Verifica y reinicia Tailscale si es necesario
# Uso: Configurar en crontab para ejecución periódica (ej: cada 5 minutos)
# Autor: Home Automation From Scratch
################################################################################

# Configuración
LOG_FILE="/var/log/tailscale-watchdog.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
MAX_LOG_SIZE=10485760  # 10 MB en bytes

# Función para loggear mensajes
log_message() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

# Función para limpiar logs si son demasiado grandes
rotate_log() {
    if [ -f "$LOG_FILE" ] && [ $(stat -f%z "$LOG_FILE" 2>/dev/null || stat -c%s "$LOG_FILE" 2>/dev/null) -gt $MAX_LOG_SIZE ]; then
        mv "$LOG_FILE" "${LOG_FILE}.old"
        log_message "Log rotado (tamaño máximo alcanzado)"
    fi
}

# Crear archivo de log si no existe
touch "$LOG_FILE"

# Rotar log si es necesario
rotate_log

# Verificar si el servicio tailscaled está corriendo
if ! systemctl is-active --quiet tailscaled; then
    log_message "ERROR: tailscaled no está corriendo. Reiniciando..."
    sudo systemctl restart tailscaled
    sleep 5
    
    # Verificar si el reinicio fue exitoso
    if systemctl is-active --quiet tailscaled; then
        log_message "Éxito: tailscaled reiniciado correctamente"
    else
        log_message "ERROR: No se pudo reiniciar tailscaled"
        exit 1
    fi
fi

# Verificar si Tailscale tiene conexión
# Intentamos obtener el estado JSON y verificar si está online
TAILSCALE_STATUS=$(tailscale status --json 2>/dev/null)

if [ -z "$TAILSCALE_STATUS" ]; then
    log_message "ADVERTENCIA: No se pudo obtener el estado de Tailscale"
    exit 0
fi

# Verificar si está online (requiere jq instalado)
if command -v jq &> /dev/null; then
    IS_ONLINE=$(echo "$TAILSCALE_STATUS" | jq -r '.Self.Online' 2>/dev/null || echo "false")
    
    if [ "$IS_ONLINE" != "true" ]; then
        log_message "ADVERTENCIA: Tailscale no está online. Intentando reconectar..."
        sudo systemctl restart tailscaled
        sleep 5
        
        # Verificar nuevamente
        NEW_STATUS=$(tailscale status --json 2>/dev/null)
        NEW_ONLINE=$(echo "$NEW_STATUS" | jq -r '.Self.Online' 2>/dev/null || echo "false")
        
        if [ "$NEW_ONLINE" = "true" ]; then
            log_message "Éxito: Tailscale reconectado correctamente"
        else
            log_message "ERROR: Tailscale sigue sin conexión después del reinicio"
        fi
    fi
else
    # Si jq no está instalado, hacer un ping simple a un dispositivo conocido
    # o verificar que el servicio responde
    if ! tailscale status &>/dev/null; then
        log_message "ADVERTENCIA: No se pudo verificar el estado de Tailscale (jq no instalado)"
        log_message "Instalar jq para mejor detección: sudo apt install jq"
    fi
fi

# Verificar IP de Tailscale
TAILSCALE_IP=$(tailscale ip -4 2>/dev/null)

if [ -z "$TAILSCALE_IP" ]; then
    log_message "ADVERTENCIA: No se pudo obtener la IP de Tailscale"
else
    # Solo loggear si hay un problema (evitar spam en logs)
    # El estado normal no se loggea para mantener logs limpios
    :
fi

exit 0

