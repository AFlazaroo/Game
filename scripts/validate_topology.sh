#!/bin/bash

# Script de validación de topología de red
# Ejecutar desde cliente Ubuntu (192.168.0.11)

echo "=========================================="
echo "  SCRIPT DE VALIDACIÓN DE TOPOLOGÍA"
echo "=========================================="
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Contadores
PASS=0
FAIL=0

# Función para test
test_command() {
    local description=$1
    local command=$2
    local expected=$3
    
    echo -n "Test: $description ... "
    
    if eval "$command" &>/dev/null; then
        if [ "$expected" == "success" ]; then
            echo -e "${GREEN}✓ PASS${NC}"
            ((PASS++))
            return 0
        else
            echo -e "${RED}✗ FAIL${NC} (se esperaba fallo)"
            ((FAIL++))
            return 1
        fi
    else
        if [ "$expected" == "fail" ]; then
            echo -e "${GREEN}✓ PASS${NC} (bloqueado correctamente)"
            ((PASS++))
            return 0
        else
            echo -e "${RED}✗ FAIL${NC}"
            ((FAIL++))
            return 1
        fi
    fi
}

echo -e "${BLUE}1. CONECTIVIDAD BÁSICA${NC}"
echo "----------------------"
test_command "Ping a Gateway (192.168.0.1)" "ping -c 2 -W 2 192.168.0.1" "success"
test_command "Ping a Firewall (192.168.0.253)" "ping -c 2 -W 2 192.168.0.253" "success"
test_command "Ping a Internet (8.8.8.8)" "ping -c 2 -W 2 8.8.8.8" "success"
test_command "Resolución DNS (google.com)" "nslookup google.com" "success"
echo ""

echo -e "${BLUE}2. ACCESO A DMZ${NC}"
echo "---------------"
test_command "Ping a Servidor DMZ (10.0.0.1)" "ping -c 2 -W 2 10.0.0.1" "success"
test_command "HTTP a Servidor DMZ" "curl -s -o /dev/null -w '%{http_code}' http://10.0.0.1 | grep -q 200" "success"
test_command "HTTPS a Servidor DMZ (si está configurado)" "curl -k -s -o /dev/null -w '%{http_code}' https://10.0.0.1 | grep -q 200" "success"
echo ""

echo -e "${BLUE}3. ACCESO A INTERNET${NC}"
echo "--------------------"
test_command "Acceso HTTP a Google" "curl -s -o /dev/null -w '%{http_code}' http://www.google.com | grep -q 200" "success"
test_command "Acceso HTTP a Wikipedia" "curl -s -o /dev/null -w '%{http_code}' http://www.wikipedia.org | grep -q 200" "success"
test_command "Acceso HTTP a YouTube" "curl -s -o /dev/null -w '%{http_code}' http://www.youtube.com | grep -q 200" "success"
echo ""

echo -e "${BLUE}4. CONTROL PARENTAL - BLOQUEO DE SITIOS +18${NC}"
echo "----------------------------------------------"

# Lista de sitios a probar
declare -a blocked_sites=("pornhub.com" "xvideos.com" "xnxx.com" "redtube.com")

for site in "${blocked_sites[@]}"; do
    BLOCKED_IP=$(nslookup "$site" 2>/dev/null | grep "Address:" | tail -n1 | awk '{print $2}')
    if [ "$BLOCKED_IP" == "192.168.0.253" ] || [ "$BLOCKED_IP" == "192.168.0.254" ]; then
        echo -e "Test: Sitio bloqueado ($site) ... ${GREEN}✓ PASS${NC}"
        ((PASS++))
    else
        echo -e "Test: Sitio bloqueado ($site) ... ${YELLOW}⚠ WARNING${NC} (IP: $BLOCKED_IP)"
    fi
done

# Verificar sitios normales NO están bloqueados
test_command "Sitio normal permitido (google.com)" "curl -s -o /dev/null -w '%{http_code}' http://www.google.com | grep -q 200" "success"
test_command "Sitio normal permitido (github.com)" "curl -s -o /dev/null -w '%{http_code}' http://www.github.com | grep -q 200" "success"
echo ""

echo -e "${BLUE}5. TRACEROUTE - VERIFICAR RUTA${NC}"
echo "-------------------------------"
echo "Ruta hacia Internet (8.8.8.8):"
traceroute -m 5 8.8.8.8 2>/dev/null | head -n 6
echo ""

echo "Ruta hacia DMZ (10.0.0.1):"
traceroute -m 3 10.0.0.1 2>/dev/null | head -n 4
echo ""

echo -e "${BLUE}6. INFORMACIÓN DEL SISTEMA${NC}"
echo "---------------------------"
echo "IP del cliente:"
ip addr show | grep "inet " | grep -v "127.0.0.1" | awk '{print $2}'
echo ""
echo "Gateway:"
ip route | grep default | awk '{print $3}'
echo ""
echo "DNS Servers:"
cat /etc/resolv.conf | grep nameserver | awk '{print $2}'
echo ""

echo "=========================================="
echo -e "  ${GREEN}PRUEBAS COMPLETADAS:${NC} $PASS exitosas"
echo -e "  ${RED}PRUEBAS FALLIDAS:${NC} $FAIL"
echo "=========================================="

# Retornar código de salida basado en fallos
if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✓ TODAS LAS PRUEBAS PASARON${NC}"
    exit 0
else
    echo -e "${RED}✗ ALGUNAS PRUEBAS FALLARON${NC}"
    exit 1
fi
