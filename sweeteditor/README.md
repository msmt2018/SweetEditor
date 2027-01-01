# SweetEditor Android Library

SweetEditor provides a native Android code editor View backed by the repository's C++17 editing engine and Java/JNI bridge.

## Installation

Published artifacts are available from Maven Central:

```kotlin
repositories {
    google()
    mavenCentral()
}

dependencies {
    implementation("com.qiplat:sweeteditor:1.0.0-rc1")
}
```

## Requirements

- Android API 21 or newer.
- `compileSdk 34`.
- JDK 21 for repository builds.
- Android NDK `28.2.13676358` and CMake `3.22.1` when building from source.
- Native ABIs: `arm64-v8a` and `x86_64`.

## Features

- Native text editing, layout, selection, scrolling, folding, and undo/redo.
- Syntax and semantic spans, diagnostics, inlay hints, phantom text, and gutter icons.
- Completion, snippets, linked editing, search/replace, and provider extensions.
- Android IME, clipboard, gestures, selection handles, and popup integration.
- Runtime settings for wrapping, whitespace, line breaks, gutter behavior, and read-only mode.

## Quick start

Add the editor to an Android layout:

```xml
<com.qiplat.sweeteditor.SweetEditor
    android:id="@+id/editor"
    android:layout_width="match_parent"
    android:layout_height="match_parent" />
```

Initialize it from Java:

```java
import com.qiplat.sweeteditor.EditorTheme;
import com.qiplat.sweeteditor.SweetEditor;
import com.qiplat.sweeteditor.core.Document;

SweetEditor editor = findViewById(R.id.editor);
editor.applyTheme(EditorTheme.dark());
editor.loadDocument(new Document("Hello, SweetEditor!"));
```

Creating `SweetEditor` initializes `EditorCore`, which loads the native library automatically. Standalone `Document` constructors call JNI directly and do not load the library themselves; if a `Document` is created before any `SweetEditor` or `EditorCore` instance, call `System.loadLibrary("sweeteditor")` first.

## Build from source

Open the repository root in Android Studio, or run from the repository root:

```powershell
.\gradlew.bat :sweeteditor:assembleRelease
.\gradlew.bat :app:assembleDebug
```

The library build compiles the Android JNI bridge and packages both supported Android ABIs. The standalone release scripts also build Android-only native libraries into `prebuilt/android/`.

## Links

- [Android API reference](../docs/en/api-platform-android.md)
- [Architecture](../docs/en/architecture.md)
- [Changelog](CHANGELOG.md)
- [Repository](https://github.com/msmt2018/SweetEditor)
- [MIT License](../LICENSE)
