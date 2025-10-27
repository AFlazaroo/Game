# Guía de Troubleshooting - Solución de Problemas Comunes

## Índice de Problemas

1. [Problemas de VirtualBox](#problemas-de-virtualbox)
2. [Problemas de Conectividad](#problemas-de-conectividad)
3. [Problemas con Routers Mikrotik](#problemas-con-routers-mikrotik)
4. [Problemas con pfSense](#problemas-con-pfsense)
5. [Problemas con Control Parental](#problemas-con-control-parental)
6. [Problemas con Clientes](#problemas-con-clientes)
7. [Problemas durante la Demostración](#problemas-durante-la-demostracion)

---

## Problemas de VirtualBox

### VM no inicia o se congela

**Síntomas:**
- La VM se queda en pantalla negra
- Error: "VT-x is not available"
- La VM es extremadamente lenta

**Soluciones:**

1. **Habilitar virtualización en BIOS**
   ```
   - Reiniciar PC y entrar a BIOS (F2, F10, Del según fabricante)
   - Buscar: Intel VT-x o AMD-V
   - Habilitar y guardar
   ```

2. **Deshabilitar Hyper-V en Windows**
   ```cmd
   # PowerShell como Administrador
   Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All
   bcdedit /set hypervisorlaunchtype off
   # Reiniciar
   ```

3. **Reducir recursos asignados**
   ```
   - Reducir RAM asignada (mínimo recomendado por VM)
   - Reducir vCPUs a 1
   ```

### Adaptadores de red no funcionan

**Síntomas:**
- Interfaz muestra "Cable desconectado"
- No hay conectividad entre VMs

**Soluciones:**

1. **Verificar cable conectado**
   ```
   - VM apagada → Configuración → Red
   - Marcar "Cable conectado" en cada adaptador
   ```

2. **Recrear redes internas**
   ```
   - Archivo → Herramientas → Administrador de red
   - Eliminar y recrear redes internas
   - Verificar nombres (case-sensitive)
   ```

3. **Cambiar tipo de adaptador**
   ```
   - Probar con diferentes adaptadores:
     - Intel PRO/1000 MT Desktop
     - Paravirtualized Network (virtio-net)
   ```

### No puedo ver VMs en red interna

**Síntomas:**
- Las VMs no se ven entre sí
- Ping no funciona entre VMs en misma red

**Soluciones:**

1. **Verificar nombres de red exactos**
   ```
   - Revisar que todas las VMs usan el mismo nombre
   - "DMZ_Network" ≠ "dmz_network"
   ```

2. **Verificar modo Promiscuo**
   ```
   - Configuración → Red → Avanzado
   - Modo promiscuo: "Permitir todo"
   ```

---

## Problemas de Conectividad

### No hay conectividad a Internet

**Diagnóstico paso a paso:**

1. **Verificar desde Router Externo**
   ```bash
   # En Mikrotik Router Externo
   /ping 8.8.8.8
   ```
   
   **Si falla:**
   ```bash
   # Verificar DHCP en ether1
   /ip dhcp-client print
   # Debe mostrar "bound" status
   
   # Forzar renovación
   /ip dhcp-client renew [find interface=ether1]
   ```

2. **Verificar rutas**
   ```bash
   /ip route print
   # Debe haber ruta default vía 10.0.2.2
   ```

3. **Verificar NAT**
   ```bash
   /ip firewall nat print stats
   # Debe tener bytes en la regla de masquerade
   ```

### Ping funciona pero HTTP no

**Síntomas:**
- `ping google.com` funciona
- Navegador no carga páginas

**Soluciones:**

1. **Verificar DNS**
   ```bash
   # Linux
   nslookup google.com
   dig google.com
   
   # Windows
   nslookup google.com
   ```

2. **Verificar reglas de firewall**
   - Puede que el firewall bloquee puerto 80/443
   - Revisar reglas en pfSense

3. **Verificar MTU**
   ```bash
   # Reducir MTU si hay problemas con NAT
   ip link set dev eth0 mtu 1400
   ```

### Conexión intermitente o lenta

**Soluciones:**

1. **Verificar recursos de VirtualBox**
   - Aumentar RAM de las VMs
   - No sobresuscribir CPU del host

2. **Deshabilitar offloading en VirtualBox**
   ```bash
   VBoxManage modifyvm "nombre_vm" --nictype1 82540EM
   ```

3. **Verificar duplicación de IPs**
   ```bash
   # Desde cada VM, verificar que la IP sea única
   ip addr show
   ```

---

## Problemas con Routers Mikrotik

### No puedo acceder al router

**Soluciones:**

1. **Reset de contraseña**
   ```
   - Apagar VM
   - Iniciar y presionar cualquier tecla durante el boot
   - Elegir opción "r" para reset
   ```

2. **Acceso por MAC (Winbox)**
   - Descargar Winbox
   - Buscar por MAC address en lugar de IP
   - Los routers Mikrotik responden aunque no tengan IP

### Configuración se borra al reiniciar

**Problema:** RouterOS no guardó los cambios

**Solución:**
```bash
# Mikrotik guarda automáticamente, pero puedes forzar:
/system backup save name=backup
/export file=config

# Verificar que se guardó
/file print
```

### Interfaces no reciben tráfico

**Diagnóstico:**

```bash
# Ver estadísticas de interfaces
/interface print stats

# Monitorear tráfico en tiempo real
/interface monitor-traffic ether1,ether2,ether3

# Ver errores
/interface ethernet print detail
```

**Si hay errores:**
```bash
# Resetear interface
/interface disable ether1
/interface enable ether1
```

### NAT no funciona

**Diagnóstico:**

```bash
# Ver reglas NAT con estadísticas
/ip firewall nat print stats

# Ver conexiones activas
/ip firewall connection print

# Verificar que sale por interfaz correcta
/ip firewall nat print detail
```

**Corrección:**
```bash
# Verificar out-interface es la correcta
/ip firewall nat set 0 out-interface=ether1
```

---

## Problemas con pfSense

### No puedo acceder a la interfaz web

**Soluciones:**

1. **Verificar IP desde consola**
   ```
   Opción 2: Set interface IP addresses
   Mostrar configuración actual
   ```

2. **Deshabilitar HTTPS temporalmente**
   ```
   Opción 8: Shell
   pfSsh.php playback enableallowallwan
   # Permite acceso desde cualquier interfaz temporalmente
   ```

3. **Resetear a defaults**
   ```
   Opción 4: Reset to factory defaults
   ```

### Reglas de firewall no funcionan

**Diagnóstico:**

1. **Verificar orden de reglas**
   - Las reglas se evalúan de arriba hacia abajo
   - Primera regla que coincide se aplica
   - Mover reglas importantes arriba

2. **Ver logs en tiempo real**
   ```
   Status → System Logs → Firewall
   Marcar "Enable" en todas las reglas para ver tráfico
   ```

3. **Verificar estados**
   ```
   Diagnostics → States → Show States
   Limpiar estados: Reset States
   ```

**Soluciones:**

1. **Aplicar cambios**
   - Siempre hacer click en "Apply Changes" después de editar reglas

2. **Deshabilitar reglas conflictivas**
   - Temporalmente deshabilitar todas las reglas
   - Habilitar una por una para encontrar conflicto

3. **Verificar aliases**
   ```
   Firewall → Aliases
   Verificar que los aliases tienen IPs correctas
   ```

### NAT/Port Forward no funciona

**Verificación:**

```
1. Firewall → NAT → Port Forward
   - Verificar "Redirect target IP" es correcta
   - Verificar "Interface" es la correcta

2. Firewall → Rules → WAN
   - Debe haber regla automática generada
   - O crear regla manual permitiendo el tráfico

3. Status → System Logs → Firewall
   - Ver si está bloqueando el tráfico
```

### pfSense muy lento

**Soluciones:**

1. **Aumentar recursos**
   ```
   RAM: Mínimo 1GB, recomendado 2GB
   CPU: Mínimo 1 vCPU
   ```

2. **Deshabilitar paquetes innecesarios**
   ```
   System → Package Manager
   Desinstalar paquetes que no usas
   ```

3. **Limpiar logs viejos**
   ```
   Status → System Logs → Settings
   Reducir tamaño de logs
   ```

---

## Problemas con Control Parental

### pfBlockerNG no bloquea sitios

**Diagnóstico:**

1. **Verificar pfBlockerNG está corriendo**
   ```
   Status → pfBlockerNG
   Debe mostrar "Running"
   ```

2. **Verificar listas están actualizadas**
   ```
   Firewall → pfBlockerNG → Update
   Click "Update" y esperar
   ```

3. **Verificar modo DNSBL**
   ```
   Firewall → pfBlockerNG → DNSBL → DNSBL Settings
   Modo debe ser: "Unbound Python mode"
   ```

**Soluciones:**

1. **Forzar actualización**
   ```
   Firewall → pfBlockerNG → Update
   Click "Reload" después de Update
   ```

2. **Reiniciar servicios**
   ```
   Status → Services
   Reiniciar: unbound, pfblockerng
   ```

3. **Verificar Unbound está activo**
   ```
   Services → DNS Resolver
   Enable debe estar marcado
   ```

### Clientes saltan el filtro DNS

**Problema:** Los clientes usan DNS externos (8.8.8.8) en lugar del firewall

**Soluciones:**

1. **Forzar DNS con NAT**
   ```
   Firewall → NAT → Port Forward
   
   Crear regla:
   Interface: LAN
   Protocol: TCP/UDP
   Destination: Any
   Dest Port: 53
   Redirect IP: 127.0.0.1 (localhost del firewall)
   Redirect Port: 53
   ```

2. **Bloquear DNS externo**
   ```
   Firewall → Rules → LAN
   
   Crear regla ANTES de "allow all":
   Action: Block
   Protocol: TCP/UDP
   Source: LAN net
   Destination: Any
   Dest Port: 53
   
   EXCEPTO crear otra regla ANTES permitiendo desde firewall:
   Action: Pass
   Protocol: TCP/UDP
   Source: This Firewall
   Destination: Any
   Dest Port: 53
   ```

### Navegadores usan DNS Over HTTPS (DoH)

**Problema:** Firefox y Chrome pueden usar DoH y saltarse DNS local

**Soluciones:**

**Firefox:**
```
1. Ir a about:config
2. Buscar: network.trr.mode
3. Cambiar a: 5 (deshabilitado)
```

**Chrome/Edge:**
```
1. Configuración → Privacidad y seguridad
2. Seguridad → Avanzado
3. Desactivar "Usar DNS seguro"
```

**Alternativa:** Bloquear DoH a nivel firewall
```
Firewall → Rules → LAN

Bloquear:
- 1.1.1.1 (Cloudflare DoH)
- 8.8.8.8:443 (Google DoH)
- 9.9.9.9 (Quad9 DoH)
```

### Sitios HTTPS no se bloquean

**Explicación:** pfBlockerNG bloquea a nivel DNS, no inspecciona HTTPS

**Esto es normal:** El bloqueo DNS funciona así:
1. Cliente pide IP de "sitio-bloqueado.com"
2. pfBlockerNG responde con IP del firewall
3. Cliente intenta conectar a IP del firewall
4. Firewall muestra página de bloqueo

**Para HTTPS:** Funciona igual, pero el navegador mostrará advertencia de certificado.

---

## Problemas con Clientes

### Cliente Windows no obtiene IP

**Soluciones:**

1. **Verificar DHCP en Router Interno**
   ```bash
   /ip dhcp-server print
   /ip dhcp-server lease print
   ```

2. **Configurar IP manual**
   ```
   Panel de Control → Red → Adaptador
   IP: 192.168.0.10
   Máscara: 255.255.255.0
   Gateway: 192.168.0.1
   DNS: 192.168.0.253
   ```

3. **Renovar DHCP**
   ```cmd
   ipconfig /release
   ipconfig /renew
   ```

### Cliente Ubuntu no tiene conectividad

**Diagnóstico:**

```bash
# Verificar interfaz está up
ip link show

# Verificar IP
ip addr show

# Verificar gateway
ip route show

# Verificar DNS
cat /etc/resolv.conf
```

**Soluciones:**

1. **Reiniciar NetworkManager**
   ```bash
   sudo systemctl restart NetworkManager
   ```

2. **Reconfigurar Netplan**
   ```bash
   sudo nano /etc/netplan/01-netcfg.yaml
   sudo netplan apply
   ```

3. **Deshabilitar cloud-init**
   ```bash
   sudo touch /etc/cloud/cloud-init.disabled
   ```

### No puedo acceder al servidor web en DMZ

**Desde clientes:**

```bash
# Verificar conectividad
ping 10.0.0.1

# Verificar puerto abierto
telnet 10.0.0.1 80
# o
nc -zv 10.0.0.1 80
```

**Si ping funciona pero HTTP no:**
1. Verificar Apache está corriendo en servidor DMZ
2. Verificar reglas de firewall permiten puerto 80
3. Verificar UFW en servidor DMZ permite puerto 80

---

## Problemas durante la Demostración

### Una VM crashea durante la demo

**Prevención:**
- Crear snapshots de TODAS las VMs funcionando antes de grabar
- Probar todo el escenario completo al menos 2 veces

**Durante la demo:**
1. Pausar grabación
2. Restaurar snapshot de la VM
3. Esperar a que inicie
4. Continuar grabación

### Conectividad se pierde durante la demo

**Solución rápida:**

```bash
# En Router Externo
/ping 8.8.8.8
# Si falla:
/ip dhcp-client renew [find interface=ether1]

# En Router Interno
/ping 172.16.0.1
# Verificar rutas
/ip route print
```

### Control parental no bloquea durante la demo

**Solución rápida:**

1. **Limpiar caché DNS en clientes**
   ```cmd
   # Windows
   ipconfig /flushdns
   ```
   
   ```bash
   # Linux
   sudo systemd-resolve --flush-caches
   ```

2. **Forzar uso de DNS del firewall**
   ```cmd
   # Windows
   nslookup pornhub.com 192.168.0.253
   ```
   
   Debe responder con IP del firewall.

3. **Plan B:** Mostrar logs de pfBlockerNG
   ```
   Firewall → pfBlockerNG → Reports
   Mostrar que el dominio está en lista negra
   ```

### Host se queda sin recursos

**Prevención:**
- Cerrar todas las aplicaciones innecesarias antes de grabar
- Dejar al menos 4GB RAM libre para el host
- No ejecutar otras VMs

**Durante la demo:**
- Pausar grabación
- Cerrar aplicaciones pesadas
- Reducir calidad de grabación si es necesario

---

## Comandos Útiles de Diagnóstico

### Mikrotik RouterOS

```bash
# Verificar conectividad
/ping 8.8.8.8
/tool traceroute 8.8.8.8

# Ver interfaces
/interface print stats
/interface monitor-traffic ether1

# Ver rutas
/ip route print
/ip route check 8.8.8.8

# Ver firewall
/ip firewall filter print stats
/ip firewall nat print stats
/ip firewall connection print

# Ver logs
/log print
/log print where topics~"error"

# Ver recursos
/system resource print

# Test DNS
/tool resolve google.com
```

### pfSense

```bash
# Shell (Opción 8 en menú)
# Ping
ping -c 4 8.8.8.8

# Verificar interfaces
ifconfig

# Verificar rutas
netstat -rn

# Ver estados de firewall
pfctl -s states

# Ver reglas activas
pfctl -sr

# Restart servicios
/etc/rc.restart_webgui
/etc/rc.d/unbound restart
```

### Linux (Ubuntu)

```bash
# Conectividad
ping -c 4 8.8.8.8
traceroute 8.8.8.8

# Interfaces
ip addr show
ip link show

# Rutas
ip route show
ip route get 8.8.8.8

# DNS
nslookup google.com
dig google.com
cat /etc/resolv.conf

# Puertos
sudo netstat -tulpn
sudo ss -tulpn

# Firewall
sudo ufw status
sudo iptables -L -n

# Servicios
sudo systemctl status apache2
sudo systemctl status networking
```

### Windows

```cmd
# Conectividad
ping 8.8.8.8
tracert 8.8.8.8

# Interfaces
ipconfig /all

# Rutas
route print

# DNS
nslookup google.com
ipconfig /displaydns

# Renovar DHCP
ipconfig /release
ipconfig /renew
ipconfig /flushdns

# Puertos abiertos
netstat -ano

# Test HTTP
curl http://10.0.0.1
```

---

## Recursos Adicionales

### Documentación Oficial

- **Mikrotik:** https://wiki.mikrotik.com/
- **pfSense:** https://docs.netgate.com/pfsense/
- **VirtualBox:** https://www.virtualbox.org/manual/

### Foros y Comunidad

- Mikrotik Forum: https://forum.mikrotik.com/
- pfSense Forum: https://forum.netgate.com/
- Reddit: r/mikrotik, r/PFSENSE, r/networking

### Herramientas de Diagnóstico

- Wireshark (captura de paquetes)
- Nmap (escaneo de puertos)
- MTR (traceroute mejorado)
- tcpdump (línea de comandos)

---

## Contacto y Ayuda

Si ninguna de estas soluciones funciona:

1. **Revisar logs:** Siempre revisar logs de sistema
2. **Buscar error específico:** Googlear el mensaje de error exacto
3. **Preguntar en foros:** Con detalles específicos y logs
4. **Recrear desde cero:** A veces es más rápido empezar de nuevo

**Recuerda:** Siempre hacer snapshots antes de cambios importantes.
