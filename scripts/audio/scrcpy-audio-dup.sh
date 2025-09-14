#!/usr/bin/env bash
echo "Starting scrcpy with audio duplication (keep playing on device)..."
scrcpy -Sw --audio-source=playback --audio-dup
