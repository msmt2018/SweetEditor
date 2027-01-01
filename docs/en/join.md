# Contributing

This repository is an Android Gradle project. Keep product code and build logic Android-only; Windows may still be used as a development host for Android builds.

## Suggested reading order

1. `docs/en/architecture.md`
2. `docs/en/api-editor-core.md`
3. `docs/en/api-platform-android.md`
4. `include/sweeteditor/`
5. `src/`
6. `sweeteditor/src/main/`
7. `docs/en/guide-adding-decoration-type.md`

## Repository map

```text
app/                         Android demo application
sweeteditor/                 Android library, Java facade and JNI bridge
gradle/                      Gradle wrapper and version catalog
include/sweeteditor/         Public C++ headers
src/                         C++17 editor engine
cmake/                       Android NDK build configuration
3dparty/                     Third-party sources and Android prebuilt dependencies
tests/                       Native core tests
tools/se_protocol_gen/       C++ and Android Java protocol generator
prebuilt/android/            arm64-v8a and x86_64 native libraries
docs/                        Architecture and Android API documentation
```

## Layer responsibilities

- **C++ core**: document storage, editing operations, layout, decorations, input semantics, and protocol contracts.
- **Android library**: public Android View API, lifecycle integration, Java models, JNI entry points, and native library packaging.
- **Demo application**: Android integration examples and sample assets.
- **Gradle**: the repository root owns plugin management, dependency versions, and module inclusion.
- **CMake**: configured through the Android Gradle Plugin and Android NDK toolchain. Non-Android toolchains are rejected.

## Build and verify

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

The Android CI workflow verifies that the APK contains both `arm64-v8a/libsweeteditor.so` and `x86_64/libsweeteditor.so`.

## Contribution rules

- Keep Android-specific APIs in `:sweeteditor` or `:app`.
- Keep reusable editor semantics in `src/` and public contracts in `include/sweeteditor/`.
- Do not add non-Android platform targets, SDKs, native toolchains, or prebuilt binaries.
- Update the C++ and Android Java protocol generator outputs together when changing protocol contracts.
- Preserve ABI coverage for `arm64-v8a` and `x86_64`.
