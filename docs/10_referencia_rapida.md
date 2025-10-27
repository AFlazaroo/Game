# Referencia Rápida - Cheat Sheet

## Direccionamiento IP

```
┌─────────────────────────────────────────────────────────────┐
│ RED WAN (Simulada)                                          │
│ Network: 10.0.2.0/24 (NAT VirtualBox)                       │
│ Gateway: 10.0.2.2                                           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ ROUTER EXTERNO (Mikrotik)                                   │
│ ether1 (WAN):    DHCP (10.0.2.15)                          │
│ ether2 (DMZ):    10.0.0.254/24                             │
│ ether3 (Transit): 172.16.0.1/30                            │
└─────────────────────────────────────────────────────────────┘
          ↓                                ↓
    ┌─────────────────┐          ┌──────────────────────┐
    │ DMZ Network     │          │ Transit Network      │
    │ 10.0.0.0/24     │          │ 172.16.0.0/30        │
    └─────────────────┘          └──────────────────────┘
          ↓                                ↓
    ┌─────────────────┐          ┌──────────────────────┐
    │ Servidor Web    │          │ ROUTER INTERNO       │
    │ 10.0.0.1        │          │ ether1: 172.16.0.2   │
    │                 │          │ ether2: 192.168.0.1  │
    └─────────────────┘          └──────────────────────┘
                                           ↓
                                 ┌──────────────────────┐
                                 │ LAN Interna          │
                                 │ 192.168.0.0/24       │
                                 └──────────────────────┘
                                           ↓
                        ┌──────────────────┴────────────────────┐
                        ↓                                       ↓
                ┌────────────────┐                   ┌────────────────┐
                │ Windows Cliente│                   │ Ubuntu Cliente │
                │ 192.168.0.10   │                   │ 192.168.0.11   │
                └────────────────┘                   └────────────────┘
```

## Tabla de IPs

| Dispositivo          | Interfaz | IP Address      | Gateway       | DNS             |
|---------------------|----------|-----------------|---------------|-----------------|
| Router Externo      | ether1   | DHCP (10.0.2.x) | 10.0.2.2      | 8.8.8.8         |
| Router Externo      | ether2   | 10.0.0.254/24   | -             | -               |
| Router Externo      | ether3   | 172.16.0.1/30   | -             | -               |
| Firewall Externo    | WAN      | 172.16.0.2/30   | 172.16.0.1    | 8.8.8.8         |
| Firewall Externo    | LAN      | 10.0.0.253/24   | -             | -               |
| Servidor Web DMZ    | eth0     | 10.0.0.1/24     | 10.0.0.253    | 8.8.8.8         |
| Router Interno      | ether1   | 172.16.0.2/30   | 172.16.0.1    | 8.8.8.8         |
| Router Interno      | ether2   | 192.168.0.1/24  | -             | -               |
| Firewall Interno    | WAN      | 192.168.0.254/24| 192.168.0.1   | 8.8.8.8         |
| Firewall Interno    | LAN      | 192.168.0.253/24| -             | -               |
| Windows Cliente     | eth0     | 192.168.0.10/24 | 192.168.0.1   | 192.168.0.253   |
| Ubuntu Cliente      | eth0     | 192.168.0.11/24 | 192.168.0.1   | 192.168.0.253   |

## Puertos Importantes

| Servicio     | Puerto | Protocolo | Ubicación             |
|-------------|--------|-----------|----------------------|
| HTTP        | 80     | TCP       | Servidor DMZ         |
| HTTPS       | 443    | TCP       | Servidor DMZ         |
| SSH         | 22     | TCP       | Todos los dispositivos|
| Winbox      | 8291   | TCP       | Routers Mikrotik     |
| pfSense Web | 443    | TCP       | Firewalls pfSense    |
| DNS         | 53     | UDP/TCP   | Firewalls            |

## Comandos Rápidos Mikrotik

### Ver Configuración
```bash
/ip address print          # Ver IPs
/ip route print           # Ver rutas
/ip firewall nat print    # Ver NAT
/ip firewall filter print # Ver firewall
/interface print stats    # Ver interfaces
```

### Conectividad
```bash
/ping 8.8.8.8                 # Test ping
/tool traceroute 8.8.8.8      # Traceroute
/tool resolve google.com       # Test DNS
/tool fetch url=http://google.com  # Test HTTP
```

### Monitoreo
```bash
/log print                           # Ver logs
/interface monitor-traffic ether1    # Ver tráfico
/ip firewall connection print        # Ver conexiones
```

### Configuración Rápida
```bash
# Cambiar IP
/ip address add address=192.168.1.1/24 interface=ether1

# Agregar ruta
/ip route add dst-address=0.0.0.0/0 gateway=192.168.1.254

# Agregar regla NAT
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade
```

## Comandos Rápidos pfSense

### Consola
```
1) Assign Interfaces       - Asignar interfaces
2) Set interface IP address - Configurar IPs
8) Shell                   - Acceder a shell
15) Restore recent backup  - Restaurar backup
```

### Shell Commands
```bash
# Restart servicios
/etc/rc.restart_webgui
/etc/rc.d/unbound restart
pfctl -F all -f /tmp/rules.debug  # Reload firewall

# Ver estados
pfctl -s states
pfctl -s rules

# Network
ping -c 4 8.8.8.8
netstat -rn
ifconfig
```

## Comandos Clientes Linux

### Red
```bash
# Configuración
ip addr show
ip route show
cat /etc/resolv.conf

# Conectividad
ping -c 4 8.8.8.8
traceroute 8.8.8.8
curl -I http://10.0.0.1

# DNS
nslookup google.com
dig google.com

# Puertos
sudo netstat -tulpn
sudo ss -tulpn
```

### Servicios
```bash
# Apache
sudo systemctl status apache2
sudo systemctl restart apache2

# NetworkManager
sudo systemctl restart NetworkManager
```

## Comandos Clientes Windows

### Red
```cmd
# Configuración
ipconfig /all
route print

# Conectividad
ping 8.8.8.8
tracert 8.8.8.8
curl http://10.0.0.1

# DNS
nslookup google.com
ipconfig /flushdns

# DHCP
ipconfig /release
ipconfig /renew
```

### PowerShell
```powershell
# Network
Get-NetIPAddress
Get-NetRoute
Test-Connection -ComputerName 8.8.8.8
Resolve-DnsName google.com

# Servicios
Get-NetAdapter
Test-NetConnection -ComputerName 10.0.0.1 -Port 80
```

## URLs de Acceso

```
Firewall Externo:   https://10.0.0.253
Firewall Interno:   https://192.168.0.253
Servidor Web DMZ:   http://10.0.0.1

Credenciales pfSense por defecto:
Usuario: admin
Password: pfsense

Credenciales Mikrotik por defecto:
Usuario: admin
Password: (vacío)
```

## Pruebas Rápidas

### Test 1: Conectividad Básica
```bash
ping 192.168.0.1      # Gateway
ping 10.0.0.1         # Servidor DMZ
ping 8.8.8.8          # Internet
ping google.com       # DNS + Internet
```

### Test 2: Acceso Web
```bash
curl http://10.0.0.1           # DMZ
curl http://www.google.com     # Internet
```

### Test 3: Control Parental
```bash
nslookup pornhub.com   # Debe resolver a 192.168.0.253
curl http://pornhub.com # Debe mostrar bloqueo
```

### Test 4: Traceroute
```bash
traceroute 8.8.8.8
# Debe mostrar: Client → Router Interno → Router Externo → Internet
```

## Reglas de Firewall - Resumen

### Firewall Externo (pfSense)

**WAN:**
- ✅ Permitir HTTP/HTTPS → 10.0.0.1 (DMZ)
- ❌ Bloquear todo hacia 192.168.0.0/24

**LAN (DMZ):**
- ✅ Permitir todo hacia cualquier destino

### Firewall Interno (pfSense)

**LAN:**
- ✅ Permitir todo (ya filtrado)
- 🚫 Bloquear sitios +18 vía pfBlockerNG DNS

## Flujos de Tráfico

### Cliente Interno → Internet
```
Cliente (192.168.0.10)
  → Gateway Router Interno (192.168.0.1)
  → NAT en Router Interno
  → Router Externo (172.16.0.1)
  → NAT en Router Externo
  → Internet (vía 10.0.2.2)
```

### Cliente Interno → Servidor DMZ
```
Cliente (192.168.0.10)
  → Router Interno (192.168.0.1)
  → Router Externo (172.16.0.1)
  → DMZ (10.0.0.1)
```

### WAN → Servidor DMZ
```
WAN (10.0.2.x)
  → Router Externo (10.0.2.15)
  → Firewall Externo (verifica reglas)
  → DMZ (10.0.0.1)
```

### WAN → Cliente Interno (BLOQUEADO)
```
WAN (10.0.2.x)
  → Router Externo (10.0.2.15)
  → Firewall Externo (BLOQUEA - no hay regla)
  ✗ No llega a 192.168.0.0/24
```

## Archivos de Configuración

### Mikrotik
```
/system backup save name=backup
/export file=config
```
Archivos guardados en:
- `/configs/router_externo_config.rsc`
- `/configs/router_interno_config.rsc`

### pfSense
```
Diagnostics → Backup & Restore
Download config.xml
```

### Ubuntu Server
```
Netplan: /etc/netplan/*.yaml
Apache: /etc/apache2/
Web root: /var/www/html/
```

### Clientes
```
Windows: GUI o netsh
Ubuntu: /etc/netplan/
```

## Checklist Pre-Demostración

- [ ] Todas las VMs iniciadas
- [ ] Router Externo tiene conectividad a Internet
- [ ] Router Interno tiene rutas configuradas
- [ ] Servidor Web responde en puerto 80
- [ ] pfBlockerNG actualizado y activo
- [ ] Clientes tienen IPs configuradas
- [ ] DNS de clientes apunta a 192.168.0.253
- [ ] Snapshots de todas las VMs
- [ ] Scripts de prueba listos

## Troubleshooting Express

| Problema | Verificar | Comando |
|----------|-----------|---------|
| Sin Internet | Gateway y DNS | `ping 8.8.8.8` |
| Sin conectividad entre VMs | Cable conectado en VirtualBox | Configuración → Red |
| pfBlockerNG no bloquea | Listas actualizadas | Update en pfBlockerNG |
| HTTP no carga | Firewall rules | Ver logs en pfSense |
| DNS no resuelve | Servidor DNS | `nslookup google.com` |

## Atajos de Teclado VirtualBox

```
Host+F        - Pantalla completa
Host+C        - Modo escala
Host+L        - Normal
Host+Home     - Menú VirtualBox
Host+Q        - Cerrar VM
Host+R        - Reset VM
Host+H        - Snapshot

Host = Ctrl derecho (Windows/Linux) o Cmd izquierdo (Mac)
```

## Tiempo Estimado de Implementación

```
Instalación VMs:                2-3 horas
Configuración Routers:          1 hora
Configuración Firewalls:        1.5 horas
Configuración Servidor Web:     30 min
Configuración Clientes:         30 min
Pruebas y validación:           1 hora
Grabación video:                30-45 min
                                ──────────
TOTAL:                          7-8.5 horas
```

## Recursos del Sistema Recomendados

### Mínimo
- CPU: 4 cores
- RAM: 8 GB
- Disco: 50 GB libres

### Recomendado
- CPU: 6-8 cores
- RAM: 16 GB
- Disco: 100 GB libres
- SSD (opcional pero mejora performance)

## Enlaces Útiles

- Mikrotik Wiki: https://wiki.mikrotik.com
- pfSense Docs: https://docs.netgate.com
- pfBlockerNG: https://docs.netgate.com/pfsense/en/latest/packages/pfblocker.html
- VirtualBox Manual: https://www.virtualbox.org/manual

---

**Última actualización:** 2025-10-27

**Versión de documentación:** 1.0
