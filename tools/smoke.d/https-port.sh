# A relay on port 443, the one https has of its own: a URL is written without it, and an address
# without a port means 7700 here.  A fleet of its own for it: relay, main machine and a worker,
# whose settings are apart from those of the other parts.
far="$work/on-443"
mkdir -p "$far"
"$bin/bb-relay$ext" run --listen 127.0.0.1:443 --data "$far/relay" >"$far/relay.out" 2>&1 &
relay443=$! relay443_win="" worker443="" worker443_win=""
trap 'stop "$worker443" "$worker443_win"; stop "$relay443" "$relay443_win"; cleanup' EXIT
line443() { tr -d '\r' <"$far/relay.out" | sed -n 's/^ *bb setup \(.*\)$/\1/p' | head -n 1; }
if line=$(wait_for 10 line443); then
    relay443_win=$(winpid "$relay443")
    # shellcheck disable=SC2086 # (address and key: two words)
    "$bb" setup $line --config "$far/main" >"$far/setup.out" 2>&1
    check "443: bb setup takes the relay" 0 $?
    "$bb" relay --config "$far/main" >"$far/again.out" 2>&1
    check "443: ... and finds it again" "0 1" "$? $(grep -c "127.0.0.1:443" "$far/again.out")"
    "$bb" pair --config "$far/main" >"$far/pair.out" 2>&1 &
    pairing=$!
    code=$(wait_for 20 sed -n 's/.*bb-worker join 127.0.0.1:443 \([^ ]*\).*/\1/p' "$far/pair.out") || die "bb pair does not name the port 443" "$far/pair.out"
    "$bin/bb-worker$ext" join 127.0.0.1:443 "$(printf '%s' "$code" | tr -d '\r')" --data "$far/worker" --name on-443 --cpu 1 --ram 1G --disk 1G --no-run >"$far/join.out" 2>&1
    check "443: a worker pairs through it" 0 $?
    wait "$pairing" 2>/dev/null
    "$bin/bb-worker$ext" run --data "$far/worker" >"$far/worker.out" 2>&1 &
    worker443=$!
    there443() { "$bb" workers --json --config "$far/main" | grep -q '"online": true' && echo yes; }
    check "443: ... and comes online" yes "$(wait_for 30 there443)"
    worker443_win=$(winpid "$worker443")
    check "443: a job runs there" "from 443" "$("$bb" run -q --light --config "$far/main" --sh "echo from 443" 2>/dev/null | tr -d '\r')"
    check "443: the other main machine knows nothing of it" 0 "$("$bb" workers | grep -c "on-443")"
    exec 3>&2 2>/dev/null
    stop "$worker443" "$worker443_win"
    stop "$relay443" "$relay443_win"
    wait "$worker443" "$relay443"
    exec 2>&3 3>&-
else
    # (Linux gives that port to root only; or something else has it)
    echo "skip  a relay on port 443: it cannot be opened here ($(tail -n 1 "$far/relay.out" | cut -c1-120))"
    kill "$relay443" 2>/dev/null
    wait "$relay443" 2>/dev/null
fi
trap cleanup EXIT
rm -rf "$far"
