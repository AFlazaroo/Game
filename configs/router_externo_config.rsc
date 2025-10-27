# Configuración completa del Router Externo (Mikrotik)
# Copiar y pegar en la consola de Mikrotik

# ===== CONFIGURACIÓN ROUTER EXTERNO =====

# Configurar identidad
/system identity set name=Router_Externo

# Configurar interfaces
/ip dhcp-client add interface=ether1 disabled=no comment="WAN - DHCP from VirtualBox"
/ip address add address=10.0.0.254/24 interface=ether2 network=10.0.0.0 comment="DMZ Network"
/ip address add address=172.16.0.1/30 interface=ether3 network=172.16.0.0 comment="Transit to Router Interno"

# NAT hacia Internet
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT hacia Internet"

# Rutas
/ip route add dst-address=0.0.0.0/0 gateway=10.0.2.2 comment="Default route to Internet"
/ip route add dst-address=192.168.0.0/24 gateway=172.16.0.2 comment="Route to Internal LAN"

# DNS
/ip dns set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes

# Firewall - Input Chain
/ip firewall filter add chain=input connection-state=established,related action=accept comment="Accept established/related"
/ip firewall filter add chain=input protocol=icmp action=accept comment="Accept ICMP"
/ip firewall filter add chain=input protocol=tcp dst-port=22 action=accept comment="Accept SSH"
/ip firewall filter add chain=input protocol=tcp dst-port=8291 action=accept comment="Accept Winbox"
/ip firewall filter add chain=input protocol=udp dst-port=53 action=accept comment="Accept DNS"
/ip firewall filter add chain=input protocol=tcp dst-port=53 action=accept comment="Accept DNS"

# Firewall - Forward Chain
/ip firewall filter add chain=forward connection-state=established,related action=accept comment="Accept established/related forward"
/ip firewall filter add chain=forward connection-state=new in-interface=ether1 dst-address=10.0.0.0/24 action=accept comment="Allow WAN to DMZ"
/ip firewall filter add chain=forward connection-state=new in-interface=ether3 action=accept comment="Allow Transit network traffic"
/ip firewall filter add chain=forward connection-state=new in-interface=ether2 action=accept comment="Allow DMZ outbound"

# Drop todo lo demás en input
/ip firewall filter add chain=input action=drop comment="Drop all other input"

# Drop intentos de acceso desde WAN a LAN interna (seguridad extra)
/ip firewall filter add chain=forward in-interface=ether1 dst-address=192.168.0.0/24 action=drop comment="Block WAN to Internal LAN"

# Drop todo lo demás en forward
/ip firewall filter add chain=forward action=drop comment="Drop all other forward"

# Habilitar interfaces
/interface enable ether1
/interface enable ether2
/interface enable ether3

# Configurar usuario admin (cambiar password)
# /user set admin password=tu_password_seguro

# Deshabilitar servicios innecesarios
/ip service disable telnet
/ip service disable ftp
/ip service disable www

# Configurar NTP
/system clock set time-zone-name=America/Bogota
/system ntp client set enabled=yes primary-ntp=200.24.210.11 secondary-ntp=200.186.125.195

# Mensaje de confirmación
:put "Router Externo configurado correctamente"
:put "Interfaces:"
/ip address print
:put "Rutas:"
/ip route print
