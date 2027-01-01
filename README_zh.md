<div align="center">

**简体中文** | [English](README.md)

# SweetEditor

### Android 代码编辑器内核 · C++17

基于 C++17 编辑引擎、Android View API 与 JNI 桥接实现的原生 Android 代码编辑器。

[![C++17](https://img.shields.io/badge/C++-17-blue.svg?logo=cplusplus)](https://isocpp.org/)
[![平台](https://img.shields.io/badge/Platform-Android-brightgreen.svg)](#android-支持范围)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## 项目范围

SweetEditor 是一个真正的 Android Gradle 工程。Windows、macOS、iOS、Linux 桌面、OHOS、Flutter、Swing、Avalonia 和 Web 产品构建目标不再属于本仓库。

仓库根目录就是 Gradle 根工程，Android 应用和 Android Library 是一级模块：

- `:app`：可运行的 Android Demo 应用。
- `:sweeteditor`：Android Library、Java API、JNI 桥接与原生 C++ 集成。
- `src/`、`include/`：平台无关的 C++17 编辑器内核。
- `cmake/`：Android NDK 目标配置和原生构建公共逻辑。
- `prebuilt/android/`：按 Android ABI 分类的预编译产物。

## 核心能力

- Piece Table 文档存储与编辑操作。
- 增量文本布局、视口裁剪和渲染模型生成。
- 语法/语义装饰、诊断、代码折叠、Snippet、Linked Editing 与补全扩展点。
- 通过 Android View、Java API 和 JNI 使用原生编辑器状态。
- 使用 Android ABI 对应的 simdutf 静态库加速 Unicode 处理。

## Android 支持范围

- 最低 Android API：21。
- compileSdk：34。
- NDK：28.2.13676358。
- CMake：3.22.1。
- C++ 标准：C++17。
- ABI：`arm64-v8a`、`x86_64`。
- Gradle Wrapper：9.4.1。
- Android Gradle Plugin：8.13.2。
- JDK：21。

## 构建

使用 Android Studio 打开仓库根目录，或执行：

```bash
./gradlew :app:assembleDebug
```

构建 Android Library：

```bash
./gradlew :sweeteditor:assembleRelease
```

安装 Android NDK 和 CMake 后，可构建两个 ABI 的独立原生 Release 库：

```bash
export ANDROID_NDK=/path/to/android-ndk
bash scripts/build-release.sh
```

脚本输出：

- `prebuilt/android/arm64-v8a/libsweeteditor.so`
- `prebuilt/android/x86_64/libsweeteditor.so`

## 仓库结构

```text
app/                         Android Demo 应用
sweeteditor/                 Android Library、Java API 与 JNI 桥接
gradle/                      Wrapper 与版本目录
include/sweeteditor/         C++ 公共头文件和 API 契约
src/                         C++17 编辑器内核
cmake/                       Android NDK CMake 配置
3dparty/                     第三方源码与 Android simdutf 静态库
tests/                       原生核心测试
tools/se_protocol_gen/       C++ 与 Android Java 协议生成器
prebuilt/android/            Android ABI Release 库
docs/                        架构、API 与贡献文档
```

## 文档

- [架构设计](docs/zh/architecture.md)
- [Android API](docs/zh/api-platform-android.md)
- [核心 API](docs/zh/api-editor-core.md)
- [参与共建](docs/zh/join.md)

## 许可证

MIT，详见 [LICENSE](LICENSE)。
