#!/usr/bin/env bash
# Self-test for weakened-check. Run: ./weakened-check.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
fail=0
expect() { # name, wanted exit code
  out=$("$here/weakened-check" "$dir/r" main 2>&1); got=$?
  if [ "$got" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1: exit $got, wanted $2"; echo "$out"; fail=1; fi
}
case_repo() { # writes tests/a.test.mjs on a branch off main with the given content
  rm -rf "$dir/r"; git init -q -b main "$dir/r"
  git -C "$dir/r" -c user.email=t@t -c user.name=t commit -q --allow-empty -m base
  git -C "$dir/r" checkout -q -b case
  mkdir -p "$dir/r/tests"; printf '%s\n' "$1" > "$dir/r/tests/a.test.mjs"
  git -C "$dir/r" add -A; git -C "$dir/r" -c user.email=t@t -c user.name=t commit -q -m case
}

case_repo 'const fixture = `
describe("x", () => {
  it.skip("quarantined one", () => {});
  test.only("focused", () => {});
});
`;
it("parses", () => { expect(parse(fixture)).toBe(1); });'
expect 'multiline template fixture with it.skip passes' 0

case_repo 'const a = "it.skip(\"x\")";
const b = '"'"'test.only'"'"';
/* it.skip("in a block comment") */
// it.skip("in a line comment")
it("real", () => {});'
expect 'strings and comments with skip text pass' 0

case_repo 'it.skip("really skipped", () => {});'
expect 'a real it.skip still blocks' 1

case_repo 'const t = `${it.only("inside an interpolation", () => {})}`;'
expect 'a real call inside ${} still blocks' 1

case_repo 'const fixture = `
  it.skip("a")
`;
describe.only("real focus after a template", () => {});'
expect 'a real describe.only after a template still blocks' 1

exit $fail
