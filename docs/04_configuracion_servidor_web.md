# Configuración del Servidor Web en DMZ

## Objetivo

Configurar un servidor web en la DMZ que:
- Sea accesible desde Internet (WAN)
- Sea accesible desde la red interna
- Sirva una página web de demostración
- Tenga configuración de red correcta

## Especificaciones

```
Sistema Operativo: Ubuntu Server 22.04 LTS
IP Address: 10.0.0.1/24
Gateway: 10.0.0.253 (Firewall Externo)
DNS: 8.8.8.8, 8.8.4.4
Servicios: Apache2 + PHP (opcional)
```

## Instalación del Sistema Operativo

1. Iniciar VM con ISO de Ubuntu Server
2. Seguir el asistente de instalación:
   - Idioma: Español o English
   - Teclado: Spanish o tu distribución
   - Tipo de instalación: Ubuntu Server
   - Configuración de red: Manual (ver siguiente sección)
   - Storage: Usar disco completo
   - Profile:
     - Nombre: webadmin
     - Servidor: webserver
     - Usuario: webadmin
     - Password: (tu password seguro)
   - SSH: Instalar OpenSSH server (marcar la opción)
   - Featured snaps: No seleccionar nada
3. Esperar instalación y reiniciar

## Configuración de Red

### Método 1: Durante la instalación

En la pantalla de configuración de red:

```
IPv4 Method: Manual
Subnet: 10.0.0.0/24
Address: 10.0.0.1
Gateway: 10.0.0.253
Name servers: 8.8.8.8,8.8.4.4
Search domains: (dejar vacío)
```

### Método 2: Después de la instalación (Netplan)

Si no configuraste durante la instalación:

```bash
# Editar configuración de red
sudo nano /etc/netplan/00-installer-config.yaml
```

Contenido del archivo:

```yaml
network:
  version: 2
  ethernets:
    enp0s3:  # Puede ser diferente, verifica con 'ip a'
      addresses:
        - 10.0.0.1/24
      routes:
        - to: default
          via: 10.0.0.253
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
```

Aplicar configuración:

```bash
sudo netplan apply
```

Verificar:

```bash
ip addr show
ip route show
ping 8.8.8.8
ping google.com
```

## Instalación de Apache Web Server

### 1. Actualizar sistema

```bash
sudo apt update
sudo apt upgrade -y
```

### 2. Instalar Apache

```bash
sudo apt install apache2 -y
```

### 3. Iniciar y habilitar Apache

```bash
sudo systemctl start apache2
sudo systemctl enable apache2
sudo systemctl status apache2
```

### 4. Configurar Firewall (UFW)

```bash
# Habilitar firewall
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp  # SSH para administración
sudo ufw enable
sudo ufw status
```

## Crear Página Web de Demostración

### Página Principal

```bash
sudo nano /var/www/html/index.html
```

Contenido:

```html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Servidor Web DMZ - Demostración</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            text-align: center;
            background: rgba(255, 255, 255, 0.1);
            padding: 50px;
            border-radius: 20px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
        }
        h1 {
            font-size: 3em;
            margin-bottom: 20px;
        }
        .info {
            background: rgba(0, 0, 0, 0.2);
            padding: 20px;
            border-radius: 10px;
            margin-top: 30px;
        }
        .status {
            color: #4ade80;
            font-weight: bold;
        }
        .badge {
            display: inline-block;
            background: #4ade80;
            color: #000;
            padding: 5px 15px;
            border-radius: 20px;
            margin: 10px 5px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🌐 Servidor Web en DMZ</h1>
        <p class="status">✅ SERVIDOR OPERATIVO</p>
        
        <div class="info">
            <h2>Información del Servidor</h2>
            <p><strong>IP:</strong> 10.0.0.1</p>
            <p><strong>Red:</strong> DMZ (Zona Desmilitarizada)</p>
            <p><strong>Servicios:</strong></p>
            <div>
                <span class="badge">HTTP ✓</span>
                <span class="badge">HTTPS ✓</span>
            </div>
        </div>

        <div class="info" style="margin-top: 20px;">
            <h2>Pruebas de Conectividad</h2>
            <p>✅ Accesible desde WAN (Internet)</p>
            <p>✅ Accesible desde LAN Interna</p>
            <p>✅ Aislado de conexiones no autorizadas</p>
        </div>
    </div>
</body>
</html>
```

### Página de Información del Sistema

```bash
sudo nano /var/www/html/info.html
```

Contenido:

```html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Información del Sistema</title>
    <style>
        body {
            font-family: 'Courier New', monospace;
            background: #1a1a1a;
            color: #00ff00;
            padding: 20px;
        }
        .terminal {
            background: #000;
            border: 2px solid #00ff00;
            border-radius: 5px;
            padding: 20px;
            max-width: 800px;
            margin: 0 auto;
        }
        h1 {
            color: #00ff00;
            border-bottom: 2px solid #00ff00;
            padding-bottom: 10px;
        }
        .command {
            color: #ffff00;
        }
    </style>
</head>
<body>
    <div class="terminal">
        <h1>$ system_info</h1>
        <p><span class="command">Hostname:</span> webserver.dmz.local</p>
        <p><span class="command">IP Address:</span> 10.0.0.1/24</p>
        <p><span class="command">Gateway:</span> 10.0.0.253</p>
        <p><span class="command">Network Zone:</span> DMZ</p>
        <p><span class="command">OS:</span> Ubuntu Server 22.04 LTS</p>
        <p><span class="command">Web Server:</span> Apache/2.4.x</p>
        <p><span class="command">Status:</span> Online and Operational</p>
        
        <h1 style="margin-top: 30px;">$ security_status</h1>
        <p>✓ Firewall: Active</p>
        <p>✓ SSH: Enabled (Port 22)</p>
        <p>✓ HTTP: Enabled (Port 80)</p>
        <p>✓ HTTPS: Enabled (Port 443)</p>
        
        <p style="margin-top: 30px; color: #00ff00;">
            <a href="/" style="color: #00ff00;">[Volver al inicio]</a>
        </p>
    </div>
</body>
</html>
```

### Establecer Permisos

```bash
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/
```

## Instalación de PHP (Opcional)

Si quieres mostrar información dinámica del servidor:

```bash
# Instalar PHP
sudo apt install php libapache2-mod-php -y

# Reiniciar Apache
sudo systemctl restart apache2
```

Crear archivo PHP de prueba:

```bash
sudo nano /var/www/html/phpinfo.php
```

Contenido:

```php
<?php
// Información del servidor
echo "<h1>Servidor Web en DMZ</h1>";
echo "<h2>Información del Sistema</h2>";
echo "<pre>";
echo "IP del Servidor: " . $_SERVER['SERVER_ADDR'] . "\n";
echo "Hostname: " . gethostname() . "\n";
echo "Puerto: " . $_SERVER['SERVER_PORT'] . "\n";
echo "Protocolo: " . $_SERVER['SERVER_PROTOCOL'] . "\n";
echo "Software: " . $_SERVER['SERVER_SOFTWARE'] . "\n";
echo "\n<h2>Información de la Petición</h2>";
echo "IP del Cliente: " . $_SERVER['REMOTE_ADDR'] . "\n";
echo "User Agent: " . $_SERVER['HTTP_USER_AGENT'] . "\n";
echo "</pre>";

// Mostrar zona horaria
echo "<h2>Fecha y Hora</h2>";
echo "<p>" . date('Y-m-d H:i:s') . "</p>";
?>
```

## Verificación

### 1. Verificar Conectividad de Red

```bash
# Ver configuración IP
ip addr show

# Ver ruta por defecto
ip route show

# Ping al gateway
ping -c 4 10.0.0.253

# Ping a Internet
ping -c 4 8.8.8.8
ping -c 4 google.com
```

### 2. Verificar Servicio Apache

```bash
# Estado del servicio
sudo systemctl status apache2

# Ver puertos en escucha
sudo netstat -tulpn | grep apache
# o
sudo ss -tulpn | grep apache
```

**Salida esperada:**
```
tcp6  0  0 :::80  :::*  LISTEN  1234/apache2
```

### 3. Probar Localmente

```bash
# Probar con curl
curl http://localhost
curl http://10.0.0.1
```

### 4. Probar desde Otra VM

Desde una VM en DMZ_Network o después de configurar los clientes:

```bash
curl http://10.0.0.1
```

O abrir en navegador: `http://10.0.0.1`

## Configuración de HTTPS (Opcional)

### Generar Certificado Autofirmado

```bash
# Habilitar módulo SSL
sudo a2enmod ssl

# Crear certificado autofirmado
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/apache-selfsigned.key \
  -out /etc/ssl/certs/apache-selfsigned.crt

# Durante la creación, completar:
# Country Name: CO
# State: Bogota
# Locality: Bogota
# Organization: DMZ Web Server
# Common Name: 10.0.0.1
```

### Configurar Apache para HTTPS

```bash
sudo nano /etc/apache2/sites-available/default-ssl.conf
```

Modificar las líneas:

```apache
SSLCertificateFile /etc/ssl/certs/apache-selfsigned.crt
SSLCertificateKeyFile /etc/ssl/private/apache-selfsigned.key
```

Habilitar sitio SSL:

```bash
sudo a2ensite default-ssl
sudo systemctl reload apache2
```

Probar: `https://10.0.0.1` (aceptar certificado autofirmado)

## Logs y Monitoreo

### Ver Logs de Apache

```bash
# Logs de acceso
sudo tail -f /var/log/apache2/access.log

# Logs de errores
sudo tail -f /var/log/apache2/error.log
```

### Monitorear Conexiones

```bash
# Ver conexiones activas
sudo netstat -an | grep :80
```

## Troubleshooting

### Apache no inicia

```bash
# Ver error específico
sudo systemctl status apache2
sudo journalctl -xeu apache2

# Verificar configuración
sudo apache2ctl configtest
```

### No hay conectividad a Internet

```bash
# Verificar gateway
ip route show

# Verificar DNS
cat /etc/resolv.conf
nslookup google.com
```

### No puedo acceder desde otras redes

1. Verificar firewall local (UFW)
2. Verificar reglas en pfSense (Firewall Externo)
3. Ver logs de conexión

## Hardening de Seguridad

### Deshabilitar listado de directorios

```bash
sudo nano /etc/apache2/apache2.conf
```

Cambiar:
```apache
Options Indexes FollowSymLinks
```

Por:
```apache
Options -Indexes +FollowSymLinks
```

### Ocultar versión de Apache

```bash
sudo nano /etc/apache2/conf-enabled/security.conf
```

Configurar:
```apache
ServerTokens Prod
ServerSignature Off
```

Reiniciar Apache:
```bash
sudo systemctl restart apache2
```

## Siguiente Paso

Continuar con:
- `05_configuracion_router_interno.md`
