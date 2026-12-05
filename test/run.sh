#!/bin/sh
# Tests ipwhois-report with a stand-in curl that records its arguments.
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/curl" <<'STUB'
#!/bin/sh
printf '%s\n' "$@" > "$CURL_LOG"
printf '%s' "${CURL_CODE:-200}"
STUB
chmod +x "$tmp/curl"
export PATH="$tmp:$PATH" CURL_LOG="$tmp/args"
cmd="$here/../bin/ipwhois-report"
fail() { echo "FAIL: $*"; exit 1; }

out=$("$cmd" report 192.0.2.7 scan "Fail2Ban sshd ban") || fail "report exit"
[ "$out" = "reported 192.0.2.7 (scan)" ] || fail "report output: $out"
grep -qx 'ip=192.0.2.7' "$CURL_LOG" || fail "ip not sent"
grep -qx 'type=scan' "$CURL_LOG" || fail "type not sent"
grep -qx 'source=fail2ban' "$CURL_LOG" || fail "source not sent"
"$cmd" report 2001:db8::1 >/dev/null || fail "ipv6"
! "$cmd" report 300.1.1.1 2>/dev/null || fail "accepted bad ip"
! "$cmd" report 192.0.2.7 nonsense 2>/dev/null || fail "accepted bad type"
[ "$(CURL_CODE=429 "$cmd" report 192.0.2.7)" = "rate limited, 192.0.2.7 not reported this time" ] || fail "429"
! CURL_CODE=500 "$cmd" report 192.0.2.7 2>/dev/null || fail "500 not an error"
"$cmd" action | grep -q '^actionban = .*ipwhois-report report <ip> <bl_type>' || fail "action"
[ "$("$cmd" version)" = "1.0.0" ] || fail "version"
echo "all tests passed"
