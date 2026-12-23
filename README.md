# tmux-session-menu

点击 tmux 状态栏左下角的 session 名，在状态栏上方弹出一个“上拉菜单”（`display-menu`），列出所有 session 供点击/按键切换。

- 单击 session 名 → 菜单弹出（点完不用一直按住鼠标）
- 鼠标移出菜单 → 不关闭
- 点条目 / 按数字键 / ↑↓ + Enter → 切换 session
- 点菜单外（含再点一次 session 名）→ 关闭
- `q` / `Esc` → 关闭

## 依赖

- tmux **>= 3.8**（3.8 修了菜单“鼠标移出就关闭”的 bug；3.5~3.7 用这个插件会一移出就关）
- bash

## 安装（TPM）

在 `~/.tmux.conf` 里：

```tmux
set -g @plugin 'sang/tmux-session-menu'
run '~/.tmux/plugins/tpm/tpm'
```

然后用 `prefix + I` 安装（本地已手动放到 `~/.tmux/plugins/tmux-session-menu/` 的话不会重新 clone）。

## 选项

```tmux
set -g @session-menu-key         'MouseUp1StatusLeft'  # 触发键（root 表，无需 prefix）
set -g @session-menu-title       ' sessions '           # 菜单标题
set -g @session-menu-x           '0'                    # x 位置：列号 / C / R / M
set -g @session-menu-y           'S'                    # y 位置：行号 / S=贴状态栏上方 / C / M
set -g @session-menu-marker      '* '                   # 当前 session 的前缀
set -g @session-menu-indent      '  '                   # 其他 session 的前缀（和 marker 等宽对齐）
set -g @session-menu-number-keys '1 2 3 4 5 6 7 8 9 0'  # 条目数字快捷键；设空串则不用数字键
```

关于触发键：默认绑在状态栏左侧区域的**鼠标松开**事件（`MouseUp1StatusLeft`）。
不用 `MouseDown1` 是因为：菜单在按下时就打开的话，这次点击的“松开”会被 tmux 当成“在菜单外松开”而立刻关掉菜单（表现成必须一直按住左键拖选）。

## 说明 / 坑

- **标记只用 ASCII**（默认 `* `）：有些终端把 `●` 这类 ambiguous-width 字符渲染成 2 列，而 tmux 按 1 列计算，会导致名字列和快捷键列错位。
- **菜单归属**：tmux 3.8 起菜单属于 window，脚本必须传 `-c <client_tty>` 和 `-t <pane>`，否则菜单可能显示到别的 session 上（看不见）。
- **socket**：脚本通过 `-S #{socket_path}` 连回同一个 server，非默认 socket（`-L`）也能用。
- tmux 3.8 删除了「命令提示符 Tab 补全候选菜单」这个上拉框（改为内联候选），与本插件的 `display-menu` 无关，`display-menu` 命令本身一直在。

## 文件

- `tmux-session-menu.tmux`：插件入口，读选项并绑定按键
- `scripts/session-menu.sh`：生成条目并调用 `tmux display-menu`
