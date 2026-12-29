#!/usr/bin/env bash
# Does the plugin check tell a supported version from an unsupported one?
#
# A Minecraft release always outpaces its plugin ecosystem. The whole value of
# this check is the day the answer is no, so that is the case exercised
# deliberately rather than waited for.
#
#   ./tests/plugins-for-version.sh
#
# Talks to Modrinth. A network failure is reported as a failure to ask rather
# than as a verdict, and this asserts that too. What LATEST resolves to is
# judged against planted answers, with no network at all.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECK="$ROOT/tools/plugins-for-version.sh"
PASSED=0; FAILED=0
pass() { echo "  PASS: $1"; PASSED=$((PASSED+1)); }
fail() { echo "  FAIL: $1"; FAILED=$((FAILED+1)); }

echo "=== the plugin check, shown both answers ==="

out="$("$CHECK" 99.99.99 2>&1)"; rc=$?
if [ $rc -eq 1 ]; then
  pass "a version no plugin supports is refused"
else
  fail "an unsupported version was not refused (exit $rc)"; printf '%s\n' "$out" | sed 's/^/        /'
fi
if printf '%s' "$out" | grep -q "viaversion"; then
  pass "and the plugins that cannot come are named"
else
  fail "it refused without saying which plugin"
fi
if printf '%s' "$out" | grep -qi "converted either way"; then
  pass "and it says why that matters for a world"
else
  fail "it refused without saying what is at stake"
fi

# 1.20.1 is old enough that every one of these has had years to publish for
# it, which makes it a stable yes that does not depend on today's releases.
out="$("$CHECK" 1.20.1 2>&1)"; rc=$?
if [ $rc -eq 0 ]; then
  pass "a long-supported version is accepted"
else
  fail "a version every plugin supports was refused"; printf '%s\n' "$out" | sed 's/^/        /'
fi

# THE PROJECTS COME FROM THE COMPOSE FILE, so the check cannot drift away from
# what the server would actually download.
for p in $(grep -m1 -oE '\$\{MINECRAFT_SERVER_MODRINTH_PROJECTS:-[^}]*' "$ROOT/minecraft-server-docker-compose.yml" \
           | sed -E 's/^\$\{MINECRAFT_SERVER_MODRINTH_PROJECTS:-//' | tr ',' ' '); do
  if printf '%s' "$out" | grep -q "$p"; then
    pass "it read $p out of the compose file"
  else
    fail "$p is pinned in the compose file and was not checked"
  fi
done

# A QUESTION THAT COULD NOT BE ASKED IS NOT A NO. Pointed at a host that does
# not resolve, it must exit 2 rather than condemn the plugins.
out="$(MINECRAFT_SERVER_MODRINTH_PROJECTS=this-project-does-not-exist-xyzzy "$CHECK" 1.20.1 2>&1)"; rc=$?
if [ $rc -eq 2 ]; then
  pass "a project Modrinth will not answer for is 'could not ask', not 'no'"
else
  fail "an unanswerable question produced a verdict (exit $rc)"; printf '%s\n' "$out" | sed 's/^/        /'
fi

# LATEST IS WHAT THE SERVER WOULD INSTALL, NOT WHAT MOJANG RELEASED LAST. Planted:
# Mojang is at 99.2, Paper has only unstable builds for it, and the plugins exist
# for 99.1. A curl of our own on PATH serves those answers.
FAKE="$(mktemp -d "${TMPDIR:-/tmp}/plugins-test.XXXXXX")" || exit 1
trap 'rm -rf "$FAKE"' EXIT
cat > "$FAKE/curl" <<'SH'
#!/usr/bin/env bash
url="${!#}"
case "$url" in
  *launchermeta.mojang.com*) echo '{"latest":{"release":"99.2"}}' ;;
  *fill.papermc.io*) [ -z "${FAKE_PAPER_DOWN:-}" ] || exit 22
    case "$url" in
      */projects/paper) echo '{"versions":{"99":["99.2","99.1"]}}' ;;
      */99.1/builds?channel=STABLE) echo '[{"id":1,"channel":"STABLE"}]' ;;
      */99.2/builds?channel=STABLE) echo '[]' ;;
      *) exit 22 ;;
    esac ;;
  *api.modrinth.com*99.1*) echo '[{}]' ;;
  *api.modrinth.com*) echo '[]' ;;
  *) exit 22 ;;
esac
SH
chmod +x "$FAKE/curl"

out="$(PATH="$FAKE:$PATH" "$CHECK" 2>&1)"; rc=$?
if [ $rc -eq 0 ] && printf '%s' "$out" | grep -q "^Minecraft 99.1,"; then
  pass "LATEST is Paper's newest stable version, with Mojang ahead of it"
else
  fail "LATEST did not resolve to Paper's stable version (exit $rc)"; printf '%s\n' "$out" | sed 's/^/        /'
fi

out="$(PATH="$FAKE:$PATH" "$CHECK" 99.2 2>&1)"; rc=$?
if [ $rc -eq 1 ] && printf '%s' "$out" | grep -q "^Minecraft 99.2,"; then
  pass "a version asked for by name is judged as asked"
else
  fail "an explicit version was not judged as asked (exit $rc)"; printf '%s\n' "$out" | sed 's/^/        /'
fi

out="$(PATH="$FAKE:$PATH" FAKE_PAPER_DOWN=1 "$CHECK" 2>&1)"; rc=$?
if [ $rc -eq 2 ] && printf '%s' "$out" | grep -q "could not ask Paper"; then
  pass "Paper not answering is 'could not ask', with no fall back to Mojang"
else
  fail "Paper not answering did not stop the check (exit $rc)"; printf '%s\n' "$out" | sed 's/^/        /'
fi

# Another server type has no Paper builds to ask about, so it asks Mojang.
mkdir -p "$FAKE/repo/tools" && cp "$CHECK" "$FAKE/repo/tools/"
sed 's/MINECRAFT_SERVER_TYPE:-PAPER/MINECRAFT_SERVER_TYPE:-FABRIC/' "$ROOT/minecraft-server-docker-compose.yml" > "$FAKE/repo/minecraft-server-docker-compose.yml"
out="$(PATH="$FAKE:$PATH" "$FAKE/repo/tools/plugins-for-version.sh" 2>&1)"
if printf '%s' "$out" | grep -q "^Minecraft 99.2, loader fabric"; then
  pass "a type other than Paper still follows Mojang"
else
  fail "a type other than Paper did not follow Mojang"; printf '%s\n' "$out" | sed 's/^/        /'
fi

echo
echo "=== $PASSED passed, $FAILED failed ==="
[ "$FAILED" -eq 0 ]
