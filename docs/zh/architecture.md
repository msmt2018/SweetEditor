# SweetEditor 架构设计

## 项目范围

SweetEditor 是一个 Android Gradle 工程。产品接入链路为 Android View + Java/Kotlin API + JNI + C++17 编辑器内核。其他平台适配器和产品构建目标不属于本仓库。

## 仓库模块

| 路径 | 职责 |
|---|---|
| `:app` | Android Demo 应用与集成示例 |
| `:sweeteditor` | Android Library、公开 View API、Java 模型、JNI 桥接与原生库打包 |
| `include/sweeteditor/` | C++ 公共头文件与稳定核心契约 |
| `src/` | 平台无关的 C++17 编辑器实现 |
| `cmake/` | Android NDK 目标配置 |
| `3dparty/` | 第三方源码依赖与 Android simdutf 静态库 |
| `tools/se_protocol_gen/` | C++ 和 Android Java 协议代码生成 |
| `prebuilt/android/` | 支持 ABI 的 Release 原生库 |

## 运行时架构

```text
Android 应用
    |
    v
SweetEditor（Android View）
    |
    +---- Android 输入 / IME / 生命周期 / Canvas 绘制
    |
    v
Java EditorCore 门面
    |
    v
JNI 入口（jni_entry.cpp）
    |
    v
C++ EditorCore
    |
    +---- Document / Piece Table
    +---- 文本布局 / 视口
    +---- 选区 / 光标 / 手势语义
    +---- 装饰 / 诊断 / 折叠
    +---- 撤销重做 / 编辑事务
    |
    v
结构化渲染与 Action payload
    |
    v
Java 协议解码 -> Android Canvas / Paint
```

## 职责边界

### C++ 核心层

C++ 核心负责文档和编辑语义，不持有 Android View 对象，也不直接执行 Android 绘制。它提供文档变更、编辑 Action、布局结果、命中测试、装饰和渲染 payload 等稳定数据契约。

### Android Library

Android Library 负责宿主平台行为：View 测量与绘制、Android 输入事件、IME 集成、Java 模型、JNI 转换和原生库加载。Android 专属实现放在 `sweeteditor/src/main/`。

### Demo 应用

`:app` 模块展示集成方式，样例文件和语法资源位于 `app/src/main/assets/`。

## 原生构建

Android Gradle Plugin 使用 Android NDK toolchain 配置 CMake。当前仅构建：

- `arm64-v8a`
- `x86_64`

原生库使用 C++17，并静态链接对应 Android ABI 的 simdutf 预编译库。非 Android CMake toolchain 会在配置阶段失败。

## 协议归属

`include/sweeteditor/protocol.h` 及相关核心头文件定义协议契约。`tools/se_protocol_gen/config.yml` 负责生成 C++ codec 和 Android Java 协议模型。协议变更必须在同一提交中更新源契约并重新生成两端产物。

## 构建入口

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

Android APK Workflow 会验证 APK 同时包含两个 ABI 的原生库。
