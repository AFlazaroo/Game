# Guía de Pruebas y Validación - Video Demostración

## Objetivo

Este documento proporciona una guía paso a paso para realizar las pruebas y grabar el video de demostración que cumple con todos los requisitos del proyecto.

## Requisitos de la Demostración

Según las indicaciones del profesor, debes demostrar:

✅ **1. Topología en VirtualBox** con todas las VMs funcionando
✅ **2. DMZ accesible desde WAN e Interna**
✅ **3. Interna con acceso a WAN, pero WAN sin acceso a Interna**
✅ **4. Firewall bloqueando conexiones hacia Interna**
✅ **5. Firewall bloqueando páginas +18**
✅ **6. Todo el tráfico no autorizado hacia Interna va a DMZ**

## Preparación del Video

### Herramientas de Grabación Recomendadas

**Windows:**
- OBS Studio (gratuito): https://obsproject.com/
- ShareX (gratuito): https://getsharex.com/
- Windows Game Bar (Win+G)

**Linux:**
- OBS Studio: `sudo apt install obs-studio`
- SimpleScreenRecorder: `sudo apt install simplescreenrecorder`
- Kazam: `sudo apt install kazam`

### Configuración de Grabación

```
Resolución: 1920x1080 (Full HD)
FPS: 30
Codec: H.264
Audio: Micrófono activado para narrar
Duración recomendada: 10-15 minutos
```

## Script del Video - Guión Completo

### Introducción (1-2 minutos)

**Narración sugerida:**

> "Buenos días/tardes. En este video voy a demostrar la topología de red con seguridad y filtrado que he implementado utilizando VirtualBox, Mikrotik y pfSense."

**Mostrar:**
1. Diagrama de la topología (puedes crear uno en Draw.io o similar)
2. Lista de componentes:
   - 2 Routers Mikrotik
   - 2 Firewalls pfSense
   - 1 Servidor Web en DMZ
   - 2 Clientes (Windows y Ubuntu)

### Parte 1: Mostrar la Topología en VirtualBox (2 minutos)

**Acciones:**

1. **Abrir VirtualBox**
   - Mostrar todas las VMs creadas
   - Listar cada VM con su función:
     ```
     - Router_Externo (Mikrotik)
     - Firewall_Externo (pfSense)
     - Servidor_Web_DMZ (Ubuntu Server)
     - Router_Interno (Mikrotik)
     - Firewall_Interno_Parental (pfSense)
     - Windows_Cliente
     - Ubuntu_Cliente
     ```

2. **Mostrar Configuración de Redes**
   - Archivo → Herramientas → Administrador de red
   - Mostrar las redes internas creadas:
     ```
     - NAT (WAN simulado)
     - DMZ_Network
     - Transit_Network
     - Internal_LAN
     ```

3. **Mostrar una VM de ejemplo**
   - Seleccionar "Router_Externo" → Configuración → Red
   - Mostrar los 3 adaptadores configurados
   - Explicar brevemente cada interfaz

**Narración:**
> "Como pueden ver, tengo 7 máquinas virtuales configuradas. El Router Externo tiene 3 interfaces de red: una conectada al NAT de VirtualBox simulando Internet, otra a la DMZ, y otra al enlace de tránsito hacia el Router Interno."

### Parte 2: Verificar Conectividad Básica (2 minutos)

**Acciones:**

1. **Iniciar todas las VMs** (si no están ya iniciadas)
   - Mostrar brevemente el inicio de cada una

2. **Router Externo - Verificar IPs**
   ```
   /ip address print
   ```
   - Mostrar las 3 interfaces configuradas

3. **Servidor Web DMZ - Verificar servicio**
   ```bash
   ip addr show
   sudo systemctl status apache2
   ```

4. **Cliente Windows - Verificar configuración**
   ```cmd
   ipconfig /all
   ```

**Narración:**
> "Ahora voy a verificar que todas las máquinas tienen sus IPs configuradas correctamente..."

### Parte 3: Prueba - DMZ Accesible desde WAN (2 minutos)

**Objetivo:** Demostrar que el servidor web en DMZ es accesible desde Internet (WAN)

**Acciones:**

1. **Desde Router Externo (simula WAN)**
   ```bash
   /tool fetch url=http://10.0.0.1
   # o
   /ping 10.0.0.1
   ```

2. **Desde navegador del host (si tienes port forwarding)**
   - Abrir navegador en tu PC host
   - Acceder a: http://localhost:8080 (si configuraste port forwarding)

3. **Alternativamente, desde una VM temporal en WAN**
   - Crear una VM temporal en NAT Network
   - Acceder a la IP pública del Router Externo

**Resultado esperado:**
- ✅ Ping exitoso
- ✅ Página web del servidor DMZ visible

**Narración:**
> "Aquí vemos que desde la WAN puedo acceder al servidor web en la DMZ. El firewall externo permite este tráfico según las reglas configuradas."

### Parte 4: Prueba - DMZ Accesible desde Red Interna (2 minutos)

**Objetivo:** Demostrar que los clientes internos pueden acceder a DMZ

**Acciones:**

1. **Desde Cliente Windows**
   ```cmd
   ping 10.0.0.1
   curl http://10.0.0.1
   # o abrir en navegador
   start http://10.0.0.1
   ```

2. **Desde Cliente Ubuntu**
   ```bash
   ping -c 4 10.0.0.1
   curl http://10.0.0.1
   firefox http://10.0.0.1 &
   ```

3. **Mostrar la página web en el navegador**
   - Mostrar claramente el contenido
   - Señalar la IP del servidor (10.0.0.1)

**Resultado esperado:**
- ✅ Ping exitoso desde ambos clientes
- ✅ Página web visible en navegadores

**Narración:**
> "Desde los clientes en la red interna también puedo acceder al servidor web en la DMZ sin problemas. Esto confirma que la DMZ es accesible desde ambas redes."

### Parte 5: Prueba - Red Interna Accede a Internet (1 minuto)

**Objetivo:** Demostrar que los clientes internos tienen acceso a Internet

**Acciones:**

1. **Desde Cliente Windows**
   ```cmd
   ping 8.8.8.8
   ping google.com
   tracert 8.8.8.8
   ```

2. **Abrir navegador y acceder a sitios normales**
   ```
   http://www.google.com
   http://www.wikipedia.org
   http://www.youtube.com
   ```

3. **Desde Cliente Ubuntu**
   ```bash
   curl -I http://www.google.com
   ```

**Resultado esperado:**
- ✅ Ping a Internet exitoso
- ✅ Navegación web funcional
- ✅ Traceroute muestra la ruta: Client → Router Interno → Router Externo → Internet

**Narración:**
> "Los clientes internos tienen acceso completo a Internet. El traceroute muestra que el tráfico pasa por el Router Interno, luego el Router Externo, y finalmente sale a Internet."

### Parte 6: Prueba - WAN NO Puede Acceder a Red Interna (2 minutos)

**Objetivo:** Demostrar que desde WAN no se puede acceder a los clientes internos

**Acciones:**

1. **Desde Router Externo (simula WAN) intentar acceder a cliente**
   ```bash
   /ping 192.168.0.10 count=10
   ```
   
   **Resultado esperado:** Request timeout o destination unreachable

2. **Intentar conexión TCP a puerto común**
   ```bash
   /tool fetch url=http://192.168.0.10 timeout=10s
   ```
   
   **Resultado esperado:** Connection timeout

3. **Mostrar reglas del Firewall Externo**
   - Acceder a pfSense web GUI: https://10.0.0.253
   - Ir a: Firewall → Rules → WAN
   - Mostrar que NO hay reglas permitiendo acceso a 192.168.0.0/24

**Resultado esperado:**
- ❌ Ping falla (timeout)
- ❌ Conexión HTTP falla
- ✅ Firewall bloquea el tráfico (ver logs si es posible)

**Narración:**
> "Intentando acceder a un cliente interno desde la WAN... como pueden ver, la conexión falla. El firewall está bloqueando correctamente todo el tráfico desde WAN hacia la red interna."

### Parte 7: Prueba - Firewall Bloquea Páginas +18 (3 minutos)

**Objetivo:** Demostrar el control parental bloqueando sitios para adultos

**Acciones:**

1. **Verificar configuración de pfBlockerNG**
   - Acceder a Firewall Interno: https://192.168.0.253
   - Mostrar: Firewall → pfBlockerNG → DNSBL
   - Mostrar listas de bloqueo activas

2. **Desde Cliente Windows - Test DNS**
   ```cmd
   nslookup pornhub.com
   nslookup xvideos.com
   ```
   
   **Resultado esperado:** Resuelve a 192.168.0.253 (IP del firewall)

3. **Desde Cliente Windows - Intentar acceder en navegador**
   ```
   http://pornhub.com
   http://xvideos.com
   http://redtube.com
   ```
   
   **Resultado esperado:** Página de bloqueo o timeout

4. **Mostrar página de bloqueo personalizada**
   - Si configuraste página personalizada, mostrarla
   - Debe decir algo como "Acceso Bloqueado - Control Parental"

5. **Desde Cliente Ubuntu - Mismo test**
   ```bash
   nslookup pornhub.com
   firefox pornhub.com &
   ```

6. **Probar sitio normal para comparación**
   ```
   http://www.google.com
   http://www.wikipedia.org
   ```
   
   **Resultado esperado:** Funcionan normalmente

7. **Mostrar logs de bloqueo**
   - En pfSense: Firewall → pfBlockerNG → Reports
   - Mostrar dominios bloqueados recientemente

**Resultado esperado:**
- ✅ Sitios +18 son bloqueados
- ✅ DNS resuelve a IP del firewall
- ✅ Página de bloqueo se muestra
- ✅ Sitios normales funcionan
- ✅ Logs muestran los bloqueos

**Narración:**
> "Ahora voy a demostrar el control parental. Cuando intento acceder a un sitio para adultos como pornhub.com, el DNS del firewall lo resuelve a su propia IP y muestra una página de bloqueo. Como pueden ver, el sitio está efectivamente bloqueado. Sin embargo, sitios normales como Google funcionan perfectamente."

### Parte 8: Verificar Logs y Estadísticas (1-2 minutos)

**Acciones:**

1. **Firewall Externo - Ver Logs**
   - Status → System Logs → Firewall
   - Mostrar intentos de acceso bloqueados desde WAN a LAN

2. **Firewall Interno - Ver Estadísticas**
   - Firewall → pfBlockerNG → Reports
   - Mostrar gráficas de dominios bloqueados
   - Mostrar top dominios bloqueados

3. **Router Externo - Ver Estadísticas**
   ```bash
   /ip firewall filter print stats
   /interface monitor-traffic ether1,ether2,ether3
   ```

**Narración:**
> "En los logs podemos ver todas las conexiones que han sido bloqueadas. El firewall está funcionando correctamente y protegiendo la red."

### Conclusión (1 minuto)

**Narración sugerida:**

> "En resumen, he demostrado:
> 1. La topología completa en VirtualBox con 7 máquinas virtuales
> 2. El servidor web en DMZ es accesible desde WAN y desde la red interna
> 3. Los clientes internos tienen acceso a Internet
> 4. WAN no puede acceder a la red interna - el firewall la protege
> 5. El control parental está funcionando y bloqueando sitios con contenido +18
> 
> La topología cumple con todos los requisitos solicitados. Gracias por su atención."

---

## Checklist de Validación Pre-Grabación

Antes de grabar, verifica:

### Configuración
- [ ] Todas las VMs están iniciadas y funcionando
- [ ] Router Externo tiene las 3 interfaces configuradas
- [ ] Router Interno tiene las 2 interfaces configuradas
- [ ] Ambos firewalls tienen reglas configuradas
- [ ] Servidor web está corriendo (Apache activo)
- [ ] Clientes tienen IPs configuradas correctamente

### Conectividad Básica
- [ ] Ping desde Cliente a Gateway funciona
- [ ] Ping desde Cliente a Internet funciona
- [ ] Ping desde Cliente a DMZ funciona
- [ ] Resolución DNS funciona

### Seguridad
- [ ] pfBlockerNG está activo en Firewall Interno
- [ ] Listas de bloqueo están actualizadas
- [ ] Reglas de firewall están aplicadas
- [ ] NAT está configurado en ambos routers

### Pruebas Específicas
- [ ] Servidor web DMZ es accesible desde WAN
- [ ] Servidor web DMZ es accesible desde LAN
- [ ] WAN NO puede acceder a LAN (bloqueado)
- [ ] Sitios +18 están bloqueados
- [ ] Sitios normales funcionan

---

## Script de Pruebas Automatizado

### Script Bash (para ejecutar en Ubuntu Cliente)

```bash
#!/bin/bash

echo "=========================================="
echo "  SCRIPT DE VALIDACIÓN DE TOPOLOGÍA"
echo "=========================================="
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Función para test
test_command() {
    local description=$1
    local command=$2
    local expected=$3
    
    echo -n "Test: $description ... "
    
    if eval "$command" &>/dev/null; then
        if [ "$expected" == "success" ]; then
            echo -e "${GREEN}✓ PASS${NC}"
            return 0
        else
            echo -e "${RED}✗ FAIL${NC} (se esperaba fallo)"
            return 1
        fi
    else
        if [ "$expected" == "fail" ]; then
            echo -e "${GREEN}✓ PASS${NC} (bloqueado correctamente)"
            return 0
        else
            echo -e "${RED}✗ FAIL${NC}"
            return 1
        fi
    fi
}

echo "1. CONECTIVIDAD BÁSICA"
echo "----------------------"
test_command "Ping a Gateway (192.168.0.1)" "ping -c 2 -W 2 192.168.0.1" "success"
test_command "Ping a Firewall (192.168.0.253)" "ping -c 2 -W 2 192.168.0.253" "success"
test_command "Ping a Internet (8.8.8.8)" "ping -c 2 -W 2 8.8.8.8" "success"
test_command "Resolución DNS (google.com)" "nslookup google.com" "success"
echo ""

echo "2. ACCESO A DMZ"
echo "---------------"
test_command "Ping a Servidor DMZ (10.0.0.1)" "ping -c 2 -W 2 10.0.0.1" "success"
test_command "HTTP a Servidor DMZ" "curl -s -o /dev/null -w '%{http_code}' http://10.0.0.1 | grep 200" "success"
echo ""

echo "3. ACCESO A INTERNET"
echo "--------------------"
test_command "Acceso HTTP a Google" "curl -s -o /dev/null -w '%{http_code}' http://www.google.com | grep 200" "success"
test_command "Acceso HTTP a Wikipedia" "curl -s -o /dev/null -w '%{http_code}' http://www.wikipedia.org | grep 200" "success"
echo ""

echo "4. CONTROL PARENTAL"
echo "-------------------"
# Verificar que el DNS resuelve sitios bloqueados a la IP del firewall
BLOCKED_IP=$(nslookup pornhub.com 2>/dev/null | grep "Address:" | tail -n1 | awk '{print $2}')
if [ "$BLOCKED_IP" == "192.168.0.253" ]; then
    echo -e "Test: Sitio adulto bloqueado (pornhub.com) ... ${GREEN}✓ PASS${NC}"
else
    echo -e "Test: Sitio adulto bloqueado (pornhub.com) ... ${RED}✗ FAIL${NC} (IP: $BLOCKED_IP)"
fi

test_command "Sitio normal permitido (google.com)" "curl -s -o /dev/null -w '%{http_code}' http://www.google.com | grep 200" "success"
echo ""

echo "=========================================="
echo "  FIN DE PRUEBAS"
echo "=========================================="
```

Guardar como `validate_topology.sh` y ejecutar:

```bash
chmod +x validate_topology.sh
./validate_topology.sh
```

---

## Tips para un Buen Video

### Audio
- Hablar claro y pausado
- Explicar qué estás haciendo en cada paso
- Narrar los resultados esperados vs. obtenidos

### Video
- Resolución mínima 1080p
- Hacer zoom en áreas importantes
- Pausar unos segundos en cada resultado para que se vea claramente

### Edición (opcional)
- Añadir títulos/subtítulos para cada sección
- Resaltar con flechas o círculos elementos importantes
- Añadir intro con tu nombre y el título del proyecto

### Estructura
- Seguir el guión propuesto
- No saltarse ninguna prueba requerida
- Mostrar tanto éxitos como bloqueos (ambos son importantes)

---

## Duración Recomendada por Sección

```
Introducción:                    1-2 min
Topología VirtualBox:            2 min
Conectividad Básica:             2 min
DMZ desde WAN:                   2 min
DMZ desde Interna:               2 min
Interna a Internet:              1 min
WAN bloqueada a Interna:         2 min
Control Parental:                3 min
Logs y Estadísticas:             1-2 min
Conclusión:                      1 min
                                 -------
TOTAL:                           16-19 min
```

Puedes ajustar según necesites, pero intenta que no sea muy largo (máximo 20 minutos).

---

## Exportación del Video

### Configuración Recomendada

```
Formato: MP4 (H.264)
Resolución: 1920x1080 (1080p)
Frame Rate: 30 fps
Bitrate: 5000-8000 kbps
Audio: AAC 192 kbps
```

### Plataformas para Subir

- YouTube (puede ser unlisted si no quieres que sea público)
- Google Drive (compartir link con profesor)
- OneDrive
- Dropbox

---

## Problemas Comunes Durante la Demostración

### Problema: Alguna VM no inicia
- **Solución:** Tener snapshots de todas las VMs funcionando

### Problema: No hay conectividad durante la demo
- **Solución:** Ejecutar el script de validación ANTES de grabar

### Problema: Control parental no bloquea
- **Solución:** Limpiar caché DNS: `ipconfig /flushdns` (Windows) o `sudo systemd-resolve --flush-caches` (Ubuntu)

### Problema: Navegador usa DNS Over HTTPS
- **Solución:** Deshabilitar DoH en configuración del navegador antes de grabar

---

## Archivo de Evidencias (Opcional)

Además del video, puedes crear un documento PDF con screenshots de:
1. Topología en VirtualBox
2. Configuración de cada VM
3. Resultados de pruebas
4. Logs de firewalls
5. Configuraciones importantes

Esto demuestra aún más profesionalismo y puede servir como respaldo.

---

¡Éxito con tu demostración! 🎥🚀
