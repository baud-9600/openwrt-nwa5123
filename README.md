# OpenWrt support for the Zyxel NWA5123-AC

Out-of-tree OpenWrt patches for the Zyxel NWA5123-AC access point.

Hardware: Qualcomm Atheros AR9344 (MIPS 74Kc, 560 MHz), 128 MB DDR2,
two 16 MB SPI NOR chips (macronix), AR9340 2.4 GHz, QCA988X on PCIe for
5 GHz, AR8035 GbE PHY. Zyxel's locked ZLD bootbase only boots kernels in
its "deadbeaf" container, and only from the slot its sticky `bootImage`
flag points at; the second flash chip is not memory-mapped.

The patches add a device tree, the image recipe with the deadbeaf
container (`mkdeadbeaf`), an OKLI loader that can read the second SPI
chip and boot the newer uImage slot, and sysupgrade support that writes
the inactive slot and flips the flag.

## Contents

```
patches/   7 patches against OpenWrt main (b2ea590e, 2026-11)
scripts/   build.sh - fetch that tree, apply the patches
```

There is no OpenWrt source tree in this repo.

## Build

```sh
./scripts/build.sh                 # -> ./openwrt with the patches applied
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
make menuconfig                    # Target: Atheros ath79
                                   # Subtarget: Generic
                                   # Profile: Zyxel NWA5123-AC
make -j"$(nproc)"
```

Images land in `openwrt/bin/targets/ath79/generic/`.

## Flash layout (summary)

```
CS0: u-boot | zy-image0 | firmware2 | zy-conf | zy-mrd | ... | art
CS1: reserve | zy-image1-loader (deadbeaf + OKLI) | firmware (kernel+rootfs)
```

The OKLI stub decompresses the kernel from CS1 (or CS0 as fallback) into
RAM; sysupgrade always writes the slot that is not currently booted and
mirrors it on first boot.

## Status

Tested on hardware: boots from either slot, dual-slot sysupgrade works.
Derived from the 12-commit branch `zyxel-nwa5123-ac` of
`baud-9600/openwrt-nwa5123`; not merged upstream.

## License

GPL-2.0, same as OpenWrt.
