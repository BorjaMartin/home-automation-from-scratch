#!/bin/bash

################################################################################
# Script: instalar-tailscale.sh
# Descripción: Instala Tailscale en Ubuntu Server de forma nativa
# Uso: ./instalar-tailscale.sh
# Autor: Home Automation From Scratch
################################################################################

set -e  # Salir si hay algún error

echo "========================================="
echo "Instalación de Tailscale VPN"
echo "========================================="
echo ""

# Verificar que estamos en Ubuntu/Debian
if [ ! -f /etc/debian_version ]; then
    echo "ERROR: Este script está diseñado para Ubuntu/Debian"
    exit 1
fi

# Verificar si Tailscale ya está instalado
if command -v tailscale &> /dev/null; then
    echo "⚠️  Tailscale ya está instalado"
    echo "Versión instalada: $(tailscale version | head -n1)"
    read -p "¿Deseas reinstalarlo? (s/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Ss]$ ]]; then
        echo "Instalación cancelada"
        exit 0
    fi
    echo "Reinstalando Tailscale..."
fi

# Actualizar el sistema
echo "📦 Actualizando el sistema..."
sudo apt update && sudo apt upgrade -y

# Instalar dependencias necesarias
echo "📦 Instalando dependencias..."
sudo apt install -y curl jq

# Instalar Tailscale usando el método oficial
echo "📥 Instalando Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sh

# Verificar instalación
if command -v tailscale &> /dev/null; then
    echo ""
    echo "✅ Tailscale instalado correctamente"
    echo "Versión: $(tailscale version | head -n1)"
    echo ""
    
    # Preguntar si desea iniciar Tailscale ahora
    read -p "¿Deseas iniciar Tailscale ahora? (S/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        echo ""
        echo "🔐 Iniciando Tailscale..."
        echo "Sigue las instrucciones para autenticar:"
        echo ""
        
        # Preguntar si desea desactivar DNS management
        read -p "¿Deseas desactivar DNS management? (recomendado si usas AdGuard) (S/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            sudo tailscale up --accept-dns=false
        else
            sudo tailscale up
        fi
        
        echo ""
        echo "✅ Tailscale iniciado"
        echo ""
        echo "📊 Estado actual:"
        tailscale status
        echo ""
        echo "🌐 IP de Tailscale: $(tailscale ip -4)"
        echo ""
    fi
    
    # Verificar que el servicio está habilitado
    if ! systemctl is-enabled --quiet tailscaled; then
        echo "🔧 Habilitando autoarranque de Tailscale..."
        sudo systemctl enable tailscaled
    fi
    
    echo ""
    echo "========================================="
    echo "✅ Instalación completada"
    echo "========================================="
    echo ""
    echo "Próximos pasos:"
    echo "1. Autentica Tailscale con: sudo tailscale up"
    echo "2. Configura el watchdog: ver 02-tailscale-vpn.md"
    echo "3. Instala Tailscale en tus dispositivos cliente"
    echo ""
else
    echo "❌ Error: Tailscale no se instaló correctamente"
    exit 1
fi

