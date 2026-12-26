#!/bin/sh
set -e

# ==============================================================================
# Installer for sqm-calibrate
# https://github.com/DarkSailas/openwrt-sqm-calibrate
# ==============================================================================

echo "=========================================================="
echo ">>> Installing sqm-calibrate on OpenWrt..."
echo "=========================================================="

REPO_BASE="https://raw.githubusercontent.com/DarkSailas/openwrt-sqm-calibrate/main"

# 1. Check dependencies
echo ">>> [1/3] Checking dependencies..."
command -v curl >/dev/null 2>&1 || { echo "curl is required"; exit 1; }
[ -x /usr/lib/sqoscripts/lib/tc-sqos ] || [ -n "$(uci -q get sqm.wan.qdisc)" ] || {
    echo "sqm-scripts (uci config 'sqm') is required"; exit 1; }

# 2. Install files
echo ">>> [2/3] Installing files..."
curl -sSL "$REPO_BASE/root/usr/sbin/sqm-calibrate" -o /usr/sbin/sqm-calibrate.new
curl -sSL "$REPO_BASE/root/etc/init.d/sqm-calibrate" -o /etc/init.d/sqm-calibrate.new
sh -n /usr/sbin/sqm-calibrate.new
chmod 755 /usr/sbin/sqm-calibrate.new /etc/init.d/sqm-calibrate.new
[ -f /usr/sbin/sqm-calibrate ] && cp -p /usr/sbin/sqm-calibrate /usr/sbin/sqm-calibrate.bak || true
mv -f /usr/sbin/sqm-calibrate.new /usr/sbin/sqm-calibrate
mv -f /etc/init.d/sqm-calibrate.new /etc/init.d/sqm-calibrate

# 3. Enable the boot service
echo ">>> [3/3] Enabling service..."
/etc/init.d/sqm-calibrate enable

echo "=========================================================="
echo ">>> Installation completed successfully!"
echo "Calibration runs once per boot when WAN is idle."
echo "Try it now: sqm-calibrate check"
echo "=========================================================="
