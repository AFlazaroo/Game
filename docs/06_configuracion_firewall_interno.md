# Configuración del Firewall Interno con Control Parental (pfSense)

## Objetivo

El Firewall Interno es la segunda capa de seguridad y su función principal es:
- **Control Parental**: Bloquear sitios web con contenido +18 y para adultos
- Filtrado de contenido mediante listas negras de dominios
- Bloqueo de categorías específicas (pornografía, violencia, drogas, etc.)
- Permitir el resto del tráfico ya filtrado por el Firewall Externo

## Arquitectura

Este firewall actúa como proxy transparente o utiliza pfBlockerNG para filtrado DNS:

```
Red Interna (192.168.0.0/24)
         ↓
[Firewall Interno - pfSense]
         ↓
    Hacia Router Interno → Internet
```

## Instalación y Configuración Inicial

### Interfaces

```
WAN: Conectada a Internal_LAN (192.168.0.254/24)
LAN: Conectada a Internal_LAN (192.168.0.253/24)
```

**Nota:** Este firewall está en la misma red que los clientes, funcionando como filtro transparente.

### Instalación

1. Iniciar VM con ISO de pfSense
2. Instalar pfSense (proceso estándar)
3. Reiniciar

### Configuración Inicial por Consola

#### Asignar Interfaces

```
Should VLANs be set up now? → No

WAN interface: em0
LAN interface: em1

Do you want to proceed? → Yes
```

#### Configurar IP de WAN

```
Opción: 2) Set interface(s) IP address

Select: 1 (WAN)

Configure IPv4 via DHCP? → No
IPv4 address: → 192.168.0.254
Subnet: → 24
Upstream gateway: → 192.168.0.1 (Router Interno)

Configure IPv6 via DHCP6? → No
Revert to HTTP? → No
```

#### Configurar IP de LAN

```
Opción: 2) Set interface(s) IP address

Select: 2 (LAN)

Configure IPv4 via DHCP? → No
IPv4 address: → 192.168.0.253
Subnet: → 24
Upstream gateway: → (vacío)

Enable DHCP on LAN? → No (el DHCP lo maneja Router Interno)

Configure IPv6? → No
Revert to HTTP? → No
```

## Configuración vía Web GUI

Acceder desde un cliente en la LAN interna:
```
https://192.168.0.253
Usuario: admin
Password: pfsense
```

### Setup Wizard

1. **General Information**
   - Hostname: firewall-parental
   - Domain: internal.local
   - Primary DNS: 8.8.8.8
   - Secondary DNS: 8.8.4.4

2. **Time Server**
   - Timezone: América/Bogotá

3. **Configure WAN/LAN** (ya configurado)

4. **Set Admin Password** (cambiar password)

## Método 1: Filtrado DNS con pfBlockerNG (Recomendado)

### Instalación de pfBlockerNG

1. **System → Package Manager → Available Packages**
2. Buscar: **pfBlockerNG-devel**
3. Click en **Install** y confirmar
4. Esperar instalación (varios minutos)

### Configuración de pfBlockerNG

#### 1. Configuración Inicial

**Firewall → pfBlockerNG → Settings**

```
Enable pfBlockerNG: ✓
DNSBL Mode: Unbound Python Mode
DNSBL Port: 8081
DNSBL SSL Port: 8443
```

Click "Save"

#### 2. Configurar DNSBL (DNS BlackList)

**Firewall → pfBlockerNG → DNSBL**

**DNSBL Settings:**
```
Enable DNSBL: ✓
DNSBL Mode: Unbound Python mode
Enable TLD: (dejar vacío)
DNSBL IP: 192.168.0.253
```

#### 3. Crear Feeds de Bloqueo

**Firewall → pfBlockerNG → DNSBL → DNSBL Groups**

##### Feed 1: Bloqueo de Sitios Adultos

Click en **Add**

```
Group Name: Adult_Content_Block
Description: Bloquear contenido para adultos +18
State: ON

DNSBL Settings:
- Action: Unbound
- Update Frequency: Once a day
```

**DNSBL Source Definitions:**

Click en "+" para añadir fuentes:

```
Source Name: Shallalist_Porn
State: ON
URL: https://urlhaus.abuse.ch/downloads/text/
Header: (vacío)
Format: Auto
Category: pornography
```

**Listas adicionales recomendadas:**

```bash
# Lista de dominios adultos - Steven Black
https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/porn/hosts

# Lista Ut1 - Pornografía
http://dsi.ut-capitole.fr/blacklists/download/adult.tar.gz

# Lista personal de dominios adultos comunes
Crear lista personalizada (ver abajo)
```

#### 4. Crear Lista Personalizada de Sitios Bloqueados

**Firewall → pfBlockerNG → DNSBL → DNSBL Groups**

Crear nuevo grupo: **Custom_Adult_Block**

En "DNSBL Custom List" añadir dominios manualmente:

```
# Sitios para adultos comunes (ejemplo)
pornhub.com
xvideos.com
xnxx.com
redtube.com
youporn.com
tube8.com
spankbang.com
xhamster.com
chaturbate.com
livejasmin.com
stripchat.com
cam4.com
onlyfans.com

# Sitios de apuestas
bet365.com
888casino.com
betway.com

# Otros sitios a bloquear
# Añadir según necesidades
```

**Importante:** Añadir también variantes:
- www.dominio.com
- m.dominio.com (móvil)
- *.dominio.com (wildcard si es soportado)

#### 5. Aplicar Configuración

1. **Firewall → pfBlockerNG → Update**
2. Click en **Update** para descargar listas
3. Click en **Reload** para aplicar
4. Esperar a que termine (puede tomar varios minutos)

### Configurar DNS Forzado

Para evitar que los clientes usen DNS externos y salten el filtro:

**Firewall → NAT → Port Forward**

#### Regla 1: Redirigir DNS (UDP)

```
Interface: LAN
Protocol: TCP/UDP
Destination: Any
Destination Port: 53
Redirect target IP: 192.168.0.253
Redirect target port: 53
Description: Force DNS queries to pfSense
```

#### Regla 2: Bloquear DNS saliente

**Firewall → Rules → LAN**

Crear regla **antes** de las reglas de permitir:

```
Action: Block
Interface: LAN
Protocol: TCP/UDP
Source: LAN net
Destination: Any
Destination Port: 53
Description: Block external DNS queries
```

**EXCEPTO** para el firewall mismo:

Crear regla **antes** de la anterior:

```
Action: Pass
Interface: LAN
Protocol: TCP/UDP
Source: 192.168.0.253 (This Firewall)
Destination: Any
Destination Port: 53
Description: Allow pfSense to query external DNS
```

### Configurar Página de Bloqueo Personalizada

**Firewall → pfBlockerNG → DNSBL → DNSBL → Web Server**

```
Enable Web Server: ✓
Virtual IP: 192.168.0.253
Port: 8081
SSL Port: 8443

Custom Block Page: (vacío para usar por defecto)
```

O crear página personalizada en:

**Firewall → pfBlockerNG → DNSBL → DNSBL → DNSBL → Custom**

HTML de página personalizada:

```html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Acceso Bloqueado - Control Parental</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f44336;
            color: white;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            text-align: center;
            background: rgba(0,0,0,0.3);
            padding: 50px;
            border-radius: 10px;
        }
        h1 { font-size: 3em; }
        .icon { font-size: 5em; }
    </style>
</head>
<body>
    <div class="container">
        <div class="icon">🚫</div>
        <h1>Acceso Bloqueado</h1>
        <h2>Control Parental Activo</h2>
        <p>El sitio web que intentas acceder ha sido bloqueado por contener contenido inapropiado.</p>
        <p><strong>Categoría:</strong> Contenido para adultos (+18)</p>
        <hr>
        <p><small>Si crees que esto es un error, contacta al administrador de red.</small></p>
    </div>
</body>
</html>
```

## Método 2: Proxy Squid con SquidGuard (Alternativo)

### Instalación de Squid

**System → Package Manager → Available Packages**

Instalar:
1. **squid** - Proxy server
2. **squidGuard** - Content filter

### Configuración de Squid

**Services → Squid Proxy Server → General**

```
Enable Squid Proxy: ✓
Proxy Interface: LAN
Proxy Port: 3128
Transparent Proxy: ✓ (importante)
```

**Cache Management:**
```
Hard Disk Cache Size: 100 MB
Memory Cache Size: 8 MB
```

**Access Control:**
```
Allowed Subnets: 192.168.0.0/24
```

Click "Save"

### Configuración de SquidGuard

**Services → SquidGuard Proxy Filter → General Settings**

```
Enable SquidGuard: ✓
Enable Log: ✓
Enable GUI Log: ✓
```

**Target Categories:**

Crear categoría: **adult**

```
Name: adult
Domain List: (añadir dominios)
URL List: (añadir URLs específicas)
Expressions List: porn|xxx|sex|adult
Log: ✓
```

**Group ACL:**

```
Group Name: default
Default Access: all → allow
adult → deny
```

**Save** y **Apply**

## Configuración de Reglas de Firewall

### Reglas LAN

**Firewall → Rules → LAN**

#### Regla 1: Permitir tráfico establecido

```
Action: Pass
Protocol: Any
Source: LAN net
Destination: Any
Description: Allow all LAN traffic (ya filtrado por pfBlockerNG)
```

Esto es suficiente porque pfBlockerNG filtra a nivel DNS.

## Verificación y Pruebas

### Verificar pfBlockerNG está activo

**Status → pfBlockerNG**

Debe mostrar:
- DNSBL: Running
- Feeds: Updated
- Blocked domains: > 0

### Probar desde Cliente

#### Test 1: DNS Lookup de Sitio Bloqueado

```bash
# Desde Windows
nslookup pornhub.com

# Debería resolver a 192.168.0.253 (bloqueado)
```

```bash
# Desde Linux
dig pornhub.com

# Debería mostrar IP del firewall
```

#### Test 2: Acceso HTTP a Sitio Bloqueado

En navegador:
```
http://pornhub.com
```

Debería mostrar página de bloqueo.

#### Test 3: Sitios Normales

```
http://google.com
http://wikipedia.org
http://youtube.com
```

Deben funcionar normalmente.

### Ver Estadísticas de Bloqueos

**Firewall → pfBlockerNG → Reports**

Aquí verás:
- Dominios bloqueados
- Intentos de acceso
- Top clientes bloqueados
- Top dominios bloqueados

### Logs

**Status → System Logs → pfBlockerNG**

Ver logs en tiempo real de bloqueos.

## Lista Extendida de Sitios para Bloquear

### Crear archivo de dominios

```
# Contenido adulto
pornhub.com
xvideos.com
xnxx.com
redtube.com
youporn.com
tube8.com
xtube.com
xhamster.com
pornerbros.com
spankbang.com
eporner.com
tnaflix.com
porn.com
sex.com
chaturbate.com
livejasmin.com
stripchat.com
bongacams.com
cam4.com
camsoda.com
myfreecams.com
onlyfans.com

# Sitios de citas adultos
ashleymadison.com
adultfriendfinder.com

# Apuestas y casinos
bet365.com
888casino.com
betway.com
williamhill.com
pokerstars.com

# Drogas
silk-road.com
dark-web-markets.com
```

## Whitelist - Sitios Siempre Permitidos

Si necesitas permitir sitios específicos que están en listas de bloqueo:

**Firewall → pfBlockerNG → DNSBL → Whitelist**

```
google.com
facebook.com
youtube.com
wikipedia.org
educativos.com
```

## Troubleshooting

### pfBlockerNG no bloquea sitios

1. Verificar que está en modo "Unbound Python"
2. **Services → DNS Resolver** debe estar habilitado
3. Force update: **Firewall → pfBlockerNG → Update → Update**

### Los clientes usan DNS externos

1. Verificar reglas de NAT para forzar DNS
2. Bloquear puerto 53 saliente en firewall

### Página de bloqueo no aparece

1. Verificar que Web Server está habilitado en pfBlockerNG
2. Verificar puerto 8081 está abierto

### Sitios HTTPS no se bloquean correctamente

HTTPS es difícil de interceptar sin certificados. pfBlockerNG bloquea a nivel DNS, que funciona para HTTPS también.

## Configuración Avanzada

### Bloquear por Horario

**Firewall → Schedules**

Crear horario: **Horario_Escolar**

```
Días: Lunes a Viernes
Hora: 08:00 - 18:00
```

Luego en reglas de firewall, añadir Schedule.

### Diferentes Políticas por IP

Crear alias para diferentes grupos:

**Firewall → Aliases → IP**

```
Name: Computers_Kids
Type: Host(s)
IP: 192.168.0.10, 192.168.0.11
```

Aplicar reglas específicas solo a este alias.

### Notificaciones

**System → Advanced → Notifications**

Configurar email para recibir alertas cuando:
- Lista de bloqueo se actualiza
- Se bloquean X intentos por hora

## Siguiente Paso

Continuar con:
- `07_configuracion_clientes.md`
