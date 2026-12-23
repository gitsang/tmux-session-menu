#!/usr/bin/env bash
# tmux-session-menu: 点击状态栏左下角 session 名 → 上拉菜单切换 session
# 由 TPM 在 source tmux.conf 时执行。
#
# 可配置项（写在 ~/.tmux.conf）：
#   set -g @session-menu-key      'MouseUp1StatusLeft'   # 触发键（root 表，无需 prefix）
#   set -g @session-menu-title    ' sessions '            # 菜单标题
#   set -g @session-menu-x        '0'                     # 菜单 x 位置（列 / C / R / M）
#   set -g @session-menu-y        'S'                     # 菜单 y 位置（行 / S=状态栏上方 / C / M）
#   set -g @session-menu-marker   '* '                    # 当前 session 前缀
#   set -g @session-menu-indent   '  '                    # 其他 session 前缀（宽度与 marker 对齐）
#   set -g @session-menu-number-keys '1 2 3 4 5 6 7 8 9 0' # 条目数字快捷键，留空则不用数字键

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

get_option() { # <@option> <default>
	local value
	value="$(tmux show-option -gqv "$1")"
	if [ -n "$value" ]; then
		printf '%s' "$value"
	else
		printf '%s' "$2"
	fi
}

key="$(get_option '@session-menu-key' 'MouseUp1StatusLeft')"
script="$CURRENT_DIR/scripts/session-menu.sh"

# 用 run-shell -b 异步执行，避免阻塞 key 处理；socket_path 让脚本连到同一个 server
tmux bind-key -n "$key" run-shell -b "'$script' '#{client_tty}' '#{socket_path}'"
