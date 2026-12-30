#!/bin/bash

# 1. 修改默认后台管理 IP 为 192.168.10.1
sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate

# 2. 扫描官方 feeds 中所有 luci-app-* 插件，全部设为 =m (独立安装包)
find feeds/ -maxdepth 4 -name "Makefile" | grep "luci-app-" | while read makefile; do
  pkg_name=$(basename "$(dirname "$makefile")")
  echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
done

# 3. 扫描 package/ 目录下所有第三方自定义插件，全部设为 =m
find package/ -maxdepth 3 -name "Makefile" | while read makefile; do
  pkg_dir=$(dirname "$makefile")
  pkg_name=$(basename "$pkg_dir")
  if [[ "$pkg_dir" == package/luci-app-* ]] || [[ "$pkg_dir" == package/kenzok8-* ]]; then
    echo "CONFIG_PACKAGE_${pkg_name}=m" >> .config
  fi
done

# 4. 刷新依赖树（自动将所需依赖库和 kmod 驱动一并设为 =m）
make defconfig


# apk add --allow-untrusted /tmp/插件名称.apk
# immortalwrt-install
