#!/usr/bin/env bash
set -euo pipefail

# Preview a sample by default. Only the workflow pushes commits.
if (( $# > 1 )) || [[ $# == 1 && $1 != --apply ]]; then
  echo "Usage: bash $0 [--apply]" >&2
  exit 2
fi

# Weight quieter days more heavily. GitHub determines the actual colors.
case $((RANDOM % 10)) in
  0|1|2|3) count=$((1 + RANDOM % 2)) ;; # 40%
  4|5|6)   count=$((3 + RANDOM % 2)) ;; # 30%
  7|8)     count=$((5 + RANDOM % 3)) ;; # 20%
  9)       count=$((8 + RANDOM % 3)) ;; # 10%
esac

if (( $# == 0 )); then
  echo "Sample daily commit count: $count"
  exit 0
fi

export TZ=Asia/Kolkata
day=$(date +%F)
subject="chore: automated empty commit for $day"
previous=$(git log -1 --format=%H --grep="^$subject ")
if [[ -n $previous ]]; then
  echo "Already created commits for $day. Skipping."
  exit 0
fi

if ! git diff --cached --quiet HEAD --; then
  echo "Refusing to include staged changes in empty commits." >&2
  exit 1
fi

for ((i = 1; i <= count; i++)); do
  git commit --allow-empty -m "$subject ($i/$count)"
done
