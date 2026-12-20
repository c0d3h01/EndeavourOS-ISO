#!/usr/bin/env bash

# add date to wallpaper
cp airootfs/root/livewall.png airootfs/root/livewall-original.png

magick airootfs/root/livewall-original.png \
  -density 72 \
  -font "DejaVu-Sans" \
  -pointsize 12 \
  -fill white \
  -gravity NorthEast \
  -annotate +10+10 "$(date '+%Y-%m-%d')" \
  airootfs/root/livewall.png

# Get wallpaper for installed system
wget -qN --show-progress -P "airootfs/root/" "https://raw.githubusercontent.com/endeavouros-team/Branding/master/backgrounds/endeavouros-wallpaper.png"

# Get Community Editions GUI into the ISO
wget -qN --show-progress -P "airootfs/usr/bin/" "https://raw.githubusercontent.com/EndeavourOS-Community-Editions/editions-list/refs/heads/main/editions"


# Make sure build scripts are executable
chmod +x "./"{"mkarchiso","run_before_squashfs.sh"}

# uncomment to comment calamares package in packages.x86_64 in case you use local build of it
[ -n "$(ls airootfs/root/packages/*calamares* 2>/dev/null)" ] && sed -i '/calamares/ s/^/#/' packages.x86_64


get_pkg() {
    # Sync package databases into a throwaway DBPath (like checkupdates does), so
    # this step never leaves the host's own sync DBs newer than its installed
    # packages (partial upgrade). The host's local DB is linked in, so packages
    # already installed on the host are not downloaded as dependencies.
    local host_db tmp_db rc
    host_db="$(pacman-conf DBPath)" || return 1
    host_db="${host_db%/}"
    tmp_db="$(mktemp -d)" || return 1
    chmod 755 "$tmp_db"    # pacman's DownloadUser (alpm) must reach $tmp_db/sync
    ln -s "$host_db/local" "$tmp_db/local"

    sudo rm -rf /tmp/pkg-cache \
    && sudo mkdir -p /tmp/pkg-cache \
    && sudo pacman -Syw "$1" --dbpath "$tmp_db" --logfile /dev/null --cachedir /tmp/pkg-cache --noconfirm \
    && sudo cp /tmp/pkg-cache/*.pkg.tar.zst airootfs/root/packages/ \
    && sudo chown "$USER:$USER" "airootfs/root/packages/"*".pkg.tar"*
    rc=$?

    sudo rm -rf "$tmp_db"    # removes the "local" link only, not the host DB
    return "$rc"
}

get_pkg "eos-settings-plasma"

# Build liveuser skel
cd "airootfs/root/endeavouros-skel-liveuser" || exit 1
makepkg -f
