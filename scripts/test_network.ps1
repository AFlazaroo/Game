# Script de validación de topología de red para Windows
# Ejecutar desde cliente Windows (192.168.0.10)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  SCRIPT DE VALIDACIÓN DE TOPOLOGÍA" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Contadores
$Pass = 0
$Fail = 0

# Función para test
function Test-Network {
    param(
        [string]$Description,
        [scriptblock]$Command,
        [bool]$ExpectSuccess = $true
    )
    
    Write-Host "Test: $Description ... " -NoNewline
    
    try {
        $result = & $Command
        if ($ExpectSuccess) {
            Write-Host "OK" -ForegroundColor Green
            $script:Pass++
        } else {
            Write-Host "FAIL (se esperaba fallo)" -ForegroundColor Red
            $script:Fail++
        }
    }
    catch {
        if (-not $ExpectSuccess) {
            Write-Host "OK (bloqueado correctamente)" -ForegroundColor Green
            $script:Pass++
        } else {
            Write-Host "FAIL" -ForegroundColor Red
            $script:Fail++
        }
    }
}

Write-Host "1. CONECTIVIDAD BÁSICA" -ForegroundColor Yellow
Write-Host "----------------------"

# Ping a Gateway
Write-Host "Test: Ping a Gateway (192.168.0.1) ... " -NoNewline
if (Test-Connection -ComputerName 192.168.0.1 -Count 2 -Quiet) {
    Write-Host "OK" -ForegroundColor Green
    $Pass++
} else {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

# Ping a Firewall
Write-Host "Test: Ping a Firewall (192.168.0.253) ... " -NoNewline
if (Test-Connection -ComputerName 192.168.0.253 -Count 2 -Quiet) {
    Write-Host "OK" -ForegroundColor Green
    $Pass++
} else {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

# Ping a Internet
Write-Host "Test: Ping a Internet (8.8.8.8) ... " -NoNewline
if (Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet) {
    Write-Host "OK" -ForegroundColor Green
    $Pass++
} else {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

# Resolución DNS
Write-Host "Test: Resolución DNS (google.com) ... " -NoNewline
try {
    $dns = Resolve-DnsName google.com -ErrorAction Stop
    Write-Host "OK" -ForegroundColor Green
    $Pass++
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

Write-Host ""

Write-Host "2. ACCESO A DMZ" -ForegroundColor Yellow
Write-Host "---------------"

# Ping a DMZ
Write-Host "Test: Ping a Servidor DMZ (10.0.0.1) ... " -NoNewline
if (Test-Connection -ComputerName 10.0.0.1 -Count 2 -Quiet) {
    Write-Host "OK" -ForegroundColor Green
    $Pass++
} else {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

# HTTP a DMZ
Write-Host "Test: HTTP a Servidor DMZ ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri http://10.0.0.1 -TimeoutSec 5 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "OK (Status: $($response.StatusCode))" -ForegroundColor Green
        $Pass++
    } else {
        Write-Host "FAIL (Status: $($response.StatusCode))" -ForegroundColor Red
        $Fail++
    }
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

Write-Host ""

Write-Host "3. ACCESO A INTERNET" -ForegroundColor Yellow
Write-Host "--------------------"

# HTTP a Google
Write-Host "Test: HTTP a Google ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri http://www.google.com -TimeoutSec 5 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "OK" -ForegroundColor Green
        $Pass++
    } else {
        Write-Host "FAIL" -ForegroundColor Red
        $Fail++
    }
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

# HTTP a Wikipedia
Write-Host "Test: HTTP a Wikipedia ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri http://www.wikipedia.org -TimeoutSec 5 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "OK" -ForegroundColor Green
        $Pass++
    } else {
        Write-Host "FAIL" -ForegroundColor Red
        $Fail++
    }
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

Write-Host ""

Write-Host "4. CONTROL PARENTAL - BLOQUEO DE SITIOS +18" -ForegroundColor Yellow
Write-Host "--------------------------------------------"

# Lista de sitios a probar
$blockedSites = @("pornhub.com", "xvideos.com", "xnxx.com", "redtube.com")

foreach ($site in $blockedSites) {
    Write-Host "Test: Sitio bloqueado ($site) ... " -NoNewline
    try {
        $dnsResult = Resolve-DnsName $site -ErrorAction Stop
        $ip = $dnsResult[0].IPAddress
        if ($ip -eq "192.168.0.253" -or $ip -eq "192.168.0.254") {
            Write-Host "OK (redirigido a firewall)" -ForegroundColor Green
            $Pass++
        } else {
            Write-Host "WARNING (IP: $ip)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "OK (bloqueado)" -ForegroundColor Green
        $Pass++
    }
}

# Verificar sitios normales
Write-Host "Test: Sitio normal permitido (google.com) ... " -NoNewline
try {
    $response = Invoke-WebRequest -Uri http://www.google.com -TimeoutSec 5 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "OK" -ForegroundColor Green
        $Pass++
    } else {
        Write-Host "FAIL" -ForegroundColor Red
        $Fail++
    }
} catch {
    Write-Host "FAIL" -ForegroundColor Red
    $Fail++
}

Write-Host ""

Write-Host "5. INFORMACIÓN DEL SISTEMA" -ForegroundColor Yellow
Write-Host "---------------------------"
Write-Host "Configuración de red:"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"} | Format-Table IPAddress, InterfaceAlias -AutoSize
Write-Host "Gateway:"
Get-NetRoute -DestinationPrefix "0.0.0.0/0" | Format-Table NextHop, InterfaceAlias -AutoSize
Write-Host "Servidores DNS:"
Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike "*Loopback*"} | Format-Table InterfaceAlias, ServerAddresses -AutoSize

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  PRUEBAS COMPLETADAS: $Pass exitosas" -ForegroundColor Green
Write-Host "  PRUEBAS FALLIDAS: $Fail" -ForegroundColor Red
Write-Host "==========================================" -ForegroundColor Cyan

if ($Fail -eq 0) {
    Write-Host "TODAS LAS PRUEBAS PASARON" -ForegroundColor Green
    exit 0
} else {
    Write-Host "ALGUNAS PRUEBAS FALLARON" -ForegroundColor Red
    exit 1
}
