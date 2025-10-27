# Configuración del Firewall Externo (pfSense)

## Objetivo

El Firewall Externo proporciona la primera capa de seguridad:
- **Bloquea** todo el tráfico desde WAN hacia la red interna
- **Permite** tráfico desde WAN hacia DMZ
- **Permite** tráfico desde red interna hacia WAN y DMZ
- Actúa como barrera principal de seguridad

## Interfaces

```
WAN: Conectada a Transit_Network (172.16.0.2/30)
LAN: Conectada a DMZ_Network (10.0.0.253/24)
```

## Instalación Inicial

1. Iniciar VM con ISO de pfSense montado
2. Seleccionar "Install" en el menú
3. Aceptar configuración por defecto
4. Esperar instalación
5. Reiniciar y remover ISO

## Configuración Inicial por Consola

### 1. Asignación de Interfaces

Al iniciar, pfSense preguntará por las interfaces:

```
Should VLANs be set up now? → No

Enter the WAN interface name: → em0 (o vtnet0, según el driver)
Enter the LAN interface name: → em1 (o vtnet1)

Do you want to proceed? → Yes
```

### 2. Configurar IP de WAN

```
Seleccionar opción: 2) Set interface(s) IP address

Select an interface: 1 (WAN)

Configure IPv4 address via DHCP? → No
Enter the new WAN IPv4 address: → 172.16.0.2
Enter the subnet bit count: → 30
Enter upstream gateway: → 172.16.0.1

Configure IPv6 address via DHCP6? → No

Do you want to revert to HTTP as the webConfigurator protocol? → No
```

### 3. Configurar IP de LAN (DMZ)

```
Seleccionar opción: 2) Set interface(s) IP address

Select an interface: 2 (LAN)

Configure IPv4 address via DHCP? → No
Enter the new LAN IPv4 address: → 10.0.0.253
Enter the subnet bit count: → 24
Enter upstream gateway: → (dejar en blanco, presionar Enter)

Configure IPv6 address via DHCP6? → No

Do you want to enable the DHCP server on LAN? → Yes
Enter the start address: → 10.0.0.100
Enter the end address: → 10.0.0.200

Do you want to revert to HTTP as the webConfigurator protocol? → No
```

## Configuración Avanzada vía Web GUI

### Acceso a la Interfaz Web

**Nota:** Como este firewall está entre redes, necesitas acceso temporal. Opciones:

1. **Opción A:** Conectar temporalmente una VM cliente a DMZ_Network
2. **Opción B:** Usar la consola para configurar todo

Acceder desde un navegador:
```
https://10.0.0.253
Usuario: admin
Password: pfsense
```

### Configuración Básica (Setup Wizard)

1. **General Information**
   - Hostname: firewall-externo
   - Domain: local.lan
   - Primary DNS: 8.8.8.8
   - Secondary DNS: 8.8.4.4

2. **Time Server Information**
   - Timezone: America/Bogota (o tu zona horaria)

3. **Configure WAN Interface**
   - Ya configurado previamente

4. **Configure LAN Interface**
   - Ya configurado previamente

5. **Set Admin Password**
   - Cambiar password de admin por algo seguro

## Configuración de Reglas de Firewall

### Filosofía de Seguridad

```
1. Denegar todo por defecto
2. Permitir explícitamente lo necesario
3. Registrar (log) tráfico bloqueado importante
```

### Reglas en Interfaz WAN

**Firewall → Rules → WAN**

Crear las siguientes reglas en orden:

#### Regla 1: Permitir acceso al Servidor Web en DMZ

```
Action: Pass
Interface: WAN
Protocol: TCP
Source: Any
Destination: 10.0.0.1 (Servidor Web)
Destination Port: 80, 443
Description: Permitir HTTP/HTTPS hacia Servidor Web DMZ
```

**Cómo crear:**
1. Click en "Add" (botón con flecha hacia arriba)
2. Action: Pass
3. Interface: WAN
4. Address Family: IPv4
5. Protocol: TCP
6. Source: Any
7. Destination: Type → Single host or alias → 10.0.0.1
8. Destination Port Range: From → HTTP, To → HTTP
9. Click "Save"
10. Repetir para HTTPS (puerto 443)

#### Regla 2: Permitir ICMP (ping) desde WAN para pruebas

```
Action: Pass
Interface: WAN
Protocol: ICMP
Source: Any
Destination: 10.0.0.0/24
Description: Permitir ping hacia DMZ (opcional, para pruebas)
```

#### Regla 3: Bloquear todo lo demás (implícita)

pfSense bloquea todo por defecto, así que no necesitas crear esta regla explícitamente.

### Reglas en Interfaz LAN (DMZ)

**Firewall → Rules → LAN**

#### Regla 1: Permitir DMZ hacia Internet

```
Action: Pass
Interface: LAN
Protocol: Any
Source: LAN net (10.0.0.0/24)
Destination: Any
Description: Permitir DMZ hacia Internet y todas las redes
```

**Cómo crear:**
1. Click en "Add"
2. Action: Pass
3. Interface: LAN
4. Protocol: Any
5. Source: LAN net
6. Destination: Any
7. Click "Save"

#### Regla 2: Permitir tráfico desde Red Interna hacia DMZ

```
Action: Pass
Interface: LAN
Protocol: Any
Source: 192.168.0.0/24
Destination: LAN net
Description: Permitir Red Interna hacia DMZ
```

### Aplicar Reglas

Después de crear todas las reglas, click en **"Apply Changes"** en la parte superior.

## Configuración de NAT

### Outbound NAT

**Firewall → NAT → Outbound**

1. Mode: Automatic outbound NAT rule generation (default)
2. Click "Save"

Esto permite que la DMZ y la red interna salgan a Internet con NAT.

### Port Forward (Opcional)

Si quieres exponer el servidor web desde la WAN real de VirtualBox:

**Firewall → NAT → Port Forward**

```
Interface: WAN
Protocol: TCP
Destination: WAN address
Destination Port: 80
Redirect target IP: 10.0.0.1
Redirect target port: 80
Description: Forward HTTP to Web Server
```

## Configuración de Gateway

**System → Routing → Gateways**

### Default Gateway

```
Name: WAN_GW
Interface: WAN
Gateway: 172.16.0.1
Description: Gateway to Router Externo
Default Gateway: Checked
```

## Rutas Estáticas

**System → Routing → Static Routes**

### Ruta hacia Red Interna

```
Destination network: 192.168.0.0/24
Gateway: WAN_GW (172.16.0.1)
Description: Route to Internal LAN
```

Click "Save" y "Apply Changes"

## Verificación

### 1. Verificar Interfaces

**Status → Interfaces**

- WAN debe mostrar: 172.16.0.2/30
- LAN debe mostrar: 10.0.0.253/24

### 2. Verificar Conectividad

**Diagnostics → Ping**

Prueba de conectividad:
```
- Ping a 172.16.0.1 (Router Externo) → OK
- Ping a 8.8.8.8 (Internet) → OK
- Ping a 10.0.0.1 (Servidor Web) → OK (si ya está configurado)
```

### 3. Verificar Reglas

**Firewall → Rules**

- WAN: Debe tener reglas permitiendo acceso a DMZ
- LAN: Debe tener reglas permitiendo salida

### 4. Ver Logs

**Status → System Logs → Firewall**

Aquí verás el tráfico bloqueado y permitido.

## Script de Configuración por Consola (Alternativo)

Si prefieres configurar todo por consola, puedes acceder al shell de pfSense:

```bash
# Opción 8 en menú principal: Shell

# Configurar reglas básicas con pfctl
# Nota: Esto se sobrescribe con cambios en GUI
```

## Troubleshooting

### No hay conectividad desde DMZ hacia Internet

1. Verificar gateway en **System → Routing**
2. Verificar que NAT esté habilitado
3. Ver logs: **Status → System Logs → Firewall**

### No puedo acceder a la interfaz web

1. Verificar que estás en la red correcta (DMZ)
2. Probar con HTTP: http://10.0.0.253
3. Deshabilitar temporalmente firewall del cliente

### Las reglas no funcionan

1. Verificar orden de las reglas (se procesan de arriba hacia abajo)
2. Click en "Apply Changes" después de crear reglas
3. Ver logs para diagnóstico

## Configuración Adicional Recomendada

### Habilitar Logging en Reglas Críticas

En cada regla, marcar "Log packets that are handled by this rule"

### Configurar Aliases para Redes

**Firewall → Aliases**

Crear aliases para facilitar configuración:

```
Name: DMZ_Network
Type: Network(s)
Network: 10.0.0.0/24
Description: DMZ Network

Name: Internal_LAN
Type: Network(s)
Network: 192.168.0.0/24
Description: Internal LAN Network
```

## Resumen de Configuración

### Interfaces
- WAN: 172.16.0.2/30 → Gateway 172.16.0.1
- LAN (DMZ): 10.0.0.253/24

### Reglas WAN
- ✅ Permitir HTTP/HTTPS hacia 10.0.0.1
- ✅ Permitir ICMP hacia DMZ (opcional)
- ❌ Bloquear todo lo demás (implícito)

### Reglas LAN
- ✅ Permitir DMZ hacia cualquier destino
- ✅ Permitir 192.168.0.0/24 hacia DMZ

### NAT
- ✅ Outbound NAT automático

### Rutas
- ✅ Default gateway: 172.16.0.1
- ✅ Ruta hacia 192.168.0.0/24 vía 172.16.0.1

## Siguiente Paso

Continuar con:
- `04_configuracion_servidor_web.md`
