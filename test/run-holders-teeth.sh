#!/usr/bin/env bash
# run-holders-teeth.sh: the held-sessions test must catch a session answered for a caller that did not open it.
# Copies the library, removes the holder comparison from MemphisAuth.cachedFor in the copy, runs
# test/MemphisAuthHolders.test.mo against it, and passes only if that run FAILS. The working tree is never touched.
set -uo pipefail
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp -r src test mops.toml "$T"/; [ -e .mops ] && ln -s "$(readlink -f .mops)" "$T/.mops"
python3 - "$T/src/MemphisAuth.mo" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = "case (?holder) { if (not Principal.equal(holder, caller)) { return null } };"
assert s.count(a) == 1, "the holder comparison was not found"
open(p, "w").write(s.replace(a, "case (?holder) { ignore holder };"))
PY
if (cd "$T" && mops test MemphisAuthHolders > "$T/out.txt" 2>&1); then
  echo "RED: the held-sessions test passed with the holder comparison removed"; cat "$T/out.txt"; exit 1
fi
echo "teeth: with the holder comparison removed, MemphisAuthHolders fails as it must"
