#!/data/data/com.termux/files/usr/bin/bash
set -eu
cd "$(dirname "$0")/.."
app_dir=$(pwd -P)
address=http://127.0.0.1:8767
if curl -fsS --max-time 2 "$address/healthz" >/dev/null 2>&1; then
    termux-open-url "$address/app"
    exit 0
fi
# Open the dashboard when startup finishes. Keep the server in the foreground
# so Termux can show failures and Ctrl+C can stop it.
(
    for ((attempt=0; attempt<90; attempt++)); do
        if curl -fsS --max-time 2 "$address/healthz" >/dev/null 2>&1; then
            termux-open-url "$address/app"
            exit
        fi
        sleep 1
    done
) &
opener=$!
trap 'kill "$opener" 2>/dev/null || true' EXIT
proot-distro login --bind "$app_dir:/opt/peakcut" peakcut -- /bin/sh -ec '
    cd /opt/peakcut
    export PEAKCUT_HOST=127.0.0.1 PEAKCUT_PORT=8767 PEAKCUT_PUBLIC_URL=http://127.0.0.1:8767
    export PEAKCUT_JOB_WORKERS=1 PEAKCUT_LIVE_RENDER_WORKERS=1 PEAKCUT_ASR_COPIES=1
    export PEAKCUT_ASR_THREADS=2 PEAKCUT_UPDATE_CHECK=0 PEAKCUT_AI_PROVIDER=gemini
    exec /opt/peakcut-venv/bin/python -m studio.server
'
