#!/usr/bin/env bash
set -euo pipefail
umask 077

feature_dir=$(cd -- "$(dirname -- "$0")" && pwd)
repo_dir=$(cd -- "$feature_dir/../../.." && pwd)
config_dir="$HOME/.config/quickshell-icloud"
data_dir="$HOME/.local/share/quickshell-icloud"
unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

mkdir -p "$config_dir" "$data_dir/calendars" "$unit_dir"
chmod 700 "$config_dir" "$data_dir"
# Keep the clients available to both the timer and a standalone Quickshell session.
for package in vdirsyncer khal; do
    nix build --option substituters 'https://cache.nixos.org' --inputs-from "$repo_dir" --out-link "$data_dir/$package" "nixpkgs#$package"
done

previous_account=""
if [[ -f "$config_dir/account" ]]; then
    IFS= read -r previous_account < "$config_dir/account"
fi
read -r -p "Apple Account email${previous_account:+ [$previous_account]}: " account
account=${account:-$previous_account}
[[ -n "$account" ]] || { echo "An Apple Account email is required." >&2; exit 1; }
if [[ -e "$data_dir/last-sync" && "$account" != "$previous_account" ]]; then
    echo "This calendar cache belongs to $previous_account. Use that account to refresh it." >&2
    exit 1
fi
read -r -s -p "Apple app-specific password: " password
echo
[[ -n "$password" ]] || { echo "An app-specific password is required." >&2; exit 1; }
printf '%s\n' "$account" > "$config_dir/account"
printf '%s\n' "$password" > "$config_dir/app-password"
unset password
chmod 600 "$config_dir"/{account,app-password}
install -m 600 "$feature_dir"/icloud/{vdirsyncer,khal}.conf "$config_dir/"

"$data_dir/vdirsyncer/bin/vdirsyncer" -c "$config_dir/vdirsyncer.conf" discover icloud
install -m 644 "$feature_dir"/icloud/island-icloud.{service,timer} "$unit_dir/"
systemctl --user daemon-reload
systemctl --user start island-icloud.service
systemctl --user enable --now island-icloud.timer
echo "iCloud calendars synced. Hover over the island and click a date to see its events."
