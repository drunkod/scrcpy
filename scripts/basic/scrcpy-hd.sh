#!/usr/bin/env bash
echo "Starting scrcpy in HD mode (H264)..."
scrcpy -Sw --max-size=1920 --video-bit-rate=8M --video-codec=h264
