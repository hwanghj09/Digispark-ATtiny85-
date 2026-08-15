@echo off
setlocal
title MAIN SYSTEM MONITOR
color 0A

set "TMPDIR=%TEMP%\sysmon_%RANDOM%"
mkdir "%TMPDIR%" >nul 2>&1

:: ============================================================
:: 1. SYSTEM INFORMATION / RESOURCE MONITOR
:: ============================================================

(
echo $Host.UI.RawUI.WindowTitle = "SYSTEM INFORMATION MONITOR"
echo $Host.UI.RawUI.ForegroundColor = "Green"
echo $Host.UI.RawUI.BackgroundColor = "Black"
echo.
echo while ^($true^) {
echo     Clear-Host
echo.
echo     $cpuInfo = Get-CimInstance Win32_Processor ^| Select-Object -First 1
echo     $os = Get-CimInstance Win32_OperatingSystem
echo     $computer = Get-CimInstance Win32_ComputerSystem
echo     $bios = Get-CimInstance Win32_BIOS
echo.
echo     $total = [math]::Round^($os.TotalVisibleMemorySize / 1MB, 2^)
echo     $free = [math]::Round^($os.FreePhysicalMemory / 1MB, 2^)
echo     $used = [math]::Round^($total - $free, 2^)
echo     $ramPercent = [math]::Round^(^($used / $total^) * 100, 1^)
echo.
echo     $cpuLoad = ^(Get-CimInstance Win32_Processor ^| Measure-Object LoadPercentage -Average^).Average
echo.
echo     $ipv4 = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object {
echo         $_.IPAddress -notlike "127.*" -and
echo         $_.IPAddress -notlike "169.254.*"
echo     } ^| Select-Object -First 1
echo.
echo     $adapter = Get-NetAdapter -Physical -ErrorAction SilentlyContinue ^| Where-Object {$_.Status -eq "Up"} ^| Select-Object -First 1
echo.
echo     $config = Get-NetIPConfiguration -ErrorAction SilentlyContinue ^| Where-Object {
echo         $_.IPv4Address -ne $null -and
echo         $_.NetAdapter.Status -eq "Up"
echo     } ^| Select-Object -First 1
echo.
echo     Write-Host "=========================================================================="
echo     Write-Host "                      SYSTEM INFORMATION MONITOR"
echo     Write-Host "=========================================================================="
echo     Write-Host ""
echo.
echo     Write-Host "[ BASIC SYSTEM INFORMATION ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo     Write-Host ^("TIME              : " + ^(Get-Date -Format "yyyy-MM-dd HH:mm:ss"^)^)
echo     Write-Host ^("COMPUTER NAME     : " + $env:COMPUTERNAME^)
echo     Write-Host ^("USER NAME         : " + $env:USERNAME^)
echo     Write-Host ^("DOMAIN            : " + $env:USERDOMAIN^)
echo     Write-Host ^("MANUFACTURER      : " + $computer.Manufacturer^)
echo     Write-Host ^("MODEL             : " + $computer.Model^)
echo     Write-Host ^("OS                : " + $os.Caption^)
echo     Write-Host ^("OS VERSION        : " + $os.Version^)
echo     Write-Host ^("OS BUILD          : " + $os.BuildNumber^)
echo     Write-Host ^("SYSTEM TYPE       : " + $computer.SystemType^)
echo     Write-Host ^("BIOS VERSION      : " + $bios.SMBIOSBIOSVersion^)
echo.
echo     Write-Host ""
echo     Write-Host "[ CPU / MEMORY ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo     Write-Host ^("CPU               : " + $cpuInfo.Name^)
echo     Write-Host ^("CPU CORES         : " + $cpuInfo.NumberOfCores^)
echo     Write-Host ^("LOGICAL CPU       : " + $cpuInfo.NumberOfLogicalProcessors^)
echo     Write-Host ^("CPU LOAD          : " + $cpuLoad + " %%"^)
echo     Write-Host ^("RAM USED          : " + $used + " GB / " + $total + " GB"^)
echo     Write-Host ^("RAM USAGE         : " + $ramPercent + " %%"^)
echo.
echo     Write-Host ""
echo     Write-Host "[ NETWORK INFORMATION ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     if ^($ipv4^) {
echo         Write-Host ^("IPv4 ADDRESS      : " + $ipv4.IPAddress^)
echo         Write-Host ^("PREFIX LENGTH     : " + $ipv4.PrefixLength^)
echo         Write-Host ^("INTERFACE         : " + $ipv4.InterfaceAlias^)
echo     }
echo.
echo     if ^($adapter^) {
echo         Write-Host ^("ADAPTER           : " + $adapter.Name^)
echo         Write-Host ^("MAC ADDRESS       : " + $adapter.MacAddress^)
echo         Write-Host ^("LINK SPEED        : " + $adapter.LinkSpeed^)
echo     }
echo.
echo     if ^($config^) {
echo         if ^($config.IPv4DefaultGateway^) {
echo             Write-Host ^("DEFAULT GATEWAY   : " + $config.IPv4DefaultGateway.NextHop^)
echo         }
echo.
echo         if ^($config.DnsServer.ServerAddresses^) {
echo             Write-Host ^("DNS SERVER        : " + ^($config.DnsServer.ServerAddresses -join ", "^)^)
echo         }
echo     }
echo.
echo     Write-Host ""
echo     Write-Host "[ TOP PROCESSES ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     Get-Process ^|
echo         Sort-Object WorkingSet64 -Descending ^|
echo         Select-Object -First 10 Id,ProcessName,@{N="RAM(MB)";E={[math]::Round^($_.WorkingSet64 / 1MB,1^)}} ^|
echo         Format-Table -AutoSize
echo.
echo     Write-Host "[ SYSTEM EVENT STREAM ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     1..5 ^| ForEach-Object {
echo         $addr = "{0:X8}" -f ^(Get-Random^)
echo         $pid2 = Get-Random -Minimum 1000 -Maximum 32000
echo         $thread = Get-Random -Minimum 10 -Maximum 800
echo         $page = Get-Random -Minimum 1000 -Maximum 9999
echo.
echo         Write-Host ^("[" + ^(Get-Date -Format "HH:mm:ss.fff"^) + "] KERNEL PID=" + $pid2 + " THREAD=" + $thread + " PAGE=" + $page + " ADDR=0x" + $addr + " STATUS=OK"^)
echo     }
echo.
echo     Start-Sleep -Seconds 3
echo }
) > "%TMPDIR%\resource.ps1"

:: ============================================================
:: 2. NETWORK INSPECTOR
:: ============================================================

(
echo $Host.UI.RawUI.WindowTitle = "NETWORK INSPECTOR"
echo $Host.UI.RawUI.ForegroundColor = "Green"
echo $Host.UI.RawUI.BackgroundColor = "Black"
echo.
echo while ^($true^) {
echo     Clear-Host
echo.
echo     Write-Host "=========================================================================="
echo     Write-Host "                           NETWORK INSPECTOR"
echo     Write-Host "=========================================================================="
echo     Write-Host ""
echo.
echo     Write-Host "[ ACTIVE NETWORK INTERFACES ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     Get-NetIPConfiguration -ErrorAction SilentlyContinue ^|
echo         Where-Object {$_.IPv4Address -ne $null} ^|
echo         Select-Object InterfaceAlias,
echo             @{N="IPv4";E={$_.IPv4Address.IPAddress}},
echo             @{N="Gateway";E={$_.IPv4DefaultGateway.NextHop}} ^|
echo         Format-Table -AutoSize
echo.
echo     Write-Host "[ PHYSICAL ADAPTERS ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     Get-NetAdapter -Physical -ErrorAction SilentlyContinue ^|
echo         Where-Object {$_.Status -eq "Up"} ^|
echo         Select-Object Name,InterfaceDescription,MacAddress,LinkSpeed,Status ^|
echo         Format-Table -AutoSize
echo.
echo     Write-Host "[ ACTIVE TCP CONNECTIONS ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     Get-NetTCPConnection -State Established -ErrorAction SilentlyContinue ^|
echo         Select-Object -First 12 LocalAddress,LocalPort,RemoteAddress,RemotePort,State ^|
echo         Format-Table -AutoSize
echo.
echo     Write-Host "[ FAKE PACKET STREAM ]"
echo     Write-Host "--------------------------------------------------------------------------"
echo.
echo     1..15 ^| ForEach-Object {
echo         $src = "192.168.$^(Get-Random -Minimum 0 -Maximum 255^).$^(Get-Random -Minimum 2 -Maximum 254^)"
echo         $dst = "10.$^(Get-Random -Minimum 0 -Maximum 255^).$^(Get-Random -Minimum 0 -Maximum 255^).$^(Get-Random -Minimum 2 -Maximum 254^)"
echo.
echo         $port1 = Get-Random -Minimum 1024 -Maximum 65535
echo         $port2 = Get-Random -Minimum 20 -Maximum 9000
echo         $len = Get-Random -Minimum 64 -Maximum 1500
echo         $seq = Get-Random -Minimum 100000 -Maximum 999999
echo.
echo         $proto = Get-Random -InputObject @^("TCP","UDP","TLS","QUIC","HTTP2","SSH"^)
echo.
echo         Write-Host ^("[" + ^(Get-Date -Format "HH:mm:ss.fff"^) + "] " + $proto + " " + $src + ":" + $port1 + " -^> " + $dst + ":" + $port2 + " LEN=" + $len + " SEQ=" + $seq + " CRC=OK"^)
echo.
echo         Start-Sleep -Milliseconds 70
echo     }
echo.
echo     Write-Host ""
echo     Write-Host ^("[ROUTER] TABLE HASH = 0x" + ^("{0:X8}" -f ^(Get-Random^)^)^)
echo     Write-Host ^("[DNS] CACHE ENTRIES = " + ^(Get-Random -Minimum 100 -Maximum 3000^)^)
echo     Write-Host ^("[SOCKET] ACTIVE = " + ^(Get-Random -Minimum 20 -Maximum 500^)^)
echo     Write-Host "[NETWORK] SYNCHRONIZATION OK"
echo.
echo     Start-Sleep -Seconds 2
echo }
) > "%TMPDIR%\network.ps1"

:: ============================================================
:: 3. CODE BUILD TERMINAL
:: ============================================================

(
echo $Host.UI.RawUI.WindowTitle = "CODE BUILD TERMINAL"
echo $Host.UI.RawUI.ForegroundColor = "Green"
echo $Host.UI.RawUI.BackgroundColor = "Black"
echo.
echo $java = @^(
echo     "import java.util.*;",
echo     "",
echo     "public class Main {",
echo     "    public static void main(String[] args) {",
echo     "        int[] buffer = new int[256];",
echo     "",
echo     "        for (int i = 0; i ^< buffer.length; i++) {",
echo     "            buffer[i] = (i * 31) ^^^ 0x5A;",
echo     "        }",
echo     "",
echo     "        long checksum = 0;",
echo     "        for (int value : buffer) {",
echo     "            checksum += value;",
echo     "        }",
echo     "",
echo     "        System.out.println(""SYSTEM READY"");",
echo     "        System.out.println(checksum);",
echo     "    }",
echo     "}"
echo ^)
echo.
echo $c = @^(
echo     "#include ^<stdio.h^>",
echo     "#include ^<stdint.h^>",
echo     "#include ^<stdlib.h^>",
echo     "",
echo     "int main(void) {",
echo     "    uint32_t memory[128];",
echo     "    uint32_t checksum = 0;",
echo     "",
echo     "    for (int i = 0; i ^< 128; i++) {",
echo     "        memory[i] = (i * 2654435761u) ^^^ 0xA5A5A5A5;",
echo     "        checksum += memory[i];",
echo     "    }",
echo     "",
echo     "    printf(""kernel initialized\n"");",
echo     "    printf(""checksum: %%u\n"", checksum);",
echo     "",
echo     "    return 0;",
echo     "}"
echo ^)
echo.
echo $python = @^(
echo     "import random",
echo     "import time",
echo     "import hashlib",
echo     "",
echo     "def process_packet(packet):",
echo     "    checksum = sum(packet) & 0xffff",
echo     "    return checksum",
echo     "",
echo     "def build_hash(data):",
echo     "    raw = bytes(data)",
echo     "    return hashlib.sha256(raw).hexdigest()",
echo     "",
echo     "data = [random.randint(0,255) for _ in range(64)]",
echo     "checksum = process_packet(data)",
echo     "",
echo     "print('checksum =', checksum)",
echo     "print('hash =', build_hash(data))"
echo ^)
echo.
echo while ^($true^) {
echo     Clear-Host
echo.
echo     Write-Host "=========================================================================="
echo     Write-Host "                            CODE BUILD TERMINAL"
echo     Write-Host "=========================================================================="
echo     Write-Host ""
echo.
echo     $lang = Get-Random -InputObject @^("JAVA","C","PYTHON"^)
echo.
echo     Write-Host ^("[LANGUAGE] " + $lang^)
echo     Write-Host ^("[SESSION] 0x" + ^("{0:X8}" -f ^(Get-Random^)^)^)
echo     Write-Host ^("[HOST] " + $env:COMPUTERNAME^)
echo     Write-Host ^("[USER] " + $env:USERNAME^)
echo     Write-Host ""
echo.
echo     if ^($lang -eq "JAVA"^) {
echo         $code = $java
echo         $cmd = "javac Main.java"
echo         $result = "JVM BYTECODE GENERATED"
echo     }
echo     elseif ^($lang -eq "C"^) {
echo         $code = $c
echo         $cmd = "gcc main.c -O2 -Wall -o kernel.exe"
echo         $result = "LINK SUCCESS"
echo     }
echo     else {
echo         $code = $python
echo         $cmd = "python main.py"
echo         $result = "PYTHON RUNTIME ACTIVE"
echo     }
echo.
echo     foreach ^($line in $code^) {
echo         Write-Host $line
echo         Start-Sleep -Milliseconds 75
echo     }
echo.
echo     Write-Host ""
echo     Write-Host ^("> " + $cmd^)
echo.
echo     Start-Sleep -Milliseconds 500
echo     Write-Host "[COMPILER] scanning source files..."
echo     Start-Sleep -Milliseconds 250
echo     Write-Host "[COMPILER] parsing syntax tree..."
echo     Start-Sleep -Milliseconds 250
echo     Write-Host "[COMPILER] resolving symbols..."
echo     Start-Sleep -Milliseconds 250
echo     Write-Host "[COMPILER] optimizing code..."
echo     Start-Sleep -Milliseconds 250
echo     Write-Host "[LINKER] resolving external references..."
echo     Start-Sleep -Milliseconds 250
echo.
echo     Write-Host ^("[BUILD] " + $result^)
echo     Write-Host ^("[PROCESS ID] " + ^(Get-Random -Minimum 1000 -Maximum 32000^)^)
echo     Write-Host ^("[OBJECT FILES] " + ^(Get-Random -Minimum 4 -Maximum 80^)^)
echo     Write-Host ^("[SYMBOLS] " + ^(Get-Random -Minimum 100 -Maximum 8000^)^)
echo     Write-Host ^("[MEMORY PAGES] " + ^(Get-Random -Minimum 50 -Maximum 2000^)^)
echo     Write-Host ^("[BUILD HASH] 0x" + ^("{0:X8}" -f ^(Get-Random^)^)^)
echo     Write-Host ^("[ENTRY POINT] 0x" + ^("{0:X8}" -f ^(Get-Random^)^)^)
echo     Write-Host "[STATUS] BUILD SUCCESS"
echo.
echo     Start-Sleep -Seconds 4
echo }
) > "%TMPDIR%\code.ps1"

:: ============================================================
:: RUN
:: ============================================================

start "SYSTEM INFORMATION MONITOR" powershell.exe -NoLogo -NoExit -ExecutionPolicy Bypass -File "%TMPDIR%\resource.ps1"
start "NETWORK INSPECTOR" powershell.exe -NoLogo -NoExit -ExecutionPolicy Bypass -File "%TMPDIR%\network.ps1"
start "CODE BUILD TERMINAL" powershell.exe -NoLogo -NoExit -ExecutionPolicy Bypass -File "%TMPDIR%\code.ps1"

exit
