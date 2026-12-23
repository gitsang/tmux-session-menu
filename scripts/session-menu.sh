#!/usr/bin/env bash
# 生成并显示“上拉 session 菜单”（调用 tmux display-menu）。
#
# 用法: session-menu.sh [client_tty] [socket_path]
# 直接手动跑也可以: session-menu.sh            # 需要在一个 tmux 客户端里，或 -c 参数能找到客户端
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

# 当前 client 所在的 session / pane：display-menu 在 3.8+ 需要 -t 定位到正确窗口
cur="$("${T[@]}" display-message -p "${c_args[@]}" '#{client_session}' 2>/dev/null)"
pane="$("${T[@]}" display-message -p -t "=$cur:" '#{pane_id}' 2>/dev/null)"

args=()
i=0
while IFS= read -r s; do
	[ -n "$s" ] || continue
	# 菜单条目名和命令都会被当作 tmux 格式展开，所以 '#' 需要转义成 '##'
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
