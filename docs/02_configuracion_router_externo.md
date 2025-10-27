# Configuración del Router Externo (Mikrotik)

## Objetivo

El Router Externo tiene 3 interfaces y su función es:
- Conectar la red a Internet (WAN)
- Proporcionar acceso a la DMZ
- Enrutar tráfico hacia el Router Interno

## Interfaces

```
ether1: WAN (DHCP desde NAT de VirtualBox) - Internet simulado
ether2: DMZ - 10.0.0.254/24
ether3: Transit hacia Router Interno - 172.16.0.1/30
```

## Acceso Inicial a Mikrotik

1. Iniciar la VM del Router Externo
2. Esperar a que cargue el sistema
3. Usuario por defecto: `admin`
4. Password: (vacío, presiona Enter)

## Configuración Paso a Paso

### 1. Configurar Interfaces

```bash
# Configurar interface WAN (ether1) - Obtiene IP por DHCP de VirtualBox
/ip dhcp-client
add interface=ether1 disabled=no

# Configurar interface DMZ (ether2)
/ip address
add address=10.0.0.254/24 interface=ether2 network=10.0.0.0

# Configurar interface Transit (ether3)
/ip address
add address=172.16.0.1/30 interface=ether3 network=172.16.0.0
```

### 2. Configurar NAT para Salida a Internet

```bash
# NAT para que DMZ y red interna puedan salir a Internet
/ip firewall nat
add chain=srcnat out-interface=ether1 action=masquerade comment="NAT hacia Internet"
```

### 3. Configurar Rutas Estáticas

```bash
# Ruta por defecto hacia Internet (VirtualBox NAT gateway)
/ip route
add dst-address=0.0.0.0/0 gateway=10.0.2.2 comment="Default route to Internet"

# Ruta hacia la red interna (192.168.0.0/24) vía Router Interno
/ip route
add dst-address=192.168.0.0/24 gateway=172.16.0.2 comment="Route to Internal LAN"
```

### 4. Configurar DNS

```bash
# Configurar DNS servers
/ip dns
set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes
```

### 5. Configurar Firewall Básico

```bash
# Permitir tráfico establecido y relacionado
/ip firewall filter
add chain=input connection-state=established,related action=accept comment="Accept established/related"

# Permitir ICMP (ping)
add chain=input protocol=icmp action=accept comment="Accept ICMP"

# Permitir acceso SSH desde todas las redes (para administración)
add chain=input protocol=tcp dst-port=22 action=accept comment="Accept SSH"

# Permitir Winbox desde todas las redes (para administración)
add chain=input protocol=tcp dst-port=8291 action=accept comment="Accept Winbox"

# Permitir DNS queries
add chain=input protocol=udp dst-port=53 action=accept comment="Accept DNS"
add chain=input protocol=tcp dst-port=53 action=accept comment="Accept DNS"

# Forward: Permitir todo el tráfico entre las interfaces
add chain=forward action=accept comment="Allow all forwarding"

# Drop todo lo demás en input
add chain=input action=drop comment="Drop all other input"
```

### 6. Habilitar Interfaces

```bash
# Verificar que todas las interfaces estén habilitadas
/interface print
# Si alguna está deshabilitada:
/interface enable ether1
/interface enable ether2
/interface enable ether3
```

## Verificación

### Verificar Direcciones IP

```bash
/ip address print
```

**Salida esperada:**
```
# ADDRESS            INTERFACE
0 10.0.2.15/24       ether1     (DHCP desde VirtualBox)
1 10.0.0.254/24      ether2
2 172.16.0.1/30      ether3
```

### Verificar Rutas

```bash
/ip route print
```

**Salida esperada:**
```
0 D   0.0.0.0/0         10.0.2.2        (default route)
1     10.0.0.0/24       ether2
2     172.16.0.0/30     ether3
3     192.168.0.0/24    172.16.0.2
```

### Verificar Conectividad a Internet

```bash
/ping 8.8.8.8 count=4
```

**Debe responder con éxito**

### Verificar NAT

```bash
/ip firewall nat print
```

## Configuración Completa (Script)

Puedes copiar y pegar todo esto en la consola de Mikrotik:

```bash
# ===== CONFIGURACIÓN ROUTER EXTERNO =====

# Configurar interfaces
/ip dhcp-client add interface=ether1 disabled=no
/ip address add address=10.0.0.254/24 interface=ether2 network=10.0.0.0
/ip address add address=172.16.0.1/30 interface=ether3 network=172.16.0.0

# NAT hacia Internet
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT hacia Internet"

# Rutas
/ip route add dst-address=0.0.0.0/0 gateway=10.0.2.2 comment="Default route to Internet"
/ip route add dst-address=192.168.0.0/24 gateway=172.16.0.2 comment="Route to Internal LAN"

# DNS
/ip dns set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes

# Firewall
/ip firewall filter add chain=input connection-state=established,related action=accept comment="Accept established/related"
/ip firewall filter add chain=input protocol=icmp action=accept comment="Accept ICMP"
/ip firewall filter add chain=input protocol=tcp dst-port=22 action=accept comment="Accept SSH"
/ip firewall filter add chain=input protocol=tcp dst-port=8291 action=accept comment="Accept Winbox"
/ip firewall filter add chain=input protocol=udp dst-port=53 action=accept comment="Accept DNS"
/ip firewall filter add chain=input protocol=tcp dst-port=53 action=accept comment="Accept DNS"
/ip firewall filter add chain=forward action=accept comment="Allow all forwarding"
/ip firewall filter add chain=input action=drop comment="Drop all other input"

# Habilitar interfaces
/interface enable ether1
/interface enable ether2
/interface enable ether3

# Guardar configuración
/system identity set name=Router_Externo
```

## Acceso Remoto con Winbox (Opcional)

1. Descargar Winbox desde https://mikrotik.com/download
2. Ejecutar Winbox
3. Conectarse a: 10.0.0.254 o 172.16.0.1
4. Usuario: admin
5. Password: (vacío o el que hayas configurado)

## Troubleshooting

### No obtiene IP por DHCP en ether1
```bash
/ip dhcp-client print detail
# Verificar que esté "enabled" y "bound"
```

### No hay conectividad entre interfaces
```bash
# Verificar firewall no está bloqueando
/ip firewall filter print
# Temporalmente deshabilitar reglas problemáticas
/ip firewall filter disable [número]
```

### No resuelve nombres DNS
```bash
# Verificar DNS servers
/ip dns print
# Probar resolución
/resolve google.com
```

## Configuración de Seguridad Adicional

### Cambiar contraseña de admin

```bash
/user set admin password=tu_password_seguro
```

### Deshabilitar servicios innecesarios

```bash
/ip service
disable telnet
disable ftp
disable www
# Dejar solo SSH y Winbox habilitados
```

## Siguiente Paso

Una vez configurado el Router Externo, continuar con:
- `03_configuracion_firewall_externo.md`
