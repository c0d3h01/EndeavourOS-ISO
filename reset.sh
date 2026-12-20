#!/bin/sh
# Revert the working tree to its pre-build state (undo prepare.sh + mkarchiso output)
rm -rf "work" "out"
rm -f airootfs/root/packages/*.pkg.tar.zst
rm -f airootfs/root/packages/*.pkg.tar.zst.sig
rm -rf airootfs/root/endeavouros-skel-liveuser/pkg
rm -f airootfs/root/endeavouros-wallpaper.png
rm -f airootfs/root/endeavouros-skel-liveuser/*.pkg.tar.zst
rm -f airootfs/usr/bin/editions
rm -rf airootfs/etc/pacman.d/
rm -f eosiso*.log
[ -f airootfs/root/livewall-original.png ] && mv airootfs/root/livewall-original.png airootfs/root/livewall.png
exit 0
