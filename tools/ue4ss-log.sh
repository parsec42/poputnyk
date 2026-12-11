#!/usr/bin/env bash
# Follow the UE4SS log of the game PC over SSH (Windows OpenSSH + PowerShell), like tail -f.
# Keeps following when the game restarts and UE4SS starts a new log. Ctrl+C to stop.
#
# Usage: tools/ue4ss-log.sh [-p] <ssh-host>
#   -p   only lines from our mod ([Poputnyk]) and hot reloads
# The game folder can be overridden with GAME_DIR (Windows path).

set -euo pipefail

only_ours=0
if [[ "${1:-}" == "-p" ]]; then only_ours=1; shift; fi
host="${1:?usage: $0 [-p] <ssh-host>}"
game_dir="${GAME_DIR:-C:\\Program Files (x86)\\Steam\\steamapps\\common\\S.T.A.L.K.E.R. 2 Heart of Chornobyl}"

ps=$(cat <<PS
\$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
\$path = '${game_dir}\\Stalker2\\Binaries\\Win64\\ue4ss\\UE4SS.log'
\$pos = -1
# The SSH session process (parent of our shell). It is gone once SSH disconnects; without a
# terminal nothing else ends this loop, so it checks for that itself.
\$shell = (Get-CimInstance Win32_Process -Filter "ProcessId=\$PID").ParentProcessId
\$session = (Get-CimInstance Win32_Process -Filter "ProcessId=\$shell").ParentProcessId
while (Get-Process -Id \$session -ErrorAction SilentlyContinue) {
    if (Test-Path \$path) {
        \$len = (Get-Item \$path).Length
        if (\$pos -lt 0) { \$pos = [Math]::Max(0, \$len - 8192) }
        if (\$len -lt \$pos) { \$pos = 0; [Console]::Out.WriteLine('--- new UE4SS.log (game restarted) ---') }
        if (\$len -gt \$pos) {
            \$fs = [IO.File]::Open(\$path, 'Open', 'Read', 'ReadWrite, Delete')
            [void]\$fs.Seek(\$pos, 'Begin')
            \$sr = New-Object IO.StreamReader(\$fs)
            [Console]::Out.Write(\$sr.ReadToEnd())
            \$pos = \$fs.Position
            \$sr.Close()
            [Console]::Out.Flush()
        }
    }
    Start-Sleep -Milliseconds 500
}
PS
)
enc=$(printf '%s' "$ps" | iconv -t utf-16le | base64 -w0)

# No terminal (-tt would make Windows re-wrap long lines); sed drops the carriage returns.
ssh "$host" "powershell -NoProfile -NonInteractive -EncodedCommand $enc" \
    | sed -u -e 's/\r$//' \
    | if (( only_ours )); then
        grep --line-buffered -E '\[Poputnyk\]|Re-installing all mods|new UE4SS.log'
    else
        cat
    fi
