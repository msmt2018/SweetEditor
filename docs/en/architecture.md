# SweetEditor Architecture

## Scope

SweetEditor is an Android Gradle project. Its product integration surface is Android View + Java/Kotlin API + JNI + a C++17 editor engine. Other platform adapters and product targets are not part of this repository.

## Repository modules

| Path | Responsibility |
|---|---|
| `:app` | Android demo application and integration examples |
| `:sweeteditor` | Android library, public View API, Java models, JNI bridge and native library packaging |
| `include/sweeteditor/` | Public C++ headers and stable core contracts |
| `src/` | Platform-independent C++17 editor implementation |
| `cmake/` | Android NDK target configuration |
| `3dparty/` | Third-party source dependencies and Android simdutf archives |
| `tools/se_protocol_gen/` | C++ and Android Java protocol code generation |
| `prebuilt/android/` | Release native libraries for supported Android ABIs |

## Runtime architecture

```text
Android application
       |
       v
SweetEditor (Android View)
       |
       +---- Android input / IME / lifecycle / Canvas drawing
       |
       v
Java EditorCore facade
       |
       v
JNI entry points (jni_entry.cpp)
       |
       v
C++ EditorCore
       |
       +---- Document / Piece Table
       +---- Text layout / viewport
       +---- Selection / caret / gesture semantics
       +---- Decorations / diagnostics / folding
       +---- Undo / redo / editing transactions
       |
       v
Structured render and action payloads
       |
       v
Java protocol decoder -> Android Canvas / Paint
```

## Separation of responsibilities

### C++ core

The C++ core owns document and editing semantics. It does not own Android View objects and does not draw directly. It provides stable data contracts for document changes, editing actions, layout results, hit testing, decorations, and render payloads.

### Android library

The Android library owns host-specific behavior: View measurement and drawing, Android input events, IME integration, Java model types, JNI conversion, and native library loading. Android-specific implementation belongs in `sweeteditor/src/main/`.

### Demo application

The `:app` module demonstrates integration and hosts sample files and syntax assets in `app/src/main/assets/`.

## Native build

The Android Gradle Plugin configures CMake with the Android NDK toolchain. The build is restricted to:

- `arm64-v8a`
- `x86_64`

The native library uses C++17 and statically links the Android ABI-specific simdutf archive. Non-Android CMake toolchains fail during configuration.

## Protocol ownership

`include/sweeteditor/protocol.h` and the related core headers define the protocol contract. `tools/se_protocol_gen/config.yml` generates the C++ codec and Android Java protocol models. A protocol change must update the source contract and regenerate both outputs in the same change.

## Build entry points

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

The Android APK workflow verifies that both native ABI libraries are packaged into the APK.
