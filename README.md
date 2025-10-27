# Topología de Red con Seguridad y Filtrado

## Descripción General

Esta topología implementa una red empresarial segura con tres zonas:
- **WAN**: Conexión a Internet
- **DMZ**: Zona desmilitarizada con servidor web accesible públicamente
- **LAN Interna**: Red interna con estaciones de trabajo (Windows y Ubuntu)

## Arquitectura

```
WAN (Internet)
      |
[Router Externo - Mikrotik/pfSense] (3 interfaces)
      |
   Firewall 1 (pfSense) - Filtrado principal
      |
      +------- DMZ (10.0.0.0/24) - Servidor Web
      |
[Router Interno - Mikrotik] (2 interfaces)
      |
   Firewall 2 (pfSense) - Control Parental
      |
   LAN Interna (192.168.0.0/24) - Windows + Ubuntu
```

## Direccionamiento IP

### Red WAN (Simulated Internet)
- **Red**: 203.0.113.0/24 (Red pública simulada)
- **Router Externo WAN**: 203.0.113.1

### Red DMZ
- **Red**: 10.0.0.0/24
- **Gateway (Router Externo)**: 10.0.0.254
- **Servidor Web**: 10.0.0.1

### Red Tránsito (Entre routers)
- **Red**: 172.16.0.0/30
- **Router Externo**: 172.16.0.1
- **Router Interno**: 172.16.0.2

### Red LAN Interna
- **Red**: 192.168.0.0/24
- **Gateway (Router Interno)**: 192.168.0.1
- **Windows**: 192.168.0.10
- **Ubuntu**: 192.168.0.11

## Componentes Necesarios

### Máquinas Virtuales en VirtualBox

1. **Router Externo** (Mikrotik CHR o pfSense)
   - 3 interfaces de red
   - vCPU: 1
   - RAM: 512 MB

2. **Firewall Externo** (pfSense)
   - 2 interfaces de red
   - vCPU: 1
   - RAM: 1 GB

3. **Servidor Web** (Ubuntu Server o Debian)
   - 1 interfaz de red
   - vCPU: 1
   - RAM: 512 MB

4. **Router Interno** (Mikrotik CHR)
   - 2 interfaces de red
   - vCPU: 1
   - RAM: 512 MB

5. **Firewall Interno** (pfSense)
   - 2 interfaces de red
   - vCPU: 1
   - RAM: 1 GB

6. **Cliente Windows** (Windows 10/11)
   - 1 interfaz de red
   - vCPU: 2
   - RAM: 2 GB

7. **Cliente Ubuntu** (Ubuntu Desktop)
   - 1 interfaz de red
   - vCPU: 2
   - RAM: 2 GB

## Reglas de Seguridad

### Firewall Externo (Primer filtro)
1. **Bloquear** todas las conexiones desde WAN hacia LAN Interna
2. **Permitir** todas las conexiones desde WAN hacia DMZ
3. **Permitir** todas las conexiones desde LAN Interna hacia WAN
4. **Permitir** todas las conexiones desde LAN Interna hacia DMZ
5. **Denegar** todo lo demás por defecto

### Firewall Interno (Control Parental)
1. **Bloquear** sitios web con contenido +18
2. **Bloquear** categorías de contenido para adultos vía DNS/filtrado web
3. **Permitir** resto del tráfico (ya filtrado por Firewall 1)

## Pruebas a Demostrar

1. ✅ Desde WAN acceder al servidor web en DMZ
2. ✅ Desde WAN NO poder acceder a Windows/Ubuntu en LAN
3. ✅ Desde Windows/Ubuntu acceder a Internet (WAN)
4. ✅ Desde Windows/Ubuntu acceder al servidor web en DMZ
5. ✅ Desde Windows/Ubuntu intentar acceder a sitios +18 y verificar bloqueo

## Archivos de Configuración

- `docs/01_instalacion_virtualbox.md` - Guía de instalación de VMs
- `docs/02_configuracion_router_externo.md` - Configuración Router Externo
- `docs/03_configuracion_firewall_externo.md` - Configuración Firewall Externo
- `docs/04_configuracion_servidor_web.md` - Configuración Servidor Web
- `docs/05_configuracion_router_interno.md` - Configuración Router Interno
- `docs/06_configuracion_firewall_interno.md` - Configuración Firewall Interno
- `docs/07_configuracion_clientes.md` - Configuración Windows y Ubuntu
- `docs/08_pruebas_validacion.md` - Guía de pruebas y validación

## Orden de Implementación

1. Instalar todas las VMs en VirtualBox
2. Configurar redes virtuales (NAT, Internal Networks)
3. Configurar Router Externo
4. Configurar Firewall Externo
5. Configurar Servidor Web en DMZ
6. Configurar Router Interno
7. Configurar Firewall Interno con Control Parental
8. Configurar clientes Windows y Ubuntu
9. Realizar pruebas de conectividad y seguridad
10. Grabar video demostración
