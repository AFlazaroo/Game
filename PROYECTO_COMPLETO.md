# 🌐 Topología de Red con Seguridad y Filtrado - Proyecto Completo

## 📋 Resumen Ejecutivo

Este proyecto implementa una infraestructura de red empresarial completa con tres zonas de seguridad (WAN, DMZ, LAN Interna) utilizando tecnologías de virtualización y equipos de red profesionales.

### Tecnologías Utilizadas

- **Virtualización:** VirtualBox 7.x
- **Routers:** Mikrotik RouterOS (CHR)
- **Firewalls:** pfSense (FreeBSD)
- **Servidor Web:** Apache en Ubuntu Server 22.04
- **Clientes:** Windows 10/11 y Ubuntu Desktop 22.04

## 🎯 Objetivos Cumplidos

✅ **1. Topología Multi-Capa**
- Router Externo con 3 interfaces (WAN, DMZ, Transit)
- Router Interno con 2 interfaces (Transit, LAN)
- Dos capas de firewall (Externo e Interno)

✅ **2. Segmentación de Red**
- WAN: Conexión a Internet (simulada con NAT de VirtualBox)
- DMZ: Zona para servicios públicos (10.0.0.0/24)
- LAN Interna: Red privada protegida (192.168.0.0/24)

✅ **3. Políticas de Acceso**
- DMZ accesible desde WAN ✓
- DMZ accesible desde LAN Interna ✓
- LAN Interna con acceso a Internet ✓
- WAN sin acceso a LAN Interna ✓

✅ **4. Control Parental**
- Bloqueo de sitios web +18
- Filtrado DNS con pfBlockerNG
- Página de bloqueo personalizada
- Logs y reportes de actividad

✅ **5. Servicios Funcionales**
- Servidor web en DMZ con página de demostración
- NAT para salida a Internet
- DNS caching y forwarding
- DHCP para clientes internos

## 📁 Estructura del Proyecto

```
/workspace/
├── README.md                           # Introducción y arquitectura general
├── PROYECTO_COMPLETO.md               # Este archivo - Resumen ejecutivo
│
├── docs/                              # Documentación paso a paso
│   ├── 01_instalacion_virtualbox.md   # Instalación de VMs
│   ├── 02_configuracion_router_externo.md
│   ├── 03_configuracion_firewall_externo.md
│   ├── 04_configuracion_servidor_web.md
│   ├── 05_configuracion_router_interno.md
│   ├── 06_configuracion_firewall_interno.md
│   ├── 07_configuracion_clientes.md
│   ├── 08_pruebas_validacion.md       # Guía para video demostración
│   ├── 09_troubleshooting.md          # Solución de problemas
│   └── 10_referencia_rapida.md        # Cheat sheet
│
├── configs/                           # Archivos de configuración
│   ├── router_externo_config.rsc      # Config Mikrotik Router Externo
│   └── router_interno_config.rsc      # Config Mikrotik Router Interno
│
└── scripts/                           # Scripts de pruebas
    ├── validate_topology.sh           # Script validación Linux
    └── test_network.ps1               # Script validación Windows
```

## 🏗️ Arquitectura de la Red

### Diagrama de Alto Nivel

```
                        ☁️  INTERNET (WAN)
                              |
                    [Router Externo - Mikrotik]
                     /         |         \
                   DMZ      Transit    (WAN)
                    |          |
         [Servidor Web]  [Router Interno]
           10.0.0.1           |
                         [Firewall]
                         (Control
                         Parental)
                              |
                        LAN INTERNA
                       /           \
              [Windows]           [Ubuntu]
             192.168.0.10       192.168.0.11
```

### Direccionamiento IP Detallado

| Zona | Red | Dispositivos | Gateway |
|------|-----|-------------|---------|
| WAN (Simulada) | 10.0.2.0/24 | Router Externo ether1 | 10.0.2.2 |
| DMZ | 10.0.0.0/24 | Servidor Web, Firewall Ext | 10.0.0.254 |
| Transit | 172.16.0.0/30 | Router Ext, Router Int | - |
| LAN Interna | 192.168.0.0/24 | Clientes, Firewall Int | 192.168.0.1 |

## 🔧 Componentes del Sistema

### 1. Router Externo (Mikrotik)
**Función:** Gateway principal, enrutamiento WAN/DMZ/Transit

**Interfaces:**
- ether1: WAN (DHCP desde VirtualBox)
- ether2: DMZ (10.0.0.254/24)
- ether3: Transit (172.16.0.1/30)

**Características:**
- NAT para salida a Internet
- Enrutamiento entre todas las redes
- Firewall básico

### 2. Firewall Externo (pfSense)
**Función:** Primera capa de seguridad

**Políticas:**
- ✅ Permitir WAN → DMZ (puertos 80, 443)
- ❌ Bloquear WAN → LAN Interna
- ✅ Permitir LAN Interna → DMZ
- ✅ Permitir LAN Interna → Internet

### 3. Servidor Web (Ubuntu + Apache)
**Función:** Servicio público en DMZ

**Configuración:**
- IP: 10.0.0.1/24
- Servicios: Apache2 (HTTP/HTTPS)
- Página web de demostración
- Accesible desde WAN e Interna

### 4. Router Interno (Mikrotik)
**Función:** Gateway de la red interna

**Interfaces:**
- ether1: Transit (172.16.0.2/30)
- ether2: LAN Interna (192.168.0.1/24)

**Características:**
- NAT para LAN
- DHCP Server
- DNS Forwarding

### 5. Firewall Interno (pfSense + pfBlockerNG)
**Función:** Control Parental y filtrado de contenido

**Características:**
- Bloqueo de sitios +18
- Filtrado DNS con listas negras
- Página de bloqueo personalizada
- Logs y reportes

### 6. Clientes (Windows y Ubuntu)
**Función:** Estaciones de trabajo para pruebas

**Configuración:**
- IPs estáticas: 192.168.0.10 y 192.168.0.11
- Gateway: 192.168.0.1
- DNS: 192.168.0.253 (Firewall con control parental)

## 🔐 Seguridad Implementada

### Capas de Seguridad

1. **Segmentación de Red**
   - Separación física de WAN, DMZ y LAN
   - Aislamiento mediante VLANs virtuales

2. **Firewall Perimetral (Externo)**
   - Control de acceso WAN → DMZ
   - Bloqueo total WAN → LAN
   - Stateful packet inspection

3. **Firewall de Aplicación (Interno)**
   - Control parental
   - Filtrado de contenido
   - Prevención de acceso a sitios maliciosos

4. **NAT y Masquerading**
   - Oculta direcciones internas
   - Protección adicional

### Reglas de Firewall Clave

**Firewall Externo:**
```
WAN → DMZ:         PERMITIR (HTTP/HTTPS)
WAN → LAN:         DENEGAR
LAN → DMZ:         PERMITIR
LAN → Internet:    PERMITIR
```

**Firewall Interno:**
```
LAN → Sitios +18:  DENEGAR (pfBlockerNG)
LAN → Resto:       PERMITIR
```

## 📊 Pruebas y Validación

### Pruebas Requeridas

#### 1. Acceso a DMZ desde WAN
```bash
# Desde Router Externo (simula WAN)
/tool fetch url=http://10.0.0.1
```
**✅ Resultado esperado:** 200 OK, página web descargada

#### 2. Acceso a DMZ desde LAN Interna
```bash
# Desde cliente Windows o Ubuntu
curl http://10.0.0.1
```
**✅ Resultado esperado:** Página web visible

#### 3. Acceso a Internet desde LAN
```bash
ping 8.8.8.8
curl http://www.google.com
```
**✅ Resultado esperado:** Conectividad exitosa

#### 4. WAN Bloqueada hacia LAN
```bash
# Desde Router Externo
/ping 192.168.0.10 count=10
```
**✅ Resultado esperado:** Timeout (bloqueado)

#### 5. Control Parental
```bash
# Desde cliente
nslookup pornhub.com
curl http://pornhub.com
```
**✅ Resultado esperado:** Bloqueado, página de advertencia

### Scripts de Validación Automática

**Linux (Ubuntu Cliente):**
```bash
cd /workspace/scripts
chmod +x validate_topology.sh
./validate_topology.sh
```

**Windows (PowerShell):**
```powershell
cd \workspace\scripts
powershell -ExecutionPolicy Bypass -File test_network.ps1
```

## 🎥 Guía para Video Demostración

### Estructura del Video (15-20 minutos)

1. **Introducción** (2 min)
   - Presentación personal
   - Descripción del proyecto
   - Objetivos a demostrar

2. **Mostrar Topología** (3 min)
   - VirtualBox: todas las VMs
   - Redes configuradas
   - Diagrama explicativo

3. **Demostración de Conectividad** (8 min)
   - DMZ accesible desde WAN ✓
   - DMZ accesible desde LAN ✓
   - LAN accede a Internet ✓
   - WAN NO accede a LAN ✓

4. **Demostración Control Parental** (4 min)
   - Test DNS de sitios bloqueados
   - Intentar acceder en navegador
   - Mostrar página de bloqueo
   - Ver logs en pfBlockerNG

5. **Conclusión** (2 min)
   - Resumen de objetivos cumplidos
   - Comentarios finales

### Herramientas Recomendadas

- **Grabación:** OBS Studio (gratuito)
- **Edición:** DaVinci Resolve (gratuito) o Shotcut
- **Formato:** MP4 (H.264), 1080p, 30fps

## 📈 Tiempo de Implementación

| Fase | Tiempo Estimado |
|------|----------------|
| Instalación de VMs | 2-3 horas |
| Configuración Routers | 1 hora |
| Configuración Firewalls | 1.5 horas |
| Configuración Servidor Web | 30 minutos |
| Configuración Clientes | 30 minutos |
| Pruebas y Ajustes | 1 hora |
| Grabación Video | 30-45 minutos |
| **TOTAL** | **7-8.5 horas** |

## 💻 Requisitos del Sistema

### Mínimo
- **CPU:** 4 cores (Intel Core i5 o equivalente)
- **RAM:** 8 GB
- **Disco:** 50 GB libres
- **OS:** Windows 10/11, Linux, macOS

### Recomendado
- **CPU:** 6-8 cores (Intel Core i7 o equivalente)
- **RAM:** 16 GB
- **Disco:** 100 GB libres (SSD preferible)
- **Virtualización:** Intel VT-x / AMD-V habilitado en BIOS

## 📝 Notas Importantes

### Consideraciones de Rendimiento

1. **No ejecutar todas las VMs simultáneamente** si tienes RAM limitado
2. **Crear snapshots** antes de cambios importantes
3. **Pausar VMs** que no estés usando activamente
4. **Cerrar aplicaciones** innecesarias durante la demostración

### Troubleshooting Común

- **VM no inicia:** Verificar virtualización habilitada en BIOS
- **Sin conectividad:** Verificar "Cable conectado" en VirtualBox
- **pfBlockerNG no bloquea:** Actualizar listas y limpiar caché DNS
- **DNS Over HTTPS:** Deshabilitar en navegadores

Ver `docs/09_troubleshooting.md` para más detalles.

## 🔗 Enlaces Útiles

### Documentación Oficial
- [Mikrotik Wiki](https://wiki.mikrotik.com/)
- [pfSense Documentation](https://docs.netgate.com/pfsense/)
- [pfBlockerNG Guide](https://docs.netgate.com/pfsense/en/latest/packages/pfblocker.html)
- [VirtualBox Manual](https://www.virtualbox.org/manual/)

### Descargas
- [Mikrotik CHR](https://mikrotik.com/download)
- [pfSense](https://www.pfsense.org/download/)
- [Ubuntu Server](https://ubuntu.com/download/server)
- [Ubuntu Desktop](https://ubuntu.com/download/desktop)

### Comunidad
- [Reddit r/mikrotik](https://reddit.com/r/mikrotik)
- [Reddit r/PFSENSE](https://reddit.com/r/PFSENSE)
- [Mikrotik Forum](https://forum.mikrotik.com/)
- [pfSense Forum](https://forum.netgate.com/)

## 🎓 Aprendizajes Clave

### Conceptos de Red
- Segmentación de redes
- Enrutamiento estático
- NAT y PAT
- Firewalls y ACLs

### Tecnologías Implementadas
- Virtualización con VirtualBox
- RouterOS (Mikrotik)
- pfSense / FreeBSD
- Linux server administration
- DNS filtering

### Buenas Prácticas
- Defensa en profundidad (múltiples capas de seguridad)
- Principio de menor privilegio
- Separación de funciones
- Documentación exhaustiva

## 🚀 Mejoras Futuras (Opcional)

### Corto Plazo
- [ ] Implementar VLANs reales
- [ ] Configurar VPN para acceso remoto
- [ ] Implementar IDS/IPS (Suricata)
- [ ] Añadir servidor de logs centralizado (Syslog)

### Largo Plazo
- [ ] Alta disponibilidad (redundancia de routers)
- [ ] Load balancing para múltiples WAN
- [ ] Implementar autenticación 802.1X
- [ ] Migrar a hardware físico

## 📞 Información del Proyecto

**Autor:** [Tu Nombre]
**Fecha:** 27 de Octubre de 2025
**Institución:** [Tu Universidad/Instituto]
**Materia:** [Nombre de la Materia]
**Profesor:** [Nombre del Profesor]

## 📄 Licencia

Este proyecto es material educativo. Siéntete libre de usar, modificar y distribuir con fines académicos.

---

## ✅ Checklist Final

Antes de entregar el proyecto:

### Técnico
- [ ] Todas las VMs funcionan correctamente
- [ ] Todas las pruebas pasan (scripts de validación)
- [ ] Snapshots creados de configuración funcionando
- [ ] Documentación completa y actualizada

### Video
- [ ] Video grabado en buena calidad (1080p min)
- [ ] Audio claro y sin ruidos
- [ ] Todas las pruebas demostradas
- [ ] Duración apropiada (10-20 min)
- [ ] Video subido y accesible

### Entrega
- [ ] Link del video compartido
- [ ] Documentación empaquetada
- [ ] Configuraciones exportadas
- [ ] Listo para presentar

---

## 🎉 ¡Éxito con tu Proyecto!

Has completado una implementación profesional de una infraestructura de red con múltiples capas de seguridad. Este proyecto demuestra comprensión de:

- Arquitectura de redes empresariales
- Seguridad perimetral y de aplicación
- Virtualización y laboratorios de red
- Troubleshooting y documentación técnica

**¡Mucha suerte con tu demostración!** 🚀

---

**Documentación generada:** 2025-10-27
**Versión:** 1.0
**Estado:** ✅ Completo y listo para implementación
