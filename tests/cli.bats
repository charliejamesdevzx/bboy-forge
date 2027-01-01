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
