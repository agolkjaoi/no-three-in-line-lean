#!/bin/sh
# Quick: structural checks, self-tests and 120 reported peaks. Full: all leaves.
set -eu
cd "$(dirname "$0")"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 OMP_DYNAMIC=FALSE
case "${1:-quick}" in quick|full) ;; *) echo "Use sh replay.sh quick or sh replay.sh full"; exit 1;; esac
python3 -B review/audit_table.py
python3 -B review/validate_forest.py
sh fullcheck/build_axis.sh audit
for name in verify34 verify35 verify_axis crosscheck; do python3 -B "fullcheck/$name.py"; done
python3 -B review/peaks.py
if [ "${1:-quick}" = full ]; then
 # Preserve the supplied reports. The new replay creates its own audit logs.
 out=$(mktemp -d ./replay_XXXXXXXX)
 echo "Full audit in $out"
 cp run157802/*.tree "$out/"
 python3 -B fullcheck/shards.py --workers "${WORKERS:-10}" --threads 1 --shards 120 --start 0 --stop 23949 --out "$out" --audit
else
 echo "Quick checks complete. For every leaf, run sh replay.sh full."
fi
