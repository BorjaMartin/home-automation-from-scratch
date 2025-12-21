
## 🦟 MOSQUITTO (MQTT Broker)
```
yamlmosquitto:
  image: eclipse-mosquitto:latest
  container_name: mosquitto
  restart: unless-stopped
  ports:
    - "1883:1883"   # MQTT
    - "9001:9001"   # WebSockets
```

**¿Qué es MQTT?**
Un protocolo de mensajería ligero para dispositivos IoT.
Analogía:

**MQTT es como WhatsApp para dispositivos**
Mosquitto es el servidor de WhatsApp
Los dispositivos IoT son los usuarios que se envían mensajes

**¿Para qué lo necesitas?**

Comunicación entre Home Assistant y dispositivos
Bridge entre Zigbee y Home Assistant
Sensores ESP32/ESP8266 se conectan aquí

**Puertos:**
- 1883 = Puerto estándar MQTT (sin encriptar)
- 9001 = WebSockets (para apps web)

## 🏠 HOME ASSISTANT

```
homeassistant:
  image: ghcr.io/home-assistant/home-assistant:stable
  container_name: homeassistant
  restart: unless-stopped
  privileged: true
  network_mode: host
```

**¿Qué es `privileged: true`?**
Le da al contenedor acceso casi completo al hardware del host.

**¿Por qué lo necesita Home Assistant?**
Para acceder a:
- Bluetooth
- USB devices
- GPIO pins
- Sensores del sistema

**⚠️ Nota de seguridad:**
`privileged` solo debe usarse con software de confianza como Home Assistant.

---

**¿Qué es `network_mode: host`?**

**Modo normal (bridge):**
```
Tu red → Docker (192.168.1.33) → Contenedor (172.17.0.2)
```
Los contenedores tienen su propia IP interna.

**Modo host:**

Tu red → Docker (192.168.1.33) = Contenedor (192.168.1.33)

> ⚠️ El contenedor usa directamente la IP del servidor.
>
> ¿Por qué Home Assistant usa host?
> Para descubrir automáticamente dispositivos en tu red:
> 
> - Chromecast
> - Smart TVs
> - Impresoras
> - Dispositivos Zigbee/Z-Wave
> - mDNS/Zeroconf/Avahi
> 
> **Consecuencia:**
> Home Assistant estará accesible en http://192.168.1.33:8123 (no necesitas mapear el puerto).

```
depends_on:
  - mosquitto
```

**¿Qué hace?**

Le dice a Docker: "Inicia Mosquitto ANTES que Home Assistant".

**¿Por qué?**
Home Assistant intentará conectarse a Mosquitto al arrancar. Si Mosquitto no está corriendo, fallará.

**Orden de inicio:**

1. Portainer
2. Mosquitto
3. Home Assistant (espera a Mosquitto)
4. Zigbee2MQTT (espera a Mosquitto)
5. ESPHome



## 🔵 ZIGBEE2MQTT

> ⚠️ Si NO tienes adaptador Zigbee, Zigbee2MQTT no arrancará correctamente.
Solución temporal: Comentar en la configuración del docker de zigbee2mqtt, la configuración de devices

```
  zigbee2mqtt:
    image: koenkk/zigbee2mqtt:latest
    container_name: zigbee2mqtt
    restart: unless-stopped
    ports:
      - "8080:8080"   # Web UI
    volumes:
      - ./zigbee2mqtt:/app/data
      - /run/udev:/run/udev:ro
    environment:
      - TZ=Europe/Madrid
    # devices:
    #   - /dev/ttyUSB0:/dev/ttyUSB0  # Adaptador Zigbee (ajustar según tu hardware)
    depends_on:
      - mosquitto
```


```
zigbee2mqtt:
  image: koenkk/zigbee2mqtt:latest
  container_name: zigbee2mqtt
  restart: unless-stopped
  ports:
    - "8080:8080"   # Web UI
```

**¿Qué es Zigbee?**
Un protocolo inalámbrico para dispositivos IoT (como WiFi pero de menor consumo).

**Dispositivos Zigbee comunes:**
- Bombillas Philips Hue, IKEA Trådfri
- Sensores Aqara, Xiaomi
- Enchufes inteligentes
- Sensores de temperatura, humedad, movimiento

**¿Qué hace Zigbee2MQTT?**
Convierte mensajes Zigbee → MQTT → Home Assistant

**Flujo:**

Sensor Zigbee → Adaptador USB → Zigbee2MQTT → Mosquitto (MQTT) → Home Assistant

```
devices:
  - /dev/ttyUSB0:/dev/ttyUSB0
```

**¿Qué es /dev/ttyUSB0?**
La ruta del adaptador Zigbee USB en Linux.

¿Cómo saber cuál es el tuyo?

```
# Ver dispositivos USB conectados
ls -l /dev/ttyUSB*
ls -l /dev/ttyACM*

# O con más detalle
dmesg | grep tty
```


Posibles valores:

- `/dev/ttyUSB0` (mayoría de adaptadores)
- `/dev/ttyACM0` (ConBee II, algunos Sonoff)
- `/dev/ttyAMA0` (GPIO en Raspberry Pi)


>
>⚠️ IMPORTANTE:
>
> Si NO tienes adaptador Zigbee todavía, comenta estas líneas añadiendo #:
> ```
> devices:
>
>    - /dev/ttyUSB0:/dev/ttyUSB0
> ```
>
> Así el contenedor arrancará, y cuando tengas el adaptador, descomentas y reinicias.

## ⚡️ ESPHOME

```
esphome:
  image: esphome/esphome:latest
  container_name: esphome
  restart: unless-stopped
  network_mode: host
```

¿Qué es ESPHome?

Sistema para programar microcontroladores ESP32/ESP8266 sin escribir código C++.

¿Para qué sirve? Crear tus propios dispositivos IoT:

- Sensores de temperatura DIY
- Interruptores inteligentes
- Control de LED strips
- Lectura de contadores eléctricos