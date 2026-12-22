#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# tty1 -> Hyprland. Other TTYs stay plain shells (debugging escape hatch). The
# terminal itself decides: tmux panes inherit XDG_VTNR=1.
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = /dev/tty1 ]; then
	exec start-hyprland
fi
