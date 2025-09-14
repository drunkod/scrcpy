#!/usr/bin/env bash

while true; do
  clear
  echo "╔══════════════════════════════════════════════╗"
  echo "║          Scrcpy 3.3 Control Center          ║"
  echo "╚══════════════════════════════════════════════╝"
  echo ""
  echo "【Display Modes】"
  echo "  1) Basic Mirror          2) HD (1080p)"
  echo "  3) 4K (H265)            4) AV1 Codec"
  echo ""
  echo "【Performance】"
  echo "  5) Gaming Mode          6) Low Latency"
  echo ""
  echo "【Audio】"
  echo "  7) Microphone           8) Voice Call"
  echo "  9) Duplicate Audio"
  echo ""
  echo "【Camera】"
  echo "  10) Back Camera         11) Front Camera"
  echo "  12) HD Camera"
  echo ""
  echo "【Recording】"
  echo "  13) Record MP4          14) Record MKV"
  echo ""
  echo "【Virtual Display】"
  echo "  15) Chrome New Display  16) Custom App"
  echo "  17) Virtual Display"
  echo ""
  echo "【Network】"
  echo "  18) WiFi Connection     19) OTG Mode"
  echo ""
  echo "【Window】"
  echo "  20) Fullscreen          21) Picture-in-Picture"
  echo "  22) Borderless"
  echo ""
  echo "【Info】"
  echo "  23) List Devices/Info   24) List Apps"
  echo ""
  echo "  0) Exit"
  echo ""
  read -p "Select option [0-24]: " option
  
  case $option in
    1) scrcpy-basic ;;
    2) scrcpy-hd ;;
    3) scrcpy-4k ;;
    4) scrcpy-av1 ;;
    5) scrcpy-gaming ;;
    6) scrcpy-performance ;;
    7) scrcpy-audio-mic ;;
    8) scrcpy-audio-call ;;
    9) scrcpy-audio-dup ;;
    10) scrcpy-camera ;;
    11) scrcpy-selfie ;;
    12) scrcpy-camera-hd ;;
    13) scrcpy-record ;;
    14) scrcpy-record-mkv ;;
    15) scrcpy-chrome ;;
    16) 
      read -p "Enter app package (use +? prefixes): " app
      scrcpy-app "$app"
      ;;
    17) scrcpy-virtual ;;
    18) 
      read -p "Enter device IP (or press Enter for auto): " ip
      scrcpy-wifi "$ip"
      ;;
    19) scrcpy-otg ;;
    20) scrcpy-fullscreen ;;
    21) scrcpy-pip ;;
    22) scrcpy-borderless ;;
    23) scrcpy-list ;;
    24) scrcpy-apps ;;
    0) exit 0 ;;
    *) echo "Invalid option" ;;
  esac
  
  echo ""
  read -p "Press Enter to continue..."
done
