<div align="center">

**English** | [简体中文](README_zh.md)

# SweetEditor

### Android Code Editor Engine · C++17

A native Android code editor built around a reusable C++17 editing engine, Android View APIs, and a JNI bridge.

[![C++17](https://img.shields.io/badge/C++-17-blue.svg?logo=cplusplus)](https://isocpp.org/)
[![Platform](https://img.shields.io/badge/Platform-Android-brightgreen.svg)](#android-support)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## Project scope

SweetEditor is an Android Gradle project. Windows, macOS, iOS, Linux desktop, OHOS, Flutter, Swing, Avalonia, and Web product targets are not part of this repository build.

The repository root is the Gradle root project. The Android application and Android library are first-class modules:

- `:app`: runnable Android demo application.
- `:sweeteditor`: Android library, Java API, JNI bridge, and native C++ integration.
- `src/` and `include/`: platform-independent C++17 editor engine.
- `cmake/`: Android NDK target configuration and shared native build helpers.
- `prebuilt/android/`: Android ABI-specific native artifacts.

## Features

- Piece Table document storage and editing operations.
- Incremental text layout, viewport clipping, and rendering model generation.
- Syntax and semantic decoration models, diagnostics, folding, snippets, linked editing, and completion extension points.
- Android View integration with Java APIs and JNI-backed native editor state.
- SIMD-accelerated Unicode processing through Android ABI-specific simdutf archives.

## Android support

- Minimum Android API: 21.
- Build SDK: 34.
- NDK: 28.2.13676358.
- CMake: 3.22.1.
- C++ standard: C++17.
- ABIs: `arm64-v8a`, `x86_64`.
- Gradle wrapper: 9.4.1.
- Android Gradle Plugin: 8.13.2.
- JDK: 21.

## Build

Open the repository root in Android Studio, or run:

```bash
./gradlew :app:assembleDebug
```

Build the Android library:

```bash
./gradlew :sweeteditor:assembleRelease
```

Build standalone native release libraries with an installed Android NDK and CMake:

```bash
export ANDROID_NDK=/path/to/android-ndk
bash scripts/build-release.sh
```

The release script produces `prebuilt/android/arm64-v8a/libsweeteditor.so` and `prebuilt/android/x86_64/libsweeteditor.so`.

## Repository map

```text
app/                         Android demo application
sweeteditor/                 Android library, Java API and JNI bridge
gradle/                      Wrapper and version catalog
include/sweeteditor/         Public C++ headers and API contracts
src/                         C++17 editor engine
cmake/                       Android NDK CMake configuration
3dparty/                     Third-party source and Android simdutf archives
tests/                       Native core tests
tools/se_protocol_gen/       C++ and Android Java protocol generator
prebuilt/android/            Android ABI release libraries
docs/                        Architecture, API and contributor documentation
```

## Documentation

- [Architecture](docs/en/architecture.md)
- [Android API](docs/en/api-platform-android.md)
- [Core API](docs/en/api-editor-core.md)
- [Contributing](docs/en/join.md)

## License

MIT. See [LICENSE](LICENSE).
