#!/usr/bin/env bash
# tests/run.sh [scripts|nvim]: the checks GitHub runs on every push.
# nvim downloads its plugins and tools into a throwaway home; yours is untouched.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

scripts() {
	local list tool
	shellcheck -S warning setup.sh tests/run.sh bin/*
	zsh -n zshrc
	# What setup.sh, the zshrc, and bin/ call must be in both package lists.
	for list in arch ubuntu; do
		for tool in zsh git jq fzf mosh tmux; do
			grep -qx "$tool" "packages/$list.txt" || { echo "packages/$list.txt lacks $tool" >&2; return 1; }
		done
	done
	echo "scripts ok"
}

nvim_config() {
	local home
	home="$(mktemp -d)"
	# shellcheck disable=SC2064  # expand now
	trap "rm -rf '$home'" EXIT
	mkdir -p "$home/config"
	cp -r nvim "$home/config/nvim"
	export XDG_CONFIG_HOME="$home/config" XDG_DATA_HOME="$home/data" XDG_STATE_HOME="$home/state" XDG_CACHE_HOME="$home/cache"
	nvim --headless "+Lazy! restore" +qa >"$home/lazy.log" 2>&1 || { tail -50 "$home/lazy.log"; return 1; }
	# After startup: Mason begins its installs on VimEnter, which a +command blocks.
	timeout 900 nvim --headless -c 'autocmd VimEnter * ++once lua vim.defer_fn(function() local ok, err = pcall(dofile, "tests/nvim.lua") if not ok then io.write("FAIL  " .. tostring(err) .. "\n") vim.cmd("cq!") end end, 100)'
}

case "${1:-all}" in
all) scripts && nvim_config ;;
scripts) scripts ;;
nvim) nvim_config ;;
*) echo "usage: $0 [scripts|nvim]" >&2; exit 2 ;;
esac
