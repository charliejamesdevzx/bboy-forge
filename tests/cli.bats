setup() {
  export HOME="$BATS_TEST_TMPDIR/home" F="$BATS_TEST_DIRNAME/../bin/forge"
  cd "$BATS_TEST_TMPDIR"
  mkdir "$HOME" project
  cd project
  git init -q -b main
  git config user.email test@example.org
  git config user.name test
  echo ok >file
  git add file
  git commit -qm base
  "$F" init
}
@test "revision bound acceptance expires after commit" {
  "$F" plan fix "prints ok"
  run "$F" release
  [ "$status" = 1 ]
  "$F" accept 1
  "$F" verify -- true
  "$F" release
  echo new >>file
  git commit -qam update
  run "$F" release
  [ "$status" = 1 ]
}
@test "verify captures failure and omits child output" {
  run "$F" verify -- sh -c 'echo private; exit 17'
  [ "$status" = 17 ]
  run "$F" history
  [[ "$output" == *verify*17* && "$output" != *private* ]]
}
@test "skills are data and paths are constrained" {
  mkdir -p .forge/skills
  echo 'touch oops' >.forge/skills/local.md
  "$F" run local
  [ ! -e oops ]
  run "$F" run ../../file
  [ "$status" != 0 ]
  ln -s "$PWD/file" .forge/skills/link.md
  run "$F" run link
  [ "$status" != 0 ]
}
@test "isolation and read-only review" {
  "$F" build sample
  git worktree list | grep 'forge/sample'
  echo key >.env
  git add .env
  run "$F" review
  [ "$status" = 1 ]
}
@test "installed skills and explicit generic adapter" {
  export PREFIX="$HOME/local"
  "$BATS_TEST_DIRNAME/../scripts/install.sh"
  run "$PREFIX/bin/forge" run tdd --allow-agent generic /bin/cat
  [ "$status" = 0 ]
  [[ "$output" == *contract* ]]
  "$BATS_TEST_DIRNAME/../scripts/install.sh" uninstall
  [ ! -e "$PREFIX/share/bboy-forge/skills/tdd.md" ]
}
@test "review recognizes a key even when Git would quote the filename" {
  touch $'newline\ncredential.key'
  run "$F" review
  [ "$status" = 1 ]
}
@test "refuse inherited checkout overrides before writing state" {
  mkdir "$BATS_TEST_TMPDIR/elsewhere"
  cd "$BATS_TEST_TMPDIR/elsewhere"
  run env GIT_DIR="$BATS_TEST_TMPDIR/project/.git" GIT_WORK_TREE="$BATS_TEST_TMPDIR/project" "$F" init
  [ "$status" = 2 ]
  [[ "$output" == *GIT_DIR* ]]
}
@test "reject a root ending in newline instead of using its sibling" {
  odd="$BATS_TEST_TMPDIR/"$'project\n'
  mkdir "$odd"
  cd "$odd"
  git init -q -b main
  run "$F" init
  [ "$status" = 2 ]
  [[ "$output" == *path* ]]
}
@test "nested directories and spaces select the same checkout" {
  parent=$("$F" init)
  mkdir 'nested folder'
  cd 'nested folder'
  [ "$("$F" init)" = "$parent" ]
}
