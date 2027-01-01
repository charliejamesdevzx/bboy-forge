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
