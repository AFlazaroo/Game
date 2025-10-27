# Configuración de Clientes Windows y Ubuntu

## Objetivo

Configurar los clientes en la red interna para:
- Tener conectividad a Internet vía los routers y firewalls
- Poder acceder al servidor web en DMZ
- Estar protegidos por el control parental
- Demostrar el funcionamiento de la topología

## Cliente Windows

### Especificaciones

```
Sistema Operativo: Windows 10/11
IP Address: 192.168.0.10/24
Gateway: 192.168.0.1 (Router Interno)
DNS: 192.168.0.253 (Firewall Parental) o 8.8.8.8
Nombre: WIN-CLIENT
```

### Instalación del Sistema Operativo

1. Crear VM en VirtualBox con configuración recomendada
2. Conectar Adaptador 1 a "Internal_LAN"
3. Montar ISO de Windows 10/11
4. Seguir instalación estándar de Windows
5. Crear usuario y password

### Configuración de Red

#### Método 1: Configuración Manual (Recomendado para demostración)

1. **Abrir Configuración de Red**
   - Click derecho en icono de red → "Abrir configuración de red e Internet"
   - O: Panel de Control → Redes e Internet → Centro de redes y recursos compartidos

2. **Cambiar configuración del adaptador**
   - Click en "Cambiar opciones del adaptador"
   - Click derecho en "Ethernet" → Propiedades

3. **Configurar IPv4**
   - Seleccionar "Protocolo de Internet versión 4 (TCP/IPv4)"
   - Click en "Propiedades"
   - Seleccionar "Usar la siguiente dirección IP"

   ```
   Dirección IP: 192.168.0.10
   Máscara de subred: 255.255.255.0
   Puerta de enlace predeterminada: 192.168.0.1
   
   Servidor DNS preferido: 192.168.0.253 (Firewall con control parental)
   Servidor DNS alternativo: 8.8.8.8
   ```

4. Click "Aceptar" en todas las ventanas

#### Método 2: Por PowerShell (Rápido)

Ejecutar PowerShell como Administrador:

```powershell
# Ver nombre de la interfaz
Get-NetAdapter

# Configurar IP estática (reemplaza "Ethernet" con el nombre real)
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 192.168.0.10 -PrefixLength 24 -DefaultGateway 192.168.0.1

# Configurar DNS
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses ("192.168.0.253","8.8.8.8")

# Verificar configuración
Get-NetIPAddress
Get-NetRoute
```

#### Método 3: Por CMD

```cmd
# Ver interfaces
ipconfig /all

# Configurar IP estática
netsh interface ip set address name="Ethernet" static 192.168.0.10 255.255.255.0 192.168.0.1

# Configurar DNS
netsh interface ip set dns name="Ethernet" static 192.168.0.253
netsh interface ip add dns name="Ethernet" 8.8.8.8 index=2

# Verificar
ipconfig /all
```

### Verificación de Conectividad

Abrir CMD o PowerShell:

```cmd
# Verificar configuración IP
ipconfig /all

# Ping al gateway (Router Interno)
ping 192.168.0.1

# Ping al Firewall Parental
ping 192.168.0.253

# Ping al Servidor Web DMZ
ping 10.0.0.1

# Ping a Internet
ping 8.8.8.8
ping google.com

# Traceroute a Internet
tracert 8.8.8.8
```

### Instalar Navegadores para Pruebas

1. **Google Chrome** (si no está instalado)
2. **Firefox** (opcional)
3. **Microsoft Edge** (viene por defecto)

### Herramientas Útiles para Demostración

#### Instalar Curl para Windows

Descargar desde: https://curl.se/windows/

O usar PowerShell (Windows 10/11 ya lo tiene):

```powershell
curl.exe http://10.0.0.1
```

#### Instalar Nmap (Opcional)

Para escaneo de puertos en la demostración:

1. Descargar desde: https://nmap.org/download.html
2. Instalar
3. Usar desde CMD:

```cmd
nmap -p 80,443 10.0.0.1
```

---

## Cliente Ubuntu

### Especificaciones

```
Sistema Operativo: Ubuntu Desktop 22.04 LTS
IP Address: 192.168.0.11/24
Gateway: 192.168.0.1 (Router Interno)
DNS: 192.168.0.253 (Firewall Parental)
Nombre: ubuntu-client
```

### Instalación del Sistema Operativo

1. Crear VM en VirtualBox
2. Conectar Adaptador 1 a "Internal_LAN"
3. Montar ISO de Ubuntu Desktop
4. Seguir instalación:
   - Tipo de instalación: Normal
   - Instalar actualizaciones durante instalación
   - Nombre: ubuntu-client
   - Usuario: usuario
   - Password: (tu password)

### Configuración de Red

#### Método 1: GUI (Ubuntu 22.04)

1. **Abrir Configuración**
   - Click en esquina superior derecha → Configuración
   - O: Configuración → Red

2. **Configurar Conexión con Cable**
   - Click en el engranaje de "Conexión con cable"
   - Pestaña "IPv4"
   - Método: Manual

   ```
   Direcciones:
   Dirección: 192.168.0.11
   Máscara de red: 255.255.255.0
   Puerta de enlace: 192.168.0.1
   
   DNS: 192.168.0.253, 8.8.8.8
   
   Rutas: Automático
   ```

3. Click "Aplicar"
4. Desactivar y reactivar la conexión

#### Método 2: Netplan (Línea de comandos)

```bash
# Identificar interfaz de red
ip a

# Editar configuración (interfaz probablemente es enp0s3 o ens33)
sudo nano /etc/netplan/01-network-manager-all.yaml
```

Contenido del archivo:

```yaml
network:
  version: 2
  renderer: NetworkManager
  ethernets:
    enp0s3:  # Cambia según tu interfaz
      dhcp4: no
      addresses:
        - 192.168.0.11/24
      routes:
        - to: default
          via: 192.168.0.1
      nameservers:
        addresses:
          - 192.168.0.253
          - 8.8.8.8
```

Aplicar:

```bash
sudo netplan apply

# Verificar
ip addr show
ip route show
```

#### Método 3: nmcli (Network Manager CLI)

```bash
# Ver conexiones
nmcli connection show

# Modificar conexión (reemplaza "Wired connection 1" con el nombre real)
sudo nmcli connection modify "Wired connection 1" \
  ipv4.method manual \
  ipv4.addresses 192.168.0.11/24 \
  ipv4.gateway 192.168.0.1 \
  ipv4.dns "192.168.0.253,8.8.8.8"

# Reiniciar conexión
sudo nmcli connection down "Wired connection 1"
sudo nmcli connection up "Wired connection 1"

# Verificar
nmcli connection show "Wired connection 1"
```

### Verificación de Conectividad

```bash
# Verificar configuración IP
ip addr show
ip route show

# Verificar DNS
cat /etc/resolv.conf

# Ping al gateway
ping -c 4 192.168.0.1

# Ping al Firewall Parental
ping -c 4 192.168.0.253

# Ping al Servidor Web DMZ
ping -c 4 10.0.0.1

# Ping a Internet
ping -c 4 8.8.8.8
ping -c 4 google.com

# Traceroute a Internet
traceroute 8.8.8.8

# Test DNS
nslookup google.com
dig google.com
```

### Instalar Herramientas para Pruebas

```bash
# Actualizar sistema
sudo apt update
sudo apt upgrade -y

# Instalar herramientas de red
sudo apt install -y \
  curl \
  wget \
  nmap \
  traceroute \
  dnsutils \
  net-tools \
  tcpdump \
  firefox

# Verificar instalación
curl --version
nmap --version
```

### Configurar Navegador para Demostración

Firefox viene instalado por defecto en Ubuntu Desktop.

---

## Pruebas de Conectividad desde Clientes

### Prueba 1: Acceso al Servidor Web DMZ

**Desde Windows:**
```cmd
# Test con curl
curl http://10.0.0.1

# Test con navegador
start http://10.0.0.1
```

**Desde Ubuntu:**
```bash
# Test con curl
curl http://10.0.0.1

# Test con navegador
firefox http://10.0.0.1 &
```

**Resultado esperado:** Ver la página web del servidor DMZ

### Prueba 2: Acceso a Internet

**Navegadores:** Abrir google.com, wikipedia.org, etc.

**Línea de comandos:**
```bash
# Windows
curl http://www.google.com

# Ubuntu
curl http://www.google.com
```

### Prueba 3: Test de Control Parental

**Intentar acceder a sitio bloqueado:**

```
http://pornhub.com
http://xvideos.com
```

**Resultado esperado:** Página de bloqueo del firewall o timeout

**Test DNS de sitio bloqueado:**

```bash
# Windows
nslookup pornhub.com

# Ubuntu
nslookup pornhub.com
dig pornhub.com
```

**Resultado esperado:** Resuelve a la IP del firewall (192.168.0.253)

### Prueba 4: Intentar acceder a la Red Interna desde WAN

Esta prueba se hace desde fuera de la red interna (si es posible).

**Resultado esperado:** Conexión rechazada o timeout

### Prueba 5: Traceroute para Mostrar Ruta

**Windows:**
```cmd
tracert 8.8.8.8
tracert 10.0.0.1
```

**Ubuntu:**
```bash
traceroute 8.8.8.8
traceroute 10.0.0.1
```

**Resultado esperado:**
```
1. 192.168.0.1 (Router Interno)
2. 172.16.0.1 (Router Externo)
3. 10.0.2.2 (Gateway VirtualBox)
4. ... (Internet)
```

---

## Scripts de Pruebas Automatizadas

### Script para Windows (PowerShell)

Crear archivo: `test_network.ps1`

```powershell
Write-Host "=== TEST DE CONECTIVIDAD ===" -ForegroundColor Green
Write-Host ""

Write-Host "1. Configuración IP:" -ForegroundColor Yellow
ipconfig | Select-String "IPv4|Gateway|DNS"

Write-Host "`n2. Test Ping - Gateway:" -ForegroundColor Yellow
Test-Connection -ComputerName 192.168.0.1 -Count 2 -Quiet
if ($?) { Write-Host "OK" -ForegroundColor Green } else { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "`n3. Test Ping - Servidor DMZ:" -ForegroundColor Yellow
Test-Connection -ComputerName 10.0.0.1 -Count 2 -Quiet
if ($?) { Write-Host "OK" -ForegroundColor Green } else { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "`n4. Test Ping - Internet:" -ForegroundColor Yellow
Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet
if ($?) { Write-Host "OK" -ForegroundColor Green } else { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "`n5. Test HTTP - Servidor DMZ:" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri http://10.0.0.1 -TimeoutSec 5
    Write-Host "OK - Status: $($response.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "FAIL" -ForegroundColor Red
}

Write-Host "`n6. Test DNS - Sitio Normal:" -ForegroundColor Yellow
Resolve-DnsName google.com -ErrorAction SilentlyContinue
if ($?) { Write-Host "OK" -ForegroundColor Green } else { Write-Host "FAIL" -ForegroundColor Red }

Write-Host "`n7. Test DNS - Sitio Bloqueado:" -ForegroundColor Yellow
$blocked = Resolve-DnsName pornhub.com -ErrorAction SilentlyContinue
if ($blocked.IPAddress -eq "192.168.0.253") {
    Write-Host "OK - Bloqueado correctamente" -ForegroundColor Green
} else {
    Write-Host "ADVERTENCIA - No está bloqueado" -ForegroundColor Yellow
}

Write-Host "`n=== FIN DE PRUEBAS ===" -ForegroundColor Green
```

Ejecutar:
```powershell
powershell -ExecutionPolicy Bypass -File test_network.ps1
```

### Script para Ubuntu (Bash)

Crear archivo: `test_network.sh`

```bash
#!/bin/bash

echo "=== TEST DE CONECTIVIDAD ==="
echo ""

echo "1. Configuración IP:"
ip addr show | grep inet | grep -v inet6 | grep -v 127.0.0.1

echo -e "\n2. Test Ping - Gateway:"
if ping -c 2 192.168.0.1 &>/dev/null; then
    echo -e "\033[0;32mOK\033[0m"
else
    echo -e "\033[0;31mFAIL\033[0m"
fi

echo -e "\n3. Test Ping - Servidor DMZ:"
if ping -c 2 10.0.0.1 &>/dev/null; then
    echo -e "\033[0;32mOK\033[0m"
else
    echo -e "\033[0;31mFAIL\033[0m"
fi

echo -e "\n4. Test Ping - Internet:"
if ping -c 2 8.8.8.8 &>/dev/null; then
    echo -e "\033[0;32mOK\033[0m"
else
    echo -e "\033[0;31mFAIL\033[0m"
fi

echo -e "\n5. Test HTTP - Servidor DMZ:"
if curl -s -o /dev/null -w "%{http_code}" http://10.0.0.1 | grep 200 &>/dev/null; then
    echo -e "\033[0;32mOK\033[0m"
else
    echo -e "\033[0;31mFAIL\033[0m"
fi

echo -e "\n6. Test DNS - Sitio Normal:"
if nslookup google.com &>/dev/null; then
    echo -e "\033[0;32mOK\033[0m"
else
    echo -e "\033[0;31mFAIL\033[0m"
fi

echo -e "\n7. Test DNS - Sitio Bloqueado:"
BLOCKED_IP=$(nslookup pornhub.com | grep Address | tail -n1 | awk '{print $2}')
if [ "$BLOCKED_IP" == "192.168.0.253" ]; then
    echo -e "\033[0;32mOK - Bloqueado correctamente\033[0m"
else
    echo -e "\033[0;33mADVERTENCIA - No está bloqueado\033[0m"
fi

echo -e "\n=== FIN DE PRUEBAS ==="
```

Dar permisos y ejecutar:
```bash
chmod +x test_network.sh
./test_network.sh
```

---

## Troubleshooting

### No hay conectividad a Internet

1. Verificar gateway: `ping 192.168.0.1`
2. Verificar DNS: `nslookup google.com`
3. Verificar rutas: `ip route` (Linux) o `route print` (Windows)

### No puedo acceder al servidor DMZ

1. Verificar conectividad: `ping 10.0.0.1`
2. Verificar reglas de firewall en pfSense
3. Verificar servidor web está corriendo

### Control parental no funciona

1. Verificar DNS apunta al firewall: `192.168.0.253`
2. Verificar pfBlockerNG está activo
3. Limpiar caché DNS: `ipconfig /flushdns` (Windows) o `sudo systemd-resolve --flush-caches` (Ubuntu)

### Navegador usa DNS Over HTTPS (DoH)

Algunos navegadores modernos bypasean DNS local usando DoH:

**Chrome/Edge:**
- Configuración → Privacidad y seguridad → Seguridad
- Desactivar "Usar DNS seguro"

**Firefox:**
- about:config
- Buscar: `network.trr.mode`
- Valor: 5 (deshabilitado)

---

## Siguiente Paso

Continuar con:
- `08_pruebas_validacion.md` - Guía completa para grabar video de demostración
