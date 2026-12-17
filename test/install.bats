#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"

setup() {
  harness_setup
  ROOT="$(cd "${REVAMPED_TESTS_DIR}/.." && pwd)"
}

complete_words() {
  # shellcheck source=completions/sensible-revamped.bash
  source "${ROOT}/completions/sensible-revamped.bash"
  COMP_WORDS=("$@")
  COMP_CWORD=$(($# - 1))
  _sensible_revamped
  printf '%s\n' "${COMPREPLY[@]}"
}

@test "install - make install puts a working tool, its man page and completions under PREFIX" {
  # Arrange
  local prefix="${BATS_TEST_TMPDIR}/prefix with space"

  # Act
  make -s -C "${ROOT}" install PREFIX="${prefix}"

  # Assert
  run "${prefix}/bin/sensible-revamped" version
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == sensible-revamped\ * ]]
  [[ -f "${prefix}/share/man/man1/sensible-revamped.1" ]]
  [[ -f "${prefix}/share/bash-completion/completions/sensible-revamped" ]]
  [[ -f "${prefix}/share/zsh/site-functions/_sensible-revamped" ]]
  [[ -f "${prefix}/share/fish/vendor_completions.d/sensible-revamped.fish" ]]
}

@test "install - a second install replaces the first" {
  # Arrange
  local prefix="${BATS_TEST_TMPDIR}/prefix"
  make -s -C "${ROOT}" install PREFIX="${prefix}"
  PREFIX="${prefix}" printf 'stale\n' >"${prefix}/share/sensible-revamped/lib/stale.sh"

  # Act
  make -s -C "${ROOT}" install PREFIX="${prefix}"

  # Assert
  [[ ! -e "${prefix}/share/sensible-revamped/lib/stale.sh" ]]
  [[ -x "${prefix}/bin/sensible-revamped" ]]
}

@test "install - bash completes the commands" {
  # Arrange
  local word=d

  # Act
  run complete_words sensible-revamped "${word}"

  # Assert
  [[ "${output}" == "doctor" ]]
}

@test "install - bash completes the themes after --theme" {
  # Arrange
  local word=no

  # Act
  run complete_words sensible-revamped --theme "${word}"

  # Assert
  [[ "${output}" == "nord" ]]
}

fish_complete() {
  fish -c "source \$argv[1]; complete -C \$argv[2]" "${ROOT}/completions/sensible-revamped.fish" "$1"
}

@test "install - fish completes the commands" {
  # Arrange
  local line="sensible-revamped doct"

  # Act
  run fish_complete "${line}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${#lines[@]}" -eq 1 ]]
  [[ "${output}" == doctor$'\t'* ]]
}

@test "install - fish completes only the themes after --theme, never a file" {
  # Arrange
  local line="sensible-revamped --theme "

  # Act
  run fish_complete "${line}"

  # Assert
  [[ "${status}" -eq 0 ]]
  local names
  names="$(cut -f 1 <<<"${output}")"
  [[ "${names}" == $'catppuccin-latte\ncatppuccin-mocha\ndracula\ngruvbox\nkodougu\nmono\nnord\ntokyo-night' ]]
}
