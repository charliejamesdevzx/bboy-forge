@test "install upgrade remove and preserve unrelated executable" {
  export PREFIX="$BATS_TEST_TMPDIR/my prefix"
  script="$BATS_TEST_DIRNAME/../scripts/install.sh"
  "$script"
  "$script"
  "$PREFIX/bin/forge" help
  "$script" uninstall
  [ ! -e "$PREFIX/bin/forge" ]
  echo mine >"$PREFIX/bin/forge"
  run "$script"
  [ "$status" = 1 ]
  grep mine "$PREFIX/bin/forge"
}
@test "custom edits to installed skills survive upgrades and uninstall" {
  export PREFIX="$BATS_TEST_TMPDIR/prefix"
  script="$BATS_TEST_DIRNAME/../scripts/install.sh"
  "$script"
  item="$PREFIX/share/bboy-forge/skills/review.md"
  echo mine >"$item"
  run "$script"
  [ "$status" = 1 ]
  "$script" uninstall
  grep -qx mine "$item"
}
