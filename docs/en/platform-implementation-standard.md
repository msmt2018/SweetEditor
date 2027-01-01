# Android Integration Standard

This document defines the implementation contract for the Android adapter in this repository.

## Module boundaries

- `src/` and `include/sweeteditor/`: reusable editor semantics and public C++ contracts. Do not add Android framework dependencies here.
- `sweeteditor/src/main/java/`: Android public API, Java models, settings, protocol decoding, and host integration.
- `sweeteditor/src/main/cpp/`: JNI entry points and Android-specific native bridge.
- `app/src/main/`: demo-only application code and assets.

## Runtime responsibilities

1. Android View receives pointer, keyboard, focus, size, and lifecycle events.
2. The Java facade normalizes host events and calls JNI.
3. JNI converts Android/Java values into core-owned C++ values and returns structured results.
4. The Java protocol layer decodes the returned payload.
5. The View draws the resulting model using Android Canvas and Paint.

The C++ core must not retain Android View, Activity, Context, Bitmap, MotionEvent, or other Java UI objects.

## JNI requirements

- Match Java native declarations and C++ JNI signatures exactly.
- Check pending Java exceptions after JNI calls that can throw; do not continue using invalid results.
- Bound local-reference lifetimes and release local references in loops.
- Do not store local references beyond the JNI call.
- Any native pointer exposed to Java must have a single documented owner and deterministic release path.
- Never call Android UI APIs from unattached native worker threads.
- Convert Java strings and byte buffers with explicit lengths; do not assume NUL termination.
- Keep the wire protocol encoding explicit and versioned. Text payloads use UTF-8 unless a field contract states otherwise.

## Android View requirements

- Keep drawing in the View rendering lifecycle and use the Android Canvas/Paint APIs.
- Convert Android input coordinates into the core coordinate contract at one boundary.
- Keep IME composing, selection, commit, and surrounding-text operations consistent with the C++ core model.
- Detach listeners and release native resources when the owning editor instance is disposed.
- Avoid retaining Activity or Context references in static objects or native global references.

## Native build contract

- Use Android Gradle Plugin and Android NDK CMake configuration.
- C++ language level is C++17.
- Supported ABIs are `arm64-v8a` and `x86_64`.
- Use `ANDROID_STL=c++_static`.
- Keep simdutf selection ABI-specific and fail fast when the archive is missing.
- Do not add desktop, Apple, OHOS, Emscripten, or other non-Android targets.

## Protocol generation

The protocol generator has two repository targets: C++ core and Android Java. Update the schema and regenerate both targets when changing protocol fields, enum values, or binary layouts. Do not hand-edit generated outputs without updating the generator source or schema.

## Verification

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

CI must inspect the APK and assert that both `lib/arm64-v8a/libsweeteditor.so` and `lib/x86_64/libsweeteditor.so` are present.
