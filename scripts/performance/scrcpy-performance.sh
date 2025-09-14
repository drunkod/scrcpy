#!/usr/bin/env bash
echo "Starting scrcpy optimized for performance..."
scrcpy -Sw --max-fps=60 --video-bit-rate=16M --no-audio --video-codec=h264
