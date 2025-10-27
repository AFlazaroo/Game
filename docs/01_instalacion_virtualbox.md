# Guía de Instalación de Máquinas Virtuales en VirtualBox

## Paso 1: Descargar ISOs

### Descargar los siguientes archivos:

1. **pfSense** (para los firewalls)
   - URL: https://www.pfsense.org/download/
   - Versión: pfSense CE 2.7.x (AMD64)
   - Formato: ISO

2. **Mikrotik CHR** (para los routers)
   - URL: https://mikrotik.com/download
   - Versión: Cloud Hosted Router (CHR) - Raw disk image
   - Formato: IMG o ISO

3. **Ubuntu Server** (para servidor web)
   - URL: https://ubuntu.com/download/server
   - Versión: Ubuntu Server 22.04 LTS

4. **Ubuntu Desktop** (para cliente)
   - URL: https://ubuntu.com/download/desktop
   - Versión: Ubuntu Desktop 22.04 LTS

5. **Windows 10/11** (para cliente)
   - Usar ISO que ya tengas o descargar de Microsoft

## Paso 2: Configurar Redes Virtuales en VirtualBox

### Crear las siguientes redes internas:

1. **Archivo → Herramientas → Administrador de red**
2. Crear las siguientes redes:

#### Red NAT (para simular WAN/Internet)
- Ya existe por defecto en VirtualBox
- Nombre: "NAT"

#### Red Interna 1: DMZ
- Tipo: Red Interna
- Nombre: "DMZ_Network"

#### Red Interna 2: Tránsito entre routers
- Tipo: Red Interna
- Nombre: "Transit_Network"

#### Red Interna 3: LAN Interna
- Tipo: Red Interna
- Nombre: "Internal_LAN"

## Paso 3: Crear Máquinas Virtuales

### VM 1: Router Externo (Mikrotik CHR)

**Configuración:**
```
Nombre: Router_Externo
Tipo: Linux
Versión: Other Linux (64-bit)
RAM: 512 MB
Disco: 128 MB (mínimo)
vCPUs: 1
```

**Adaptadores de Red:**
- Adaptador 1: NAT (WAN - Internet simulado)
- Adaptador 2: Red Interna "DMZ_Network"
- Adaptador 3: Red Interna "Transit_Network"

**Instalación:**
1. Montar ISO de Mikrotik CHR
2. Iniciar VM
3. Seguir asistente de instalación
4. Configurar según archivo `02_configuracion_router_externo.md`

---

### VM 2: Firewall Externo (pfSense)

**Configuración:**
```
Nombre: Firewall_Externo
Tipo: BSD
Versión: FreeBSD (64-bit)
RAM: 1 GB
Disco: 8 GB
vCPUs: 1
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "Transit_Network" (WAN del firewall)
- Adaptador 2: Red Interna "DMZ_Network" (LAN/DMZ del firewall)

**Instalación:**
1. Montar ISO de pfSense
2. Iniciar VM
3. Instalar pfSense (opción por defecto)
4. Configurar según archivo `03_configuracion_firewall_externo.md`

---

### VM 3: Servidor Web (Ubuntu Server)

**Configuración:**
```
Nombre: Servidor_Web_DMZ
Tipo: Linux
Versión: Ubuntu (64-bit)
RAM: 1 GB
Disco: 10 GB
vCPUs: 1
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "DMZ_Network"

**Instalación:**
1. Montar ISO de Ubuntu Server
2. Instalar sistema operativo
3. Instalar Apache/Nginx
4. Configurar según archivo `04_configuracion_servidor_web.md`

---

### VM 4: Router Interno (Mikrotik CHR)

**Configuración:**
```
Nombre: Router_Interno
Tipo: Linux
Versión: Other Linux (64-bit)
RAM: 512 MB
Disco: 128 MB
vCPUs: 1
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "Transit_Network"
- Adaptador 2: Red Interna "Internal_LAN"

**Instalación:**
1. Montar ISO de Mikrotik CHR
2. Iniciar VM
3. Seguir asistente de instalación
4. Configurar según archivo `05_configuracion_router_interno.md`

---

### VM 5: Firewall Interno (pfSense)

**Configuración:**
```
Nombre: Firewall_Interno_Parental
Tipo: BSD
Versión: FreeBSD (64-bit)
RAM: 1 GB
Disco: 8 GB
vCPUs: 1
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "Internal_LAN" (WAN del firewall)
- Adaptador 2: Red Interna "Internal_LAN" (LAN del firewall - misma red)

**Nota:** Este firewall actúa como proxy transparente en la misma red

---

### VM 6: Cliente Windows

**Configuración:**
```
Nombre: Windows_Cliente
Tipo: Windows
Versión: Windows 10/11 (64-bit)
RAM: 2-4 GB
Disco: 50 GB
vCPUs: 2
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "Internal_LAN"

**Instalación:**
1. Montar ISO de Windows
2. Instalar sistema operativo
3. Configurar según archivo `07_configuracion_clientes.md`

---

### VM 7: Cliente Ubuntu

**Configuración:**
```
Nombre: Ubuntu_Cliente
Tipo: Linux
Versión: Ubuntu (64-bit)
RAM: 2 GB
Disco: 25 GB
vCPUs: 2
```

**Adaptadores de Red:**
- Adaptador 1: Red Interna "Internal_LAN"

**Instalación:**
1. Montar ISO de Ubuntu Desktop
2. Instalar sistema operativo
3. Configurar según archivo `07_configuracion_clientes.md`

---

## Paso 4: Orden de Encendido

Para evitar problemas de conectividad, enciende las VMs en este orden:

1. Router_Externo
2. Servidor_Web_DMZ
3. Router_Interno
4. Firewall_Externo
5. Firewall_Interno_Parental
6. Windows_Cliente
7. Ubuntu_Cliente

## Verificación Inicial

Antes de continuar con las configuraciones:

1. ✅ Todas las VMs inician correctamente
2. ✅ Los adaptadores de red están asignados correctamente
3. ✅ Las redes internas están creadas
4. ✅ Puedes acceder a la consola de cada VM

## Troubleshooting

### Problema: VM no inicia
- Verificar que la virtualización esté habilitada en BIOS
- Aumentar memoria RAM asignada

### Problema: No hay conectividad de red
- Verificar que los adaptadores estén en "Cable conectado"
- Revisar nombres de redes internas (case-sensitive)

### Problema: Mikrotik no bootea
- Usar imagen RAW y convertir a VDI con:
  ```bash
  VBoxManage convertfromraw mikrotik.img mikrotik.vdi
  ```
