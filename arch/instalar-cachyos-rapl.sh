#!/bin/bash
# CachyOS en HP 8740: RAPL de 20/20 W en balanced y guard opcional.
set -eu
[ "$(id -u)" -eq 0 ] || { echo "ejecutar con sudo" >&2; exit 1; }
. /etc/os-release
[ "${ID:-}" = cachyos ] && [ "$(cat /sys/class/dmi/id/board_name)" = 8740 ] ||
    { echo "se requiere CachyOS en HP 8740" >&2; exit 1; }

S="$(cd "$(dirname "$0")/../scripts" && pwd)"
UNIT=ifenix-cachyos-rapl.service
SERVICE=/etc/systemd/system/$UNIT
PROGRAM=/usr/local/sbin/ifenix-cachyos-rapl
case "$#:${1:-}" in
    0:) ;;
    1:--guard) ;;
    *) echo "uso: $0 [--guard]" >&2; exit 2 ;;
esac

if [ "${1:-}" = --guard ] && systemctl is-active --quiet nbfc_service; then
    echo "nbfc_service activo: compite por el EC" >&2
    exit 1
fi

if systemctl is-active --quiet ppd-power-limit.service ||
    systemctl is-enabled --quiet ppd-power-limit.service; then
    echo "ppd-power-limit.service ya gestiona RAPL" >&2
    exit 1
fi

# PPD puede estar activo por D-Bus aunque is-enabled devuelva disabled.
python3 "$S/ifenix-cachyos-rapl" backup
install -m 755 "$S/ifenix-cachyos-rapl" "$PROGRAM"
install -m 644 "$S/$UNIT" "$SERVICE"
systemctl daemon-reload
if ! systemctl enable "$UNIT" || ! systemctl restart "$UNIT" || ! "$PROGRAM" check; then
    systemctl disable --now "$UNIT"
    "$PROGRAM" restore
    exit 1
fi

if [ "${1:-}" = --guard ]; then
    modprobe ec_sys
    install -m 755 "$S/thermal-fan-guard" "$S/hp-fan-kick" /usr/local/sbin/
    install -m 644 "$S/thermal-fan-guard.service" /etc/systemd/system/
    printf 'ec_sys\n' > /etc/modules-load.d/ifenix-thermal-guard.conf
    systemctl daemon-reload
    systemctl enable --now thermal-fan-guard.service
fi
