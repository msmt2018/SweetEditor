# Android 接入实现标准

本文档定义本仓库 Android 适配层的实现契约。

## 模块边界

- `src/` 与 `include/sweeteditor/`：可复用编辑语义和 C++ 公共契约，不得引入 Android Framework 依赖。
- `sweeteditor/src/main/java/`：Android 公开 API、Java 模型、设置、协议解码和宿主集成。
- `sweeteditor/src/main/cpp/`：JNI 入口和 Android 专属原生桥接。
- `app/src/main/`：仅供 Demo 使用的应用代码和资源。

## 运行职责

1. Android View 接收触摸、键盘、焦点、尺寸和生命周期事件。
2. Java 门面规范化宿主事件并调用 JNI。
3. JNI 将 Android/Java 值转换为 C++ 核心值，并返回结构化结果。
4. Java 协议层解码返回的 payload。
5. View 使用 Android Canvas 和 Paint 绘制结果模型。

C++ 核心不得持有 Android View、Activity、Context、Bitmap、MotionEvent 或其他 Java UI 对象。

## JNI 要求

- Java native 声明与 C++ JNI 签名必须完全一致。
- 对可能抛出异常的 JNI 调用检查 pending exception；异常未处理时不得继续使用无效结果。
- 控制 LocalRef 生命周期，并在循环中及时释放局部引用。
- 不得在 JNI 调用之外保存 local reference。
- 暴露给 Java 的 native pointer 必须有唯一、明确的所有者和确定性释放路径。
- 未 Attach 的 native worker thread 不得调用 Android UI API。
- Java String 和 ByteBuffer 必须按显式长度转换，不得假设 NUL 终止。
- Wire protocol 编码必须明确且可版本化。除字段契约另有规定外，文本 payload 使用 UTF-8。

## Android View 要求

- 在 View 绘制生命周期内完成绘制，使用 Android Canvas/Paint。
- 在单一边界将 Android 输入坐标转换为 C++ 核心坐标契约。
- IME composing、selection、commit 和 surrounding-text 操作必须与 C++ 核心模型保持一致。
- Editor 实例销毁时解除监听并释放原生资源。
- 不得在静态对象或 JNI global reference 中意外持有 Activity/Context。

## 原生构建契约

- 使用 Android Gradle Plugin 和 Android NDK CMake 配置。
- C++ 标准为 C++17。
- 支持 ABI：`arm64-v8a`、`x86_64`。
- 使用 `ANDROID_STL=c++_static`。
- simdutf 必须按 ABI 选择；缺少预编译库时立即失败。
- 不得新增桌面、Apple、OHOS、Emscripten 或其他非 Android 构建目标。

## 协议生成

协议生成器只保留 C++ 核心和 Android Java 两个目标。修改协议字段、枚举或二进制布局时，必须同步更新 schema 并重新生成两端产物。不得只手工修改生成文件而不更新生成器源或 schema。

## 验证

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

CI 必须检查 APK 同时包含 `lib/arm64-v8a/libsweeteditor.so` 和 `lib/x86_64/libsweeteditor.so`。
