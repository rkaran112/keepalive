#!/usr/bin/env bash
# Usage: ./ping.sh file-with-urls.txt [more-files...]
# Pings every URL in parallel. Exits non-zero if any URL fails, so GitHub emails you.
set -u

failed=0
pids=()
for file in "$@"; do
  while IFS= read -r url; do
    url="${url%%#*}"; url="$(echo "$url" | xargs)"
    [ -z "$url" ] && continue
    (
      # A cold Render start can take a minute, so allow 2 minutes and retry twice.
      # The cookie jar lets Streamlit's sign-in redirect settle instead of looping.
      jar=$(mktemp)
      out=$(curl --silent --output /dev/null --location \
        --cookie "$jar" --cookie-jar "$jar" \
        --max-time 120 --retry 2 --retry-delay 15 --retry-all-errors \
        --user-agent "keepalive-pinger" \
        --write-out "%{http_code} %{time_total}s" "$url")
      rc=$?
      rm -f "$jar"
      code="${out%% *}"
      if [ $rc -eq 0 ] && [[ "$code" =~ ^2 ]]; then
        echo "OK    $out  $url"
      else
        echo "FAIL  $out (curl exit $rc)  $url"
        exit 1
      fi
    ) &
    pids+=($!)
  done < "$file"
done

for pid in "${pids[@]}"; do
  wait "$pid" || failed=1
done
exit $failed
