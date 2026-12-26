id
echo "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
ls -ld /run/user/$(id -u)

systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service
systemctl --user status pipewire pipewire-pulse wireplumber --no-pager

pactl info | grep -E "Server Name|Default Sink"
wpctl get-volume @DEFAULT_AUDIO_SINK@

echo "$XDG_RUNTIME_DIR"

loginctl list-sessions
