#!/usr/bin/env bash
echo "Starting scrcpy in gaming mode (low latency)..."
scrcpy -Sw --max-fps=120 --video-buffer=0 --audio-buffer=0 --no-mipmaps --gamepad=uhid
