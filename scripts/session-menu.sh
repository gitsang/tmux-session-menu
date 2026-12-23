#!/usr/bin/env bash
# Build and show the "pull-up" session menu (calls tmux display-menu).
#
# Usage: session-menu.sh [client_tty] [socket_path]
# Can also be run by hand: session-menu.sh
set -u

client="${1:-}"
sock="${2:-}"

if [ -n "$sock" ]; then
	T=(tmux -S "$sock")
else
	T=(tmux)
fi

get_option() { # <@option> <default>
	local value
	value="$("${T[@]}" show-option -gqv "$1" 2>/dev/null)"
	if [ -n "$value" ]; then
		printf '%s' "$value"
	else
		printf '%s' "$2"
	fi
}

title="$(get_option '@session-menu-title' ' sessions ')"
pos_x="$(get_option '@session-menu-x' '0')"
pos_y="$(get_option '@session-menu-y' 'S')"
marker="$(get_option '@session-menu-marker' '* ')"
indent="$(get_option '@session-menu-indent' '  ')"
num_keys="$(get_option '@session-menu-number-keys' '1 2 3 4 5 6 7 8 9 0')"
read -r -a keys <<<"$num_keys"

if [ -n "$client" ]; then
	c_args=(-c "$client")
	c_opt="-c '$client'"
else
	c_args=()
	c_opt=""
fi

# Current client's session / pane: display-menu needs -t to pick the right
# window (menus belong to a window since tmux 3.8).
cur="$("${T[@]}" display-message -p "${c_args[@]}" '#{client_session}' 2>/dev/null)"
pane="$("${T[@]}" display-message -p -t "=$cur:" '#{pane_id}' 2>/dev/null)"

args=()
i=0
while IFS= read -r s; do
	[ -n "$s" ] || continue
	# Menu item names and commands are expanded as tmux formats, so '#' must
	# be escaped to '##'.
	esc="${s//#/##}"
	if [ "$s" = "$cur" ]; then
		label="$marker$esc"
	else
		label="$indent$esc"
	fi
	key=""
	[ "$i" -lt "${#keys[@]}" ] && key="${keys[$i]}"
	args+=("$label" "$key" "switch-client $c_opt -t '=$esc'")
	i=$((i + 1))
done < <("${T[@]}" list-sessions -F '#{session_name}' 2>/dev/null)

[ "${#args[@]}" -gt 0 ] || exit 0

"${T[@]}" display-menu -M "${c_args[@]}" ${pane:+-t} ${pane:+"$pane"} \
	-T "$title" -x "$pos_x" -y "$pos_y" "${args[@]}"
