# Configuración del Router Interno (Mikrotik)

## Objetivo

El Router Interno conecta la red interna con el resto de la infraestructura:
- Proporciona conectividad entre la LAN interna y el Router Externo
- Enruta tráfico desde 192.168.0.0/24 hacia el exterior
- Actúa como gateway para los clientes internos

## Interfaces

```
ether1: Transit hacia Router Externo - 172.16.0.2/30
ether2: LAN Interna - 192.168.0.1/24
```

## Acceso Inicial

1. Iniciar la VM del Router Interno
2. Esperar carga del sistema
3. Usuario: `admin`
4. Password: (vacío, presionar Enter)

## Configuración Paso a Paso

### 1. Configurar Interfaces

```bash
# Configurar interface Transit (ether1)
/ip address
add address=172.16.0.2/30 interface=ether1 network=172.16.0.0

# Configurar interface LAN Interna (ether2)
/ip address
add address=192.168.0.1/24 interface=ether2 network=192.168.0.0
```

### 2. Configurar Rutas

```bash
# Ruta por defecto hacia Router Externo
/ip route
add dst-address=0.0.0.0/0 gateway=172.16.0.1 comment="Default route to Router Externo"

# Ruta hacia DMZ
/ip route
add dst-address=10.0.0.0/24 gateway=172.16.0.1 comment="Route to DMZ"
```

### 3. Configurar DNS

```bash
# Configurar DNS servers
/ip dns
set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes
```

### 4. Configurar DHCP Server para LAN Interna

El DHCP server proporcionará IPs automáticas a los clientes (aunque usaremos IPs estáticas):

```bash
# Crear pool de direcciones
/ip pool
add name=dhcp_pool_lan ranges=192.168.0.50-192.168.0.100

# Configurar DHCP server
/ip dhcp-server
add name=dhcp_lan address-pool=dhcp_pool_lan interface=ether2 disabled=no

# Configurar red DHCP
/ip dhcp-server network
add address=192.168.0.0/24 gateway=192.168.0.1 dns-server=8.8.8.8,8.8.4.4 comment="LAN Interna"
```

### 5. Configurar NAT

```bash
# NAT para salida a Internet
/ip firewall nat
add chain=srcnat out-interface=ether1 action=masquerade comment="NAT LAN Interna hacia exterior"
```

### 6. Configurar Firewall

```bash
# Permitir tráfico establecido y relacionado
/ip firewall filter
add chain=input connection-state=established,related action=accept comment="Accept established/related"

# Permitir ICMP (ping)
add chain=input protocol=icmp action=accept comment="Accept ICMP"

# Permitir acceso SSH desde LAN interna
add chain=input in-interface=ether2 protocol=tcp dst-port=22 action=accept comment="Accept SSH from LAN"

# Permitir Winbox desde LAN interna
add chain=input in-interface=ether2 protocol=tcp dst-port=8291 action=accept comment="Accept Winbox from LAN"

# Permitir DNS queries desde LAN interna
add chain=input in-interface=ether2 protocol=udp dst-port=53 action=accept comment="Accept DNS from LAN"
add chain=input in-interface=ether2 protocol=tcp dst-port=53 action=accept comment="Accept DNS from LAN"

# Permitir DHCP desde LAN interna
add chain=input in-interface=ether2 protocol=udp dst-port=67 action=accept comment="Accept DHCP"

# Forward: Permitir todo el tráfico desde LAN interna
add chain=forward in-interface=ether2 action=accept comment="Allow all from LAN"

# Forward: Permitir respuestas hacia LAN interna
add chain=forward out-interface=ether2 connection-state=established,related action=accept comment="Allow established to LAN"

# Drop todo lo demás en input
add chain=input action=drop comment="Drop all other input"

# Drop en forward (protección adicional)
add chain=forward action=drop comment="Drop all other forward"
```

### 7. Habilitar Interfaces

```bash
# Verificar y habilitar interfaces
/interface enable ether1
/interface enable ether2
```

### 8. Configurar Identidad

```bash
/system identity
set name=Router_Interno
```

## Verificación

### Verificar Direcciones IP

```bash
/ip address print
```

**Salida esperada:**
```
# ADDRESS            INTERFACE
0 172.16.0.2/30      ether1
1 192.168.0.1/24     ether2
```

### Verificar Rutas

```bash
/ip route print
```

**Salida esperada:**
```
0 D   0.0.0.0/0         172.16.0.1      (default route)
1     10.0.0.0/24       172.16.0.1      (route to DMZ)
2 C   172.16.0.0/30     ether1          (connected)
3 C   192.168.0.0/24    ether2          (connected)
```

### Verificar Conectividad

```bash
# Ping al Router Externo
/ping 172.16.0.1 count=4

# Ping a DMZ
/ping 10.0.0.1 count=4

# Ping a Internet
/ping 8.8.8.8 count=4
/ping google.com count=4
```

### Verificar DHCP Server

```bash
/ip dhcp-server print
```

**Debe mostrar el servidor dhcp_lan como "enabled"**

### Verificar NAT

```bash
/ip firewall nat print
```

## Configuración Completa (Script Unificado)

Copia y pega todo esto en la consola de Mikrotik:

```bash
# ===== CONFIGURACIÓN ROUTER INTERNO =====

# Configurar interfaces
/ip address add address=172.16.0.2/30 interface=ether1 network=172.16.0.0
/ip address add address=192.168.0.1/24 interface=ether2 network=192.168.0.0

# Configurar rutas
/ip route add dst-address=0.0.0.0/0 gateway=172.16.0.1 comment="Default route to Router Externo"
/ip route add dst-address=10.0.0.0/24 gateway=172.16.0.1 comment="Route to DMZ"

# Configurar DNS
/ip dns set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes

# Configurar DHCP Server
/ip pool add name=dhcp_pool_lan ranges=192.168.0.50-192.168.0.100
/ip dhcp-server add name=dhcp_lan address-pool=dhcp_pool_lan interface=ether2 disabled=no
/ip dhcp-server network add address=192.168.0.0/24 gateway=192.168.0.1 dns-server=8.8.8.8,8.8.4.4 comment="LAN Interna"

# Configurar NAT
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT LAN Interna hacia exterior"

# Configurar Firewall
/ip firewall filter add chain=input connection-state=established,related action=accept comment="Accept established/related"
/ip firewall filter add chain=input protocol=icmp action=accept comment="Accept ICMP"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=22 action=accept comment="Accept SSH from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=8291 action=accept comment="Accept Winbox from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=udp dst-port=53 action=accept comment="Accept DNS from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=53 action=accept comment="Accept DNS from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=udp dst-port=67 action=accept comment="Accept DHCP"
/ip firewall filter add chain=forward in-interface=ether2 action=accept comment="Allow all from LAN"
/ip firewall filter add chain=forward out-interface=ether2 connection-state=established,related action=accept comment="Allow established to LAN"
/ip firewall filter add chain=input action=drop comment="Drop all other input"
/ip firewall filter add chain=forward action=drop comment="Drop all other forward"

# Habilitar interfaces
/interface enable ether1
/interface enable ether2

# Configurar identidad
/system identity set name=Router_Interno

# Mensaje de confirmación
:put "Router Interno configurado correctamente"
```

## Pruebas desde Router Interno

### Test 1: Conectividad Básica

```bash
# Ping a Router Externo
/ping 172.16.0.1

# Ping a Firewall Externo
/ping 10.0.0.253

# Ping a Servidor Web DMZ
/ping 10.0.0.1

# Ping a Internet
/ping 8.8.8.8
/ping google.com
```

### Test 2: Resolución DNS

```bash
/tool resolve google.com
/tool resolve facebook.com
```

### Test 3: Traceroute

```bash
# Trazar ruta hacia Internet
/tool traceroute 8.8.8.8

# Trazar ruta hacia DMZ
/tool traceroute 10.0.0.1
```

## Configuración de Seguridad

### Cambiar Password del Admin

```bash
/user set admin password=tu_password_seguro
```

### Deshabilitar Servicios Innecesarios

```bash
/ip service
disable telnet
disable ftp
disable www
disable www-ssl
# Mantener solo SSH y Winbox habilitados
```

### Configurar Timeouts

```bash
/ip service
set ssh port=22 address=192.168.0.0/24
set winbox port=8291 address=192.168.0.0/24
```

Esto limita el acceso de administración solo desde la LAN interna.

## Monitoreo y Logs

### Ver Logs del Sistema

```bash
/log print
```

### Ver Reglas de Firewall Activas con Contadores

```bash
/ip firewall filter print stats
```

### Monitorear Tráfico en Interfaces

```bash
/interface monitor-traffic ether1,ether2
```

(Presiona Ctrl+C para detener)

### Ver Leases DHCP

```bash
/ip dhcp-server lease print
```

Aquí verás los clientes que obtienen IP por DHCP.

## Troubleshooting

### No hay conectividad hacia el Router Externo

```bash
# Verificar cable conectado
/interface print

# Ver estado de ether1
/interface ethernet monitor ether1

# Si dice "no-link", verificar en VirtualBox que el cable esté conectado
```

### Los clientes no obtienen IP por DHCP

```bash
# Verificar servidor DHCP está corriendo
/ip dhcp-server print

# Ver logs del DHCP server
/log print where topics~"dhcp"

# Habilitar servidor si está disabled
/ip dhcp-server enable dhcp_lan
```

### No resuelve nombres DNS

```bash
# Verificar DNS servers configurados
/ip dns print

# Test manual de resolución
/tool resolve google.com

# Ver cache DNS
/ip dns cache print
```

### No hay NAT funcionando

```bash
# Verificar regla NAT existe
/ip firewall nat print

# Ver estadísticas de NAT
/ip firewall nat print stats

# Si no hay bytes, la regla no está siendo usada
```

## Optimizaciones

### Configurar Bandwidth Control (Opcional)

Si quieres limitar el ancho de banda:

```bash
# Queue simple para limitar todo el tráfico de LAN
/queue simple
add name=LAN_Limit target=192.168.0.0/24 max-limit=50M/50M
```

### Configurar NTP para sincronización de hora

```bash
/system ntp client
set enabled=yes primary-ntp=200.24.210.11 secondary-ntp=200.186.125.195
```

(Servidores NTP de Colombia - ajusta según tu país)

## Backup de Configuración

### Crear Backup

```bash
/system backup save name=router_interno_backup
```

### Exportar Configuración

```bash
/export file=router_interno_config
```

Los archivos se guardan en la memoria del router y pueden descargarse via FTP si lo habilitas.

## Siguiente Paso

Continuar con:
- `06_configuracion_firewall_interno.md` (Control Parental)
