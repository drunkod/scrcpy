{
  description = "Advanced Scrcpy Environment with Android Development Support";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }: 
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { 
          inherit system;
          config = {
            android_sdk.accept_license = true;
            allowUnfree = true;
          };
        };
        
        # Android SDK composition
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          toolsVersion = "26.1.1";
          platformToolsVersion = "36.0.1";
          buildToolsVersions = [ "34.0.0" "33.0.2" ];
          includeEmulator = true;
          emulatorVersion = "36.2.4";
          platformVersions = [ "29" "30" "31" "32" "33" "34" "35" ];
          includeSources = false;
          includeSystemImages = false;
          systemImageTypes = [ "google_apis_playstore" ];
          abiVersions = [ "armeabi-v7a" "arm64-v8a" ];
          cmakeVersions = [ "4.1.0" ];
          includeNDK = true;
          ndkVersions = [ "25.1.8937393" ];
          useGoogleAPIs = false;
          useGoogleTVAddOns = false;
        };

        androidSdk = androidComposition.androidsdk;
        
        # Helper function to create script wrapper
        mkScrcpyScript = name: path:
          pkgs.runCommand name {
            buildInputs = [ pkgs.makeWrapper ];
            script = ./scripts/${path};
          } ''
            mkdir -p $out/bin
            cp $script $out/bin/${name}
            chmod +x $out/bin/${name}
            wrapProgram $out/bin/${name} \
              --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.scrcpy pkgs.android-tools ]}
          '';
        
        # Generate all scrcpy scripts
        scrcpyScripts = {
          # Basic
          scrcpy-basic = mkScrcpyScript "scrcpy-basic" "basic/scrcpy-basic.sh";
          scrcpy-hd = mkScrcpyScript "scrcpy-hd" "basic/scrcpy-hd.sh";
          scrcpy-4k = mkScrcpyScript "scrcpy-4k" "basic/scrcpy-4k.sh";
          scrcpy-av1 = mkScrcpyScript "scrcpy-av1" "basic/scrcpy-av1.sh";
          
          # Performance
          #scrcpy-performance = mkScrcpyScript "scrcpy-performance" "performance/scrcpy-performance.sh";
          #scrcpy-gaming = mkScrcpyScript "scrcpy-gaming" "performance/scrcpy-gaming.sh";
          
          # Audio
          #scrcpy-audio-mic = mkScrcpyScript "scrcpy-audio-mic" "audio/scrcpy-audio-mic.sh";
          #scrcpy-audio-call = mkScrcpyScript "scrcpy-audio-call" "audio/scrcpy-audio-call.sh";
          #scrcpy-audio-dup = mkScrcpyScript "scrcpy-audio-dup" "audio/scrcpy-audio-dup.sh";
          
          # Camera
          #scrcpy-camera = mkScrcpyScript "scrcpy-camera" "camera/scrcpy-camera.sh";
          #scrcpy-selfie = mkScrcpyScript "scrcpy-selfie" "camera/scrcpy-selfie.sh";
          #scrcpy-camera-hd = mkScrcpyScript "scrcpy-camera-hd" "camera/scrcpy-camera-hd.sh";
          
          # Recording
          #scrcpy-record = mkScrcpyScript "scrcpy-record" "recording/scrcpy-record.sh";
          #scrcpy-record-mkv = mkScrcpyScript "scrcpy-record-mkv" "recording/scrcpy-record-mkv.sh";
          #scrcpy-record-audio = mkScrcpyScript "scrcpy-record-audio" "recording/scrcpy-record-audio.sh";
          
          # Virtual
          #scrcpy-chrome = mkScrcpyScript "scrcpy-chrome" "virtual/scrcpy-chrome.sh";
          #scrcpy-app = mkScrcpyScript "scrcpy-app" "virtual/scrcpy-app.sh";
          #scrcpy-virtual = mkScrcpyScript "scrcpy-virtual" "virtual/scrcpy-virtual.sh";
          
          # Network
          #scrcpy-wifi = mkScrcpyScript "scrcpy-wifi" "network/scrcpy-wifi.sh";
         #scrcpy-otg = mkScrcpyScript "scrcpy-otg" "network/scrcpy-otg.sh";
          
          # Orientation
          #scrcpy-portrait = mkScrcpyScript "scrcpy-portrait" "orientation/scrcpy-portrait.sh";
          #scrcpy-landscape = mkScrcpyScript "scrcpy-landscape" "orientation/scrcpy-landscape.sh";
          #scrcpy-rotate = mkScrcpyScript "scrcpy-rotate" "orientation/scrcpy-rotate.sh";
          
          # Window
          #scrcpy-fullscreen = mkScrcpyScript "scrcpy-fullscreen" "window/scrcpy-fullscreen.sh";
          #scrcpy-borderless = mkScrcpyScript "scrcpy-borderless" "window/scrcpy-borderless.sh";
          #scrcpy-pip = mkScrcpyScript "scrcpy-pip" "window/scrcpy-pip.sh";
          
          # Info
          #scrcpy-list = mkScrcpyScript "scrcpy-list" "info/scrcpy-list.sh";
          #scrcpy-apps = mkScrcpyScript "scrcpy-apps" "info/scrcpy-apps.sh";
          
          # Menus
          scrcpy-menu = mkScrcpyScript "scrcpy-menu" "menu/scrcpy-menu.sh";
          phone-menu = mkScrcpyScript "phone" "menu/phone-menu.sh";
          android-menu = mkScrcpyScript "android-menu" "menu/android-menu.sh";
          
          # Development
          code-dev = mkScrcpyScript "code-dev" "dev/code-dev.sh";
        };
        
        # Collect all script packages
        allScripts = builtins.attrValues scrcpyScripts;
        
      in {
        devShells.default = pkgs.mkShell {
          # Android environment variables
          ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
          ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
          JAVA_HOME = "${pkgs.openjdk17}";
          
          # Library path for SQLite and other libs
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
            pkgs.sqlite
          ];
          
          packages = with pkgs; [
            # Android development
            androidSdk
            openjdk17
            sqlite
            python3
            nodejs
            
            # Core tools
            scrcpy
            android-tools
            jq
git
vscode
          ] ++ allScripts;
          
          shellHook = ''
            # Export Android paths
            export ANDROID_SDK_ROOT="${androidSdk}/libexec/android-sdk"
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
            export PATH="${androidSdk}/libexec/android-sdk/emulator:${androidSdk}/libexec/android-sdk/platform-tools:$PATH"
            
            # Show banner only for interactive terminals
            if [ -t 1 ] && [[ $- == *i* ]]; then
              echo "╔══════════════════════════════════════════════╗"
              echo "║   Android Development & Scrcpy Environment  ║"
              echo "╚══════════════════════════════════════════════╝"
              echo ""
              echo "【Quick Commands】"
              echo "  phone          - Scrcpy commands menu"
              echo "  scrcpy-menu    - Interactive scrcpy menu"
              echo "  android-menu   - Android SDK information"
              echo "  code-dev       - Launch VS Code"
              echo ""
              echo "【Android SDK】"
              echo "  SDK: $ANDROID_SDK_ROOT"
              echo "  Java: $JAVA_HOME"
              echo ""
              echo "【Device Status】"
              adb devices 2>/dev/null | tail -n +2 | grep -v '^$' | while read device status; do
                if [ ! -z "$device" ]; then
                  echo "  Device: $device ($status)"
                fi
              done
              if ! adb devices 2>/dev/null | tail -n +2 | grep -q device; then
                echo "  No devices connected"
              fi
              echo ""
            fi
          '';
        };
        
        packages.default = pkgs.buildEnv {
          name = "android-scrcpy-env";
          paths = with pkgs; [
            # Android SDK
            androidSdk
            openjdk17
            
            # Core tools
            scrcpy
            android-tools
git
vscode
          ] ++ allScripts;
        };
      }
    );
}