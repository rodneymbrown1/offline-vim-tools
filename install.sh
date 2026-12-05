#!/usr/bin/env bash
# compliant-vim installer. Run from any directory, as often as you like
# (for example after every `git pull`).
#
#   ./install.sh               ~/.vimrc <- vimrc (pasted) + sources ~/.vim/tools.vim, ~/.vim/lsp.vim
#                              ~/.bashrc <- bashrc.sh
#                              ~/.zshrc <- zshrc.sh (only if zsh is your shell or ~/.zshrc exists)
#   ./install.sh --all         also:      ~/.tmux.conf <- tmux.conf
#   ./install.sh --no-tools    leave out tools.vim (colors only)
#   ./install.sh --no-lsp      leave out vim/lsp.vim (the language-server client, on by
#                              default: it starts a server when you open a file it supports)
#   ./install.sh --uninstall   remove the managed blocks from those files
#   ./install.sh --dry-run     show what would change, write nothing
#
# How it works: the repo's files are copied into a marked block inside each
# target, except tools.vim and lsp.vim, which are copied to ~/.vim/ and sourced
# from the block. Everything outside the block is left alone. Running again replaces
# the block with the current repo content. If a target changes, the old
# version is saved next to it as <file>.bak. No network, no sudo.

set -u

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd) || exit 1
DEST=${HOME:?HOME is not set}

all=0; tools=1; lsp=1; uninstall=0; dry=0
for a in "$@"; do
  case $a in
    --all)       all=1 ;;
    --no-tools)  tools=0 ;;
    --lsp)       lsp=1 ;;
    --no-lsp)    lsp=0 ;;
    --uninstall) uninstall=1 ;;
    --dry-run)   dry=1 ;;
    -h|--help)   sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $a (try --help)" >&2; exit 2 ;;
  esac
done

# install_block TARGET COMMENT_PREFIX SOURCE_FILE...
install_block() {
  local target=$1 c=$2; shift 2
  local begin="$c >>> compliant-vim >>> managed by install.sh: edits inside this block are overwritten"
  local end="$c <<< compliant-vim <<<"
  local tmp f
  tmp=$(mktemp "${TMPDIR:-/tmp}/cvim.XXXXXX") || return 1

  # existing file minus any previous block
  if [ -f "$target" ]; then
    awk -v b="$begin" -v e="$end" '
      $0 == b { skip = 1; next }
      $0 == e { skip = 0; next }
      !skip   { print }' "$target" > "$tmp"
    # drop trailing blank lines left behind by a removed block
    while [ -s "$tmp" ] && [ -z "$(tail -n 1 "$tmp")" ]; do
      sed '$d' "$tmp" > "$tmp.2" && mv "$tmp.2" "$tmp"
    done
  fi

  if [ "$uninstall" -eq 0 ]; then
    for f in "$@"; do
      [ -f "$f" ] || { echo "missing source file: $f" >&2; rm -f "$tmp"; return 1; }
    done
    { [ -s "$tmp" ] && echo
      echo "$begin"
      for f in "$@"; do cat "$f"; echo; done
      echo "$end"; } >> "$tmp"
  fi

  if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
    echo "unchanged  $target"
  elif [ "$dry" -eq 1 ]; then
    echo "would update $target"
  else
    [ -f "$target" ] && cp "$target" "$target.bak"
    cat "$tmp" > "$target"          # cat, not mv: keeps symlinks and permissions
    echo "$([ "$uninstall" -eq 1 ] && echo removed || echo updated)    $target"
  fi
  rm -f "$tmp"
}

# The core vimrc is pasted into ~/.vimrc. tools.vim and lsp.vim are modules: each is copied
# to ~/.vim/ and the block only sources it (a missing file is skipped silently)
vim_files=("$REPO/vimrc")
install_copy() {                # install_copy SOURCE TARGET
  if [ "$uninstall" -eq 1 ]; then
    if [ -f "$2" ] && [ "$dry" -eq 0 ]; then rm -f "$2"; echo "removed    $2"
    elif [ -f "$2" ]; then echo "would remove $2"; fi
  elif [ -f "$2" ] && cmp -s "$1" "$2"; then echo "unchanged  $2"
  elif [ "$dry" -eq 1 ]; then echo "would update $2"
  else mkdir -p "$(dirname "$2")" && cp "$1" "$2" && echo "updated    $2"; fi
}
stub=$(mktemp "${TMPDIR:-/tmp}/cvim.XXXXXX") || exit 1
for m in "tools:$REPO/tools.vim:$tools" "lsp:$REPO/vim/lsp.vim:$lsp"; do
  IFS=: read -r name src on <<< "$m"
  if [ "$on" -eq 1 ] || [ "$uninstall" -eq 1 ]; then
    [ -f "$src" ] || { echo "missing source file: $src" >&2; rm -f "$stub"; exit 1; }
    install_copy "$src" "$DEST/.vim/$name.vim" || exit 1
  fi
  [ "$on" -eq 1 ] && printf '%s\n' "\" module: $name.vim, copied to ~/.vim/$name.vim by install.sh" \
    "if filereadable(expand('~/.vim/$name.vim'))" "  source ~/.vim/$name.vim" 'endif' >> "$stub"
done
[ -s "$stub" ] && vim_files+=("$stub")

install_block "$DEST/.vimrc"   '"' "${vim_files[@]}" || exit 1
rm -f "$stub"
install_block "$DEST/.bashrc"  '#' "$REPO/bashrc.sh" || exit 1
if [ -f "$DEST/.zshrc" ] || [ "${SHELL##*/}" = zsh ]; then
  install_block "$DEST/.zshrc"   '#' "$REPO/zshrc.sh" || exit 1
fi
if [ "$all" -eq 1 ]; then
  install_block "$DEST/.tmux.conf" '#' "$REPO/tmux.conf" || exit 1
fi

if [ "$uninstall" -eq 0 ] && [ "$dry" -eq 0 ]; then
  echo
  echo "done. Open a new vim and type :Keys."
  echo "shell: run  source ~/.bashrc  (bash)  or  source ~/.zshrc  (zsh)"
  [ "$all" -eq 1 ] && echo "tmux: tmux source-file ~/.tmux.conf"
fi
