#!/data/data/com.termux/files/usr/bin/bash
# Run inside Termux from the extracted PeakCut folder.
set -eu
cd "$(dirname "$0")/.."
app_dir=$(pwd -P)
pkg install -y proot-distro
if ! proot-distro login peakcut -- true >/dev/null 2>&1; then
    proot-distro install python:3.11-slim-bookworm --name peakcut
fi
proot-distro login --bind "$app_dir:/opt/peakcut" peakcut -- /bin/sh -ec '
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y --no-install-recommends ffmpeg libsndfile1 libgomp1 ca-certificates
    cd /opt/peakcut
    python -m venv /opt/peakcut-venv
    /opt/peakcut-venv/bin/python -m pip install --no-cache-dir -r requirements.txt
    /opt/peakcut-venv/bin/python -m studio.fetch_model en
'
exec bash "$app_dir/android/start.sh"
