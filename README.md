# Simple flake.nix for VS Code, Android, and Rust Development

Here's a simplified `flake.nix` based on your codebase without scrcpy:

## Key Features

### 1. **Android Development**
- Full Android SDK with platform tools
- Android NDK for native development
- Emulator support
- Multiple platform versions (33, 34, 35)
- ADB tools

### 2. **Rust Development**
- Latest stable Rust toolchain
- rust-analyzer for IDE support
- Android cross-compilation targets
- WebAssembly target
- Cargo utilities (watch, edit, audit, outdated)
- sccache for faster builds

### 3. **VS Code Integration**
- Custom launcher script (`code-dev`)
- Auto-configuration for Rust and terminal
- Proper environment variable handling

### 4. **Additional Tools**
- Git for version control
- Modern CLI tools (ripgrep, fd, bat, eza)
- Build essentials (cmake, ninja, pkg-config)
- Python and Node.js for scripting

## Usage

```bash
# Enter development shell
nix develop

# Or run directly
nix develop -c code-dev

# Build Android Rust project
cargo build --target aarch64-linux-android

# Check connected Android devices
adb devices

# Launch VS Code with proper config
code-dev
```

## Environment Variables Set

- `ANDROID_SDK_ROOT` - Android SDK location
- `ANDROID_HOME` - Android SDK home
- `JAVA_HOME` - Java installation
- `RUST_SRC_PATH` - Rust source for rust-analyzer
- `LD_LIBRARY_PATH` - Library paths for SQLite and OpenSSL

This simplified flake provides everything you need for VS Code, Android, and Rust development without the scrcpy dependencies.
