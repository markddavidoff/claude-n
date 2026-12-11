#!/usr/bin/env bats
# Run from the repo root: bats tests/
bats_require_minimum_version 1.5.0

EVAL_LINE='eval "$(claude-n init zsh)"'

setup() {
  # Sandbox the install destination and the rc file so make never touches the
  # real HOME or ~/.zshrc. PREFIX redirects the symlink; CLAUDE_N_RC redirects
  # the hook line (the claude-n script reads it, and make exports it to recipes).
  export PREFIX="$BATS_TEST_TMPDIR/prefix"
  export BINDIR="$PREFIX/bin"
  export CLAUDE_N_RC="$BATS_TEST_TMPDIR/zshrc"
}

@test "make install symlinks claude-n and adds the hook line" {
  run make install
  [ "$status" -eq 0 ]
  [ -L "$BINDIR/claude-n" ]
  [ "$(readlink "$BINDIR/claude-n")" = "$PWD/bin/claude-n" ]
  grep -qxF "$EVAL_LINE" "$CLAUDE_N_RC"
}

@test "make install is idempotent" {
  make install
  run make install
  [ "$status" -eq 0 ]
  [ -L "$BINDIR/claude-n" ]
  [ "$(grep -c 'claude-n init zsh' "$CLAUDE_N_RC")" -eq 1 ]
}

@test "make install warns and prints an export line when BINDIR is off PATH" {
  run make install
  [[ "$output" == *"not on your PATH"* ]] || false
  [[ "$output" == *"export PATH=\"$BINDIR:"* ]] || false
}

@test "make install prints the eval activation line when BINDIR is on PATH" {
  PATH="$BINDIR:$PATH" run make install
  [[ "$output" == *"$EVAL_LINE"* ]] || false
}

@test "make uninstall removes the hook line and our symlink" {
  make install
  printf 'echo keep-me\n' >> "$CLAUDE_N_RC"
  run make uninstall
  [ "$status" -eq 0 ]
  [ ! -e "$BINDIR/claude-n" ]
  [ "$(grep -c 'claude-n init zsh' "$CLAUDE_N_RC")" -eq 0 ]
  grep -q 'keep-me' "$CLAUDE_N_RC"
}

@test "make uninstall leaves a foreign claude-n in BINDIR untouched" {
  mkdir -p "$BINDIR"
  printf '#!/bin/sh\necho foreign\n' > "$BINDIR/claude-n"
  chmod +x "$BINDIR/claude-n"
  run make uninstall
  [ "$status" -eq 0 ]
  [ -f "$BINDIR/claude-n" ]
  [ ! -L "$BINDIR/claude-n" ]
  grep -q 'foreign' "$BINDIR/claude-n"
}
