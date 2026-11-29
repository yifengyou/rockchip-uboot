#!/bin/bash

set -ex

TIMESTAMP=$(date +%Y%m%d)

# clean
rm -rf release
mkdir -p release


# bdy-g98 overlay（单路 SPI）
rm -f uboot.img arch/arm/dts/rk3588-evb.dtb
sed -i "s#BDY G98 Compiled By yifengyou.*#BDY G98 Compiled By yifengyou v$(date +%Y.%m.%d-%H:%M:%S)\";#" bdy-g98/rk3588-evb.dts
cp -a bdy-g98/rk3588-evb.dts arch/arm/dts/rk3588-evb.dts
cp -a bdy-g98/rk3588_defconfig configs/rk3588_defconfig
cp -a bdy-g98/spl.c common/spl/spl.c

./make.sh rk3588

dtc -I dtb -O dts arch/arm/dts/rk3588-evb.dtb -o bdy-g98/bdy-g98-uboot.dts
fdtdump u-boot.dtb > bdy-g98/u-boot.dts
ls -alh bdy-g98/bdy-g98-uboot.dts bdy-g98/u-boot.dts

./make.sh loader
ls -alh rk3588_spl*.bin
mv rk3588_spl_loader_v1.21.114.bin release/rk3588_spl_loader_v1.21.114.bin

dd if=uboot.img of=release/uboot-bdy-g98.img bs=2M count=1
dumpimage -l release/uboot-bdy-g98.img
ls -alh release/uboot-bdy-g98.img
cp release/uboot-bdy-g98.img release/uboot-bdy-g98-${TIMESTAMP}.img

# show release
ls -alh release/*
sha256sum release/*

echo "All ok! All done!"
