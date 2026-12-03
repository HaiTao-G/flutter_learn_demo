# 项目长期记忆 — flutter_learn_demo

## 环境
- Flutter SDK：`D:\develop_tools\flutter`（3.47.4 stable / Dart 3.13.3）
- Android SDK：`G:\develop_tools\Android\Sdk`（cmdline-tools **23.0**）
- Gradle 用户目录：`D:\develop_tools\repository\gradle_repository`
- 已装 NDK：`28.2.13676358`（r28c，2.2G）与 `30.0.16248370`（2.1G）

## 约定与坑
- **`android/app/build.gradle.kts` 里 `ndkVersion = flutter.ndkVersion`（= 28.2.13676358，已装好）**，
  与 Flutter 官方模板一致。若将来升级 Flutter 导致默认 NDK 变了，需要先手动装好再构建，
  否则会再次触发下面这个自动下载失败。
  当初会失败的**真实根因**（勿再误判为 sdkmanager 的 bug）：
  cmdline-tools 23.0 的 `sdkmanager.bat` 已是转发到 `android.exe` 的壳，而 cmd.exe 的
  批处理参数分隔符包含 `;`；Gradle/Java 传参时不加引号，`ndk;28.2.13676358` 被拆成
  `ndk` + `28.2.13676358` 两个包名 → `Package ndk not found.` / `Package 28.2.13676358 not found.`。
  （shim 本身没 bug，手工加引号调用是正常的；`android.exe` 直接收 `ndk;x.y.z` 也能正常归一化。）
- **要装 28.2.13676358（= NDK r28c）用这条命令**（已验证可下载，713 MB）：
  `G:\develop_tools\Android\Sdk\cmdline-tools\latest\bin\android.exe --sdk=G:\develop_tools\Android\Sdk sdk install ndk/28.2.13676358`
  或用 Android Studio 的 SDK Manager → SDK Tools → Show Package Details。
  手动 zip 方案：`https://dl.google.com/android/repository/android-ndk-r28c-windows.zip`
  （sha1 `086bba43ff2f5eb0e387b15c8278bb4e0d89ba1d`），解压后确保
  `Sdk\ndk\28.2.13676358\source.properties` 存在。
- 本项目 AGP 9.1.0 + Kotlin 2.4.0，`gradle.properties` 中 `android.newDsl=false` /
  `android.builtInKotlin=false` 是 Flutter 模板迁移加的临时开关，AGP 10 会移除。
- Windows 上 Gradle 偶发 `...lock (拒绝访问。)`，属环境干扰（沙箱/杀软），
  Flutter 的重试通常能过；必要时先 `gradlew --stop`。
