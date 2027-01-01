#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
sed -i 's/192.168.1.1/192.168.1.253/g' package/base-files/files/bin/config_generate

#sin-box latest version
git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall-packages /tmp/passwall-packages
rm -rf feeds/packages/net/sing-box
cp -rf /tmp/passwall-packages/sing-box feeds/packages/net/sing-box
rm -rf /tmp/passwall-packages

# Modify the revision number at the end of "Status -> Overview -> Firmware Version" in the web backend by appending the date (in Beijing Time)
sed -i "s/%R/%R ($(TZ='Asia/Shanghai' date +"%Y.%m.%d"))/g" package/base-files/files/etc/openwrt_release

# Modify the welcome screen banner for SSH logins
sed -i "s/%D %V, %C/%D %V, %C (Built on $(TZ='Asia/Shanghai' date +"%Y.%m.%d"))/g" package/base-files/files/etc/banner

#Lock the time zone to Shanghai and configure multiple candidate domestic/commonly used NTP servers
sed -i "s/timezone='.*'/timezone='CST-8'/g" package/base-files/files/bin/config_generate
sed -i "s/zonename='.*'/zonename='Asia\/Shanghai'/g" package/base-files/files/bin/config_generate


# Add custom NTP servers
cat << 'EOF' > package/base-files/files/etc/uci-defaults/99-custom-ntp
uci set system.ntp.enabled='1'
uci set system.ntp.enable_server='1'
uci set system.ntp.use_dhcp='1'
uci delete system.ntp.server 2>/dev/null
uci add_list system.ntp.server='ntp1.aliyun.com'
uci add_list system.ntp.server='ntp.tencent.com'
uci add_list system.ntp.server='ntp.ntsc.ac.cn'
uci add_list system.ntp.server='time.apple.com'
uci commit system
exit 0
EOF
chmod +x package/base-files/files/etc/uci-defaults/99-custom-ntp                                                                                         
                                                                                                                                                             
# 修复 HomeProxy 在新版 LuCI 下的 getIPHints 报错 (#683)
find feeds/ package/ -path "*homeproxy*/htdocs/luci-static/resources/view/homeproxy/client.js" -exec sed -i 's/hosts = data\[2\]?.hosts/hosts = typeof data[2]?.getIPHints === "function" ? data[2] : data[2]?.hosts/g; s/hosts=data\[2\]?.hosts/hosts=typeof data[2]?.getIPHints==="function"?data[2]:data[2]?.hosts/g' {} +
