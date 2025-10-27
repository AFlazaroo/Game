# Configuración completa del Router Interno (Mikrotik)
# Copiar y pegar en la consola de Mikrotik

# ===== CONFIGURACIÓN ROUTER INTERNO =====

# Configurar identidad
/system identity set name=Router_Interno

# Configurar interfaces
/ip address add address=172.16.0.2/30 interface=ether1 network=172.16.0.0 comment="Transit to Router Externo"
/ip address add address=192.168.0.1/24 interface=ether2 network=192.168.0.0 comment="LAN Interna"

# Configurar rutas
/ip route add dst-address=0.0.0.0/0 gateway=172.16.0.1 comment="Default route to Router Externo"
/ip route add dst-address=10.0.0.0/24 gateway=172.16.0.1 comment="Route to DMZ"

# Configurar DNS
/ip dns set servers=8.8.8.8,8.8.4.4 allow-remote-requests=yes

# Configurar DHCP Server para LAN Interna
/ip pool add name=dhcp_pool_lan ranges=192.168.0.50-192.168.0.100 comment="DHCP Pool for LAN"
/ip dhcp-server add name=dhcp_lan address-pool=dhcp_pool_lan interface=ether2 disabled=no
/ip dhcp-server network add address=192.168.0.0/24 gateway=192.168.0.1 dns-server=192.168.0.253,8.8.8.8 comment="LAN Interna Network"

# Configurar NAT
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade comment="NAT LAN Interna hacia exterior"

# Firewall - Input Chain
/ip firewall filter add chain=input connection-state=established,related action=accept comment="Accept established/related"
/ip firewall filter add chain=input protocol=icmp action=accept comment="Accept ICMP"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=22 action=accept comment="Accept SSH from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=8291 action=accept comment="Accept Winbox from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=udp dst-port=53 action=accept comment="Accept DNS from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=tcp dst-port=53 action=accept comment="Accept DNS from LAN"
/ip firewall filter add chain=input in-interface=ether2 protocol=udp dst-port=67 action=accept comment="Accept DHCP"

# Firewall - Forward Chain
/ip firewall filter add chain=forward connection-state=established,related action=accept comment="Accept established/related forward"
/ip firewall filter add chain=forward in-interface=ether2 action=accept comment="Allow all from LAN"

# Drop todo lo demás en input
/ip firewall filter add chain=input action=drop comment="Drop all other input"

# Drop todo lo demás en forward
/ip firewall filter add chain=forward action=drop comment="Drop all other forward"

# Habilitar interfaces
/interface enable ether1
/interface enable ether2

# Configurar usuario admin (cambiar password)
# /user set admin password=tu_password_seguro

# Deshabilitar servicios innecesarios
/ip service disable telnet
/ip service disable ftp
/ip service disable www
/ip service set ssh address=192.168.0.0/24
/ip service set winbox address=192.168.0.0/24

# Configurar NTP
/system clock set time-zone-name=America/Bogota
/system ntp client set enabled=yes primary-ntp=200.24.210.11 secondary-ntp=200.186.125.195

# Mensaje de confirmación
:put "Router Interno configurado correctamente"
:put "Interfaces:"
/ip address print
:put "Rutas:"
/ip route print
:put "DHCP Server:"
/ip dhcp-server print
