# 参与共建

本仓库是 Android Gradle 工程。产品源码和构建目标仅面向 Android；Windows 可以作为 Android 构建的开发主机，但不再是产品目标平台。

## 建议阅读顺序

1. `docs/zh/architecture.md`
2. `docs/zh/api-editor-core.md`
3. `docs/zh/api-platform-android.md`
4. `include/sweeteditor/`
5. `src/`
6. `sweeteditor/src/main/`
7. `docs/zh/guide-adding-decoration-type.md`

## 仓库地图

```text
app/                         Android Demo 应用
sweeteditor/                 Android Library、Java 门面与 JNI 桥接
gradle/                      Gradle Wrapper 和版本目录
include/sweeteditor/         C++ 公共头文件
src/                         C++17 编辑器内核
cmake/                       Android NDK 构建配置
3dparty/                     第三方源码与 Android 预编译依赖
tests/                       原生核心测试
tools/se_protocol_gen/       C++ 和 Android Java 协议生成器
prebuilt/android/            arm64-v8a、x86_64 原生库
docs/                        架构与 Android API 文档
```

## 分层职责

- **C++ 核心层**：文档存储、编辑操作、布局、装饰、输入语义和协议契约。
- **Android Library**：Android View 公共 API、生命周期集成、Java 模型、JNI 入口和原生库打包。
- **Demo 应用**：Android 集成示例和样例资源。
- **Gradle**：仓库根目录负责插件管理、依赖版本和模块声明。
- **CMake**：由 Android Gradle Plugin 和 Android NDK toolchain 配置，拒绝非 Android toolchain。

## 构建与验证

```bash
./gradlew :app:assembleDebug
./gradlew :sweeteditor:assembleRelease
```

Android CI 会检查 APK 是否同时包含 `arm64-v8a/libsweeteditor.so` 和 `x86_64/libsweeteditor.so`。

## 贡献约束

- Android 专属 API 放在 `:sweeteditor` 或 `:app`。
- 可复用的编辑语义放在 `src/`，公共契约放在 `include/sweeteditor/`。
- 不新增非 Android 产品平台、SDK、原生工具链或预编译二进制。
- 修改协议契约时，同步维护 C++ 与 Android Java 生成器输出。
- 保持 `arm64-v8a` 和 `x86_64` 两种 ABI 覆盖。
