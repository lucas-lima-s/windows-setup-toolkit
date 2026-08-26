@echo off
:: ============================================================
:: Configures Cloudflare Family DNS (1.1.1.2 / 1.0.0.2)
:: Blocks malware. Audited no-log provider, #1 in global speed
:: benchmarks. Applies to ALL active interfaces (Ethernet + Wi-Fi).
::
:: VARIANTS (uncomment the set you want):
::   1.1.1.1 / 1.0.0.1   = plain Cloudflare (no filtering)
::   1.1.1.2 / 1.0.0.2   = Cloudflare Family (blocks malware)  <-- DEFAULT
::   1.1.1.3 / 1.0.0.3   = Cloudflare Family (malware + adult content)
::   9.9.9.9 / 149.112.112.112 = Quad9 (Switzerland, threat intel)
::   94.140.14.14 / 94.140.15.15 = AdGuard (blocks ads/tracking)
:: ============================================================

set "DNS1=1.1.1.2"
set "DNS2=1.0.0.2"
set "DNS_NAME=Cloudflare Family (malware filter)"

echo Configuring DNS: %DNS_NAME%  (%DNS1% / %DNS2%)
echo.

:: Find active (Connected) interfaces and set a static DNS
for /f "tokens=*" %%i in ('netsh interface show interface ^| findstr "Connected"') do (
    for /f "tokens=4*" %%a in ("%%i") do (
        echo  -^> Interface "%%a %%b"
        netsh interface ipv4 set dnsservers name="%%a %%b" static %DNS1% primary validate=no >nul
        netsh interface ipv4 add dnsservers name="%%a %%b" %DNS2% index=2 validate=no >nul
    )
)

echo.
echo Enabling DNS-over-HTTPS (DoH) for Cloudflare...
netsh dns add encryption server=%DNS1% dohtemplate=https://cloudflare-dns.com/dns-query autoupgrade=yes udpfallback=no >nul 2>&1
netsh dns add encryption server=%DNS2% dohtemplate=https://cloudflare-dns.com/dns-query autoupgrade=yes udpfallback=no >nul 2>&1

echo.
echo Verifying configured DNS:
ipconfig /all | findstr "DNS Servers"

echo.
echo Done. Test with: nslookup cloudflare.com
echo Revert with: netsh interface ipv4 set dnsservers "Interface Name" source=dhcp
