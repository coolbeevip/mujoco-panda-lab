#!/bin/zsh
set -eu
cd -- "${0:A:h}"
python_bin="${MUJOCO_STUDIO_PYTHON:-}"
if [[ -z "$python_bin" ]]; then
  python_bin=python3
  if [[ -x "$PWD/.venv/bin/python" ]]; then
    python_bin="$PWD/.venv/bin/python"
  fi
fi
exec "$python_bin" tools/mujoco_viewer.py \
  "$PWD/scene.studio.xml" --backend studio --key ready --camera hero --paused
