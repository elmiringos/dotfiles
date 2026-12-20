#!/bin/bash
set -euo pipefail

source_dir="$(cd "$(dirname "$0")" && pwd)"
config="${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua"
mkdir -p "$(dirname "$config")"
if [[ ! "$config" -ef "$source_dir/init.lua" ]]; then
    if [[ -e "$config" || -L "$config" ]]; then
        echo "Existing Rex config left untouched at $config" >&2
        exit 1
    fi
    ln -s "$source_dir/init.lua" "$config"
fi

[[ $(uname -s) == Darwin ]] || exit 0
defaults write com.superlogical.rex Workspace.listSearchVimMotions -bool true
[[ ${1:-} != --offline ]] || exit 0

cli='/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex'
theme="$source_dir/iTerm2 Solarized Light"
"$cli" config check "$config" >/dev/null
"$cli" --autostart=false config reload
client=${REX_CLIENT:-}
if [[ -z "$client" ]]; then
    client=$("$cli" --autostart=false client ls | awk '/[[:space:]]app[[:space:]]/ {print $NF}')
fi
if [[ -z "$client" || "$client" == *$'\n'* ]]; then
    echo 'Open Rex.app with one connected app client or specify REX_CLIENT.' >&2
    exit 1
fi

apply_setting() {
    "$cli" -C "$client" do "client.setting.$1" "value=$2"
}

apply_setting terminal.typography.font 'Anonymous Pro'
apply_setting terminal.typography.style Bold
apply_setting terminal.typography.size 16
apply_setting interface.pane_padding.horizontal 5
apply_setting terminal.colors.display_p3 true
apply_setting terminal.cursor.style block
apply_setting terminal.cursor.blink off
apply_setting terminal.cursor.force true
apply_setting interface.appearance.scheme light
"$cli" -C "$client" do client.theme.import "path=$theme"
