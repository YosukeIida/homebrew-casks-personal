#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

status=0
for pair in Casks:Casks Formulae:Formula; do
  heading=${pair%%:*}
  dir=${pair#*:}
  diff=$(LC_ALL=C comm -3 \
    <(awk -v h="## $heading" '$0 == h { f = 1; next } /^## / { f = 0 } f && /^\| `/ { split($0, a, "`"); print a[2] }' README.md | LC_ALL=C sort) \
    <(for f in "$dir"/*.rb; do basename "$f" .rb; done | LC_ALL=C sort))
  if [[ -n $diff ]]; then
    echo "README.mdの「## ${heading}」の表と${dir}/*.rbが一致しない（行頭の名前は表だけ，タブの後の名前は${dir}/だけにある）:" >&2
    echo "$diff" >&2
    status=1
  fi
done
exit "$status"
