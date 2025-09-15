{
  description = "Development Environment with VS Code, Android SDK, and Rust";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay.url = "github:oxalica/rust-overlay";
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs { 
          inherit system overlays;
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
          platformVersions = [ "33" "34" "35" ];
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
        
        # Rust toolchain
        rustToolchain = pkgs.rust-bin.stable.latest.default.override {
          extensions = [ "rust-src" "rust-analyzer" ];
          targets = [
            "wasm32-unknown-unknown"
            "aarch64-linux-android"
            "armv7-linux-androideabi"
            "x86_64-linux-android"
          ];
        };
        
        # VS Code launcher script
        vscodeScript = pkgs.writeShellScriptBin "code-dev" ''
          set -euo pipefail
          export VSCODE_SKIP_SHELL_ENV=1
          
          # Prefer host bash for the integrated terminal
          host_bash="/usr/bin/bash"
          if [ ! -x "$host_bash" ]; then
            if [ -x /bin/bash ]; then
              host_bash="/bin/bash"
            else
              host_bash="$(command -v bash || true)"
            fi
          fi
          
          # Determine workspace directory
          ws_dir="''${VSCODE_WORKSPACE_DIR:-$PWD}"
          
          cfg_dir="$ws_dir/.vscode"
          settings="$cfg_dir/settings.json"
          mkdir -p "$cfg_dir"
          
          # Create settings only if missing
          if [ ! -f "$settings" ]; then
            cat > "$settings" <<ENDJSON
          {
            "terminal.integrated.profiles.linux": {
              "Host Bash": { "path": "$host_bash", "args": ["-l"] }
            },
            "terminal.integrated.defaultProfile.linux": "Host Bash",
            "rust-analyzer.server.path": "${rustToolchain}/bin/rust-analyzer"
          }
          ENDJSON
          fi
          
          # Launch VS Code
          if command -v code >/dev/null 2>&1; then
            exec code --no-sandbox "$@"
          elif command -v codium >/dev/null 2>&1; then
            exec codium "$@"
          else
            echo "VS Code not found (code/codium)" >&2
            exit 1
          fi
        '';
        
      in {
        devShells.default = pkgs.mkShell {
          # Android environment variables
          ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
          ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
          JAVA_HOME = "${pkgs.openjdk17}";
          
          # Rust environment
          RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";

          # Library paths
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
            pkgs.sqlite
            pkgs.openssl
          ];
          
          packages = with pkgs; [
            # Android development
            androidSdk
            openjdk17
            android-tools

            # Rust development
            rustToolchain
            cargo-edit
            cargo-watch
            cargo-audit
            cargo-outdated
            cargo-cross
            sccache

            # Build tools
            pkg-config
            openssl
            sqlite
            cmake
            ninja
            
            # Development tools
            vscode
            git
            jq
            ripgrep
            fd
            bat
            eza
            tokei

            # Python for scripts
            python3

            # Node.js for web development
            nodejs_20

            # Custom scripts
            vscodeScript
          ];
          
          shellHook = ''
            # Export paths
            export PATH="${androidSdk}/libexec/android-sdk/emulator:${androidSdk}/libexec/android-sdk/platform-tools:$PATH"
            
            # Show banner only for interactive terminals
            if [ -t 1 ] && [[ $- == *i* ]]; then
              echo "╔══════════════════════════════════════════════╗"
              echo "║     Development Environment Activated       ║"
              echo "╚══════════════════════════════════════════════╝"
              echo ""
              echo "【Available Tools】"
              echo "  • VS Code:     code-dev"
              echo "  • Rust:        rustc $(rustc --version | cut -d' ' -f2)"
              echo "  • Cargo:       $(cargo --version | cut -d' ' -f2)"
              echo "  • Android SDK: $ANDROID_SDK_ROOT"
              echo "  • Java:        $(java -version 2>&1 | head -n1 | cut -d'"' -f2)"
              echo ""
              echo "【Quick Commands】"
              echo "  code-dev       - Launch VS Code with proper config"
              echo "  cargo new      - Create new Rust project"
              echo "  cargo watch    - Auto-rebuild on changes"
              echo "  adb devices    - List Android devices"
              echo ""
              echo "【Android Targets】"
              echo "  • aarch64-linux-android"
              echo "  • armv7-linux-androideabi"
              echo "  • x86_64-linux-android"
              echo ""

              # Check for connected devices
              if command -v adb >/dev/null 2>&1; then
                devices=$(adb devices 2>/dev/null | tail -n +2 | grep -v '^$' | wc -l)
                if [ "$devices" -gt 0 ]; then
                  echo "【Connected Devices】"
                  adb devices 2>/dev/null | tail -n +2 | grep -v '^$' | while read device status; do
                    if [ ! -z "$device" ]; then
                      echo "  • $device ($status)"
                    fi
                  done
                  echo ""
                fi
              fi
            fi
          '';
        };
        
        packages.default = pkgs.buildEnv {
          name = "dev-env";
          paths = with pkgs; [
            # Core development tools
            androidSdk
            openjdk17
            android-tools
            rustToolchain
            vscode
            git

            # Custom scripts
            vscodeScript
          ];
        };
      }
    );
}