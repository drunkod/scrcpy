#!/usr/bin/env bash
echo "Starting scrcpy in 4K mode (H265)..."
scrcpy -Sw --max-size=3840 --video-bit-rate=20M --video-codec=h265
