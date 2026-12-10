# Offline Vim Tools
Offline vim + tmux setup for machines where vim and tmux are all you have.

`Space` = leader. Type `:Keys` in vim to see every key, `:LspKeys` for LSP keys.

## Files / netrw
| Key | Does |
|---|---|
| `Space pv` | netrw file explorer |
| `Space ff` / `Ctrl-p` | fuzzy find: git files |
| `Space fa` / `Space pf` | fuzzy find: all files |
| `Space ps` | grep prompt, results in quickfix |
| `Ctrl-k` / `Ctrl-j` | next / prev quickfix hit |
| `Space a` | pin file |
| `Space 1`..`4` | jump to pinned file |
| `Ctrl-e` | edit pin list |

In netrw, the pickers search the directory netrw is showing.
In a picker: type, `Ctrl-n/p` move, `Enter` open, `Esc` cancel.

## Back to terminal
| Command | Does |
|---|---|
| `:btt` | suspend vim, shell `cd`s to the netrw dir |
| `btv` | back to the same vim |

## Editing
| Key | Does |
|---|---|
| `Ctrl-/` | comment / uncomment (line, selection, insert) |
| `Tab` / `Shift-Tab` | indent / dedent selection |
| `H` / `L` | move selection 1 char left / right |
| `J` / `K` (visual) | move selected lines down / up |
| `Space s` | replace word under cursor in file |
| `Space d` | delete without yanking |
| `Space p` (visual) | paste, keep register |
| `Space h` | clear search highlight |
| `Space u` | undo tree |
| `Space x` | `chmod +x` this file |
| `Ctrl-c` | Esc (insert mode) |

## Copy to desktop clipboard (works over ssh + tmux)
| Key | Does |
|---|---|
| `y` / `Ctrl-c` (visual) | yank + copy to desktop clipboard |
| `Space y` / `Y` | always copy |
| `Space cb` | copy as code block with `path:lines` |
| `Space cp` | copy `path:line` |
| `Space ca` | copy whole file |
| `:Copy cmd` | copy output of an Ex command |
| `Space n` | clean view (no line numbers) for mouse select |
| `clip` | shell: `cmd \| clip` |

Terminal must allow OSC 52 (iTerm2: "Applications in terminal may access clipboard").

## LSP (built-in, plain Vimscript)
Starts by itself if the server (clangd, pyright, gopls...) is installed.

| Key | Does |
|---|---|
| `gd` / `gD` | definition / declaration |
| `gy` / `gi` | type / implementation |
| `gr` | references |
| `K` | hover |
| `Space vrn` | rename |
| `Space vca` | code action |
| `Space vf` | format |
| `Space vo` | outline |
| `Space vws` | workspace symbol search |
| `[d` / `]d` | prev / next diagnostic |
| `Space vd` | diagnostics on this line |
| `Ctrl-t` | jump back |
| `Tab` (insert) | accept completion |
| `Ctrl-Space` | open completion |

Commands: `:LspStart` `:LspStop` `:LspRestart` `:LspStatus` `:LspDebug`

## Git
| Key | Does |
|---|---|
| `Space gs` | status: `s` stage, `u` unstage, `=` diff, `cc` commit, `dd` discard |
| `:Gdiff` `:Gblame` `:Glog` | diff / blame / log |

## Themes and background
| Do | Does |
|---|---|
| `F5` / `F6` | next / prev vim theme |
| `:Theme name` | pick vim theme |
| `theme` | shell: list / switch theme (tmux follows) |
| `termbg` | shell: list backgrounds |
| `termbg NAME` | set background |
| `termbg '#1a2b3c'` | any color |
| `termbg reset` | back to default |
| `termbg -a NAME` | whole window (in tmux, default is this pane) |

Themes: `night` `warm` `frost` `hc` `paper` `mono`
Dark backgrounds: `softgray` `gray` `ocean` `plum` `forest` `berry` `sunset`
Light backgrounds (use with `paper`): `cloud` `butter` `mint` `sky` `peach` `lavender`

## tmux
Prefix is `Ctrl-b`.

| Key | Does |
|---|---|
| `c` | new tab (keeps directory) |
| `%` / `"` | split side / below (keeps directory) |
| `h j k l` | move between panes |
| `H J K L` | resize pane |
| `Tab` | previous tab |
| `r` | reload config |
| `[` | copy mode: `v` select, `V` line, `y` copy |

Mouse on: click panes/tabs, drag borders, wheel scroll.

## Other
| Key | Does |
|---|---|
| `Ctrl-d` / `Ctrl-u` | half-page, cursor centered |
| `n` / `N` | next / prev match, centered |
| `:Tags` | build ctags (`gd` / `Ctrl-t` without LSP) |
| `:SynInfo` | highlight group under cursor |
| `Space R` | re-source tools.vim |

## Install
`./install.sh` (`--no-tools`, `--no-lsp` to skip modules). Re-run after `git pull`.
