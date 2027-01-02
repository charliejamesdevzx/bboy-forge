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
@test "a green command that changes HEAD cannot verify another revision" {
  echo next >>file
  git commit -qam next
  start=$(git rev-parse HEAD)
  "$F" plan fix "file exists"
  "$F" accept 1
  "$F" verify -- true
  run "$F" verify -- git checkout -q --detach HEAD^
  [ "$status" = 1 ]
  [[ "$output" == *"HEAD changed"* ]]
  "$F" history | grep -F "verify $start 0"
  "$F" history | grep -F "invalidated $start 1"
  git checkout -q main
  run "$F" release
  [ "$status" = 1 ]
}
@test "failed verification keeps the real exit status and starting revision" {
  echo next >>file
  git commit -qam next
  start=$(git rev-parse HEAD)
  run "$F" verify -- sh -c 'git checkout -q --detach HEAD^ && exit 23'
  [ "$status" = 23 ]
  "$F" history | grep -F "verify $start 23"
}
@test "revoking one criterion blocks release without losing other approvals or proof" {
  "$F" plan release one two
  "$F" accept 1
  "$F" accept 2
  "$F" verify -- test -s file
  "$F" release
  "$F" revoke 2
  run "$F" release
  [ "$status" = 1 ]
  [[ "$output" == *"1 [x] one"* && "$output" == *"2 [ ] two"* ]]
  "$F" history | grep -F "revoke $(git rev-parse HEAD) 2"
  "$F" accept 2
  "$F" release
}
@test "revocation works on a dirty checkout and identifies the original revision" {
  "$F" plan test one
  "$F" accept 1
  original=$(git rev-parse HEAD)
  echo change >>file
  git commit -qam update
  echo dirty >>file
  "$F" revoke 1
  "$F" history | grep -F "revoke $original 1"
  grep dirty file
  run "$F" revoke 1
  [ "$status" = 2 ]
}
@test "invalid revocation cannot clear approval" {
  "$F" plan test one
  "$F" accept 1
  for value in 0 2 ../proof 01; do
    run "$F" revoke "$value"
    [ "$status" = 2 ]
  done
  run "$F" revoke 1 extra
  [ "$status" = 2 ]
  "$F" status | grep -F '1 [x]'
}
@test "JSON status reports approvals without plan text or release side effects" {
  "$F" plan 'private "title"' 'sensitive' '$(touch bad)' third
  "$F" accept 2
  "$F" verify -- true
  before=$("$F" history)
  run "$F" status --json
  [ "$status" = 0 ]
  expected='{"schema":1,"revision":"'$(git rev-parse HEAD)'","clean":true,"review_passed":true,"criteria":3,"accepted":[2],"pending":[1,3],"verified":true,"release_ready":false}'
  [ "$output" = "$expected" ]
  [ "$("$F" history)" = "$before" ]
  [ ! -e bad ]
  "$F" accept 1
  "$F" accept 3
  "$F" status --json | grep -F '"release_ready":true'
  "$F" release
  touch dirty
  "$F" status --json | grep -F '"clean":false' | grep -F '"release_ready":false'
  git add dirty
  git commit -qm update
  "$F" status --json | grep -F '"accepted":[],"pending":[1,2,3],"verified":false'
}
@test "JSON status distinguishes missing plan and failed review" {
  "$F" status --json | grep -F '"criteria":0,"accepted":[],"pending":[]' | grep -F '"release_ready":false'
  touch private.key
  "$F" status --json | grep -F '"review_passed":false'
  run "$F" status --json extra
  [ "$status" = 2 ]
}
@test "JSON status before the first commit has no revision or release" {
  mkdir unborn
  cd unborn
  git init -q -b main
  "$F" init
  "$F" plan new first
  "$F" status --json | grep -F '"revision":null' | grep -F '"pending":[1]' | grep -F '"release_ready":false'
}
@test "an incomplete final criterion cannot silently disappear from release checks" {
  state=$("$F" init)
  "$F" plan fix first second
  "$F" accept 1
  "$F" verify -- true
  printf 'fix\nfirst\nsecond' >"$state/plan"
  run "$F" release
  [ "$status" != 0 ]
  run "$F" status --json
  [ "$status" = 2 ]
}
