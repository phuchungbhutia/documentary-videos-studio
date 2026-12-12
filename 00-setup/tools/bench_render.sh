#!/usr/bin/env bash
# usage: bash bench_render.sh <CompId> [engine_dir=00-setup/engine]  -> seconds/frame at scale 0.5 and 1.0 (bundling time cancelled out).
set -e
C="$1"
EDIR="${2:-00-setup/engine}"
cd "$EDIR"
OUT_MP4="$(python3 -c 'import os,tempfile; print(os.path.join(tempfile.gettempdir(), "bench.mp4").replace("\\","/"))')"
measure() {
  local end_frame="$1" sc="$2"
  python3 -c "
import subprocess, time
t0 = time.time()
subprocess.run(['npx', 'remotion', 'render', '$C', '$OUT_MP4', '--frames=0-$end_frame', '--scale=$sc', '--log=error'], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(f'{time.time()-t0:.3f}')
"
}
for sc in 0.5 1; do
  a=$(measure 9 "$sc")
  b=$(measure 39 "$sc")
  spf=$(python3 -c "print(f'{($b - $a)/30:.3f}')")
  echo "scale $sc: ${spf} s/frame (10 frames took ${a}s, 40 frames ${b}s)"
done
