#!/usr/bin/env bash
# tmux-session-menu: click the session name at the left of the status line to
# open a pull-up menu for switching sessions.
# Sourced by TPM when tmux.conf is loaded.
#
# Options (set them in ~/.tmux.conf):
#   set -g @session-menu-key         'MouseUp1StatusLeft'  # trigger key (root table, no prefix)
#   set -g @session-menu-title       ' sessions '           # menu title
#   set -g @session-menu-x           '0'                    # menu x: column / C / R / M
#   set -g @session-menu-y           'S'                    # menu y: row / S = above status line / C / M
#   set -g @session-menu-marker      '* '                   # prefix for the current session
#   set -g @session-menu-indent      '  '                   # prefix for other sessions (same width as marker)
#   set -g @session-menu-number-keys '1 2 3 4 5 6 7 8 9 0'  # number shortcuts; empty string disables them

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

# Run asynchronously with run-shell -b so key processing is not blocked; pass
# socket_path so the script talks to the same server.
tmux bind-key -n "$key" run-shell -b "'$script' '#{client_tty}' '#{socket_path}'"
