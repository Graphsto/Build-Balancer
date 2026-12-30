# Every drive of a worker (bb-worker config --files all): off unless its owner wants it, then the
# whole file system can be looked at, brought to and taken from -- and is shut again afterwards.
far="$work/all/a folder"
mkdir -p "$far" "$work/all-mine" "$work/all-got" "$work/all-one"
echo there >"$far/it.txt"
echo mine >"$work/all-mine/new.txt"
shares_is() { "$bb" workers --json | grep '"files"' | grep -q "$1" && echo yes; }

"$bin/bb-worker$ext" config --data "$work/worker" --files "$work/all-one" >/dev/null
wait_for 60 shares_is '/all-one"' >/dev/null || die "the worker did not say that it shares a folder" "$work/worker.out"
"$bb" files smoke-worker ls "$far" >"$work/all.out" 2>&1
check "one folder shared: the rest of the machine is out of reach" "1 0" "$? $(grep -c "it.txt" "$work/all.out")"

"$bin/bb-worker$ext" config --data "$work/worker" --files all >/dev/null
check "every drive is shared once its owner says so" yes "$(wait_for 60 shares_is '"all"')"
"$bb" files smoke-worker >"$work/all.out" 2>&1
if [ "$win" = 1 ]; then top="${work%%/*}/"; else top="usr/"; fi
check "bb files shows what is at the top" "0 yes" "$? $(grep -q "$top" "$work/all.out" && echo yes)"
"$bb" files smoke-worker ls "$far" >"$work/all.out" 2>&1
check "... and any folder below" "0 1" "$? $(grep -c "it.txt" "$work/all.out")"
"$bb" files smoke-worker put "$work/all-mine/new.txt" --to "$far" >"$work/all.out" 2>&1
check "files go to any folder" "0 mine" "$? $(cat "$far/new.txt" 2>/dev/null)"
"$bb" files smoke-worker get "$far/it.txt" -o "$work/all-got" >"$work/all.out" 2>&1
check "... and come from any" "0 there" "$? $(cat "$work/all-got/it.txt" 2>/dev/null)"

# as it was found
"$bin/bb-worker$ext" config --data "$work/worker" --files no >/dev/null
check "switched off, nothing is shared any more" yes "$(wait_for 60 shares_is '""')"
"$bb" files smoke-worker ls "$far" >"$work/all.out" 2>&1
check "... and bb files says so" "1 1" "$? $(grep -c "shares no folder" "$work/all.out")"
rm -rf "$work/all" "$work/all-mine" "$work/all-got" "$work/all-one"
