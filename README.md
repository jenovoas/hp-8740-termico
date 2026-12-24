# HP Pavilion Gaming 15-dk1xxx (board 8740): thermal control on CachyOS

WARNING: writes directly to the hardware (EC and /dev/mem). Board 8740 only, at your own risk.
AVISO: escribe directamente en el hardware. Solo placa 8740, bajo tu propio riesgo.

## Install / Instalar
    sudo bash arch/instalar-cachyos-rapl.sh           # 20 W RAPL limit (balanced profile)
    sudo bash arch/instalar-cachyos-rapl.sh --guard   # + fan control / control de ventiladores

## Uninstall / Desinstalar
    sudo systemctl disable --now thermal-fan-guard ifenix-cachyos-rapl
    sudo /usr/local/sbin/ifenix-cachyos-rapl restore
    sudo rm -f /etc/modules-load.d/ifenix-thermal-guard.conf

## Notes / Notas
- Tested: services active on CachyOS kernel 7.4.0-2. 20 W load tests were done on Debian 13.
- No fan RPM reading. Fan 1 capped at 50 (the right fan was heard stopping above that).
- Code comments are in Spanish.
