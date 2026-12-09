<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="120" height="120" alt="JsxposedX" />
</p>

<h1 align="center">JsxposedX</h1>

<p align="center">
  <b>Xposed/LSPosed and Frida workflow toolkit</b><br />
  A Flutter Android app for hook development, reverse engineering and runtime analysis
</p>

<p align="center">
  <b>English</b> · <a href="README_CN.md">简体中文</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0" /></a>
  <img src="https://img.shields.io/badge/Android-3DDC84.svg?logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/Flutter-stable-02569B.svg?logo=flutter&logoColor=white" alt="Flutter" />
</p>

---

<table align="center">
  <tr>
    <th align="center" width="50%">Website</th>
    <th align="center" width="50%">Releases</th>
  </tr>
  <tr>
    <td align="center"><a href="https://jsxposed.org"><b>jsxposed.org</b></a></td>
    <td align="center"><a href="https://jsxposed.org"><b>Download</b></a></td>
  </tr>
</table>

## Capabilities

| Module | What it does |
| --- | --- |
| Xposed Project | Project list, code editor and visual editor for Xposed/LSPosed modules |
| Frida Project | Script management, target switch, hook bundle and editor |
| AI Reverse | Conversational AI with APK context and SO analysis tools |
| Quick Functions | Toggle panel for common hooks (screenshot/capture detection, dialogs, hide Xposed/root, ...) |
| Crypto audit | Crypto audit log with a built-in JS editor |
| SO analysis | `ELF Info`, `Exports`, `Imports`, `JNI`, `Strings`, `Sections` |

> Main tabs are `Home`, `Project`, `Repository`, `Settings`. Home shows status cards for `AI`, `Root`, `Xposed`, `Frida` and `Zygisk module`. The `Repository` tab is currently a placeholder page.

## Xposed shells

The Android module ships several thin Xposed shells on top of a shared Flutter/hook core:

| Shell | Gradle flavor | Notes |
| --- | --- | --- |
| `api100` | `api100` | Legacy shell, uses the vendored `:libxposed:api` project, entry `com.jsxposed.x.MainHook` |
| `api101` | `api101` | Modern shell, uses `io.github.libxposed:api:101.0.1` |
| `api102` | `api102` | Modern shell, uses `io.github.libxposed:api:102.0.0` |

Shared code lives in `android/app/src/main/`: the Flutter UI, the hook core and the native bridge modules (`Pinia`, `StatusManagement`, `App`, `Project`, `ApkAnalysis`, `SoAnalysis`, `LSPosed`, `ZygiskFrida`).

## Build

This is not a plain Flutter-only app — device-side verification also involves the Android/Xposed side. Requires Flutter SDK, Android SDK with `adb`, and PowerShell on Windows (or a shell on macOS/Linux).

```powershell
flutter pub get
.\.buildScript\pigen_watch.ps1
.\.buildScript\run_install_debug.ps1
```

| Step | Notes |
| --- | --- |
| `pigen_watch` | Watches `lib/pigeons/**/*.dart`, generates the Dart bridge into `lib/generated` and the Kotlin bridge under `android/app/src/main/kotlin/...`; use `.buildScript/pigen_watch.sh` on macOS/Linux |
| `run_install_debug` | Builds, installs, cold-launches and `flutter attach`es; defaults to `api100Debug`, use `-GradleTask :app:installApi101Debug` to target another shell |
| Flavor release | `flutter build apk --flavor api101 --release` → `build/app/outputs/flutter-apk/app-api101-release.apk` |
| Gradle direct | `.\gradlew.bat :app:assembleApi101Release` or `.\gradlew.bat :app:bundleApi100Release` build a specific shell variant |
| Signing | Release signing is loaded from a local `android/key.properties` and keystore; neither is committed |

Both script families exist for Windows (`.ps1`) and macOS/Linux (`.sh`). Running `android/gradlew` without a task only prints Gradle help — it does not build or install.

## Related repositories

| Repository | Purpose |
| --- | --- |
| [dugongzi/jsxposedx-frida](https://github.com/dugongzi/jsxposedx-frida) | Frida module used by the Frida workflow |

## License

Distributed under **GNU GPL v3.0** ([LICENSE](LICENSE)).

## Disclaimer

This project has long adhered to free and open source sharing, aiming to lower the learning threshold and promote positive technology exchange.

### Intended use

This project is an open source technical research tool, acceptable only for legal purposes such as software debugging, program analysis, memory mechanism learning, development testing and authorized environment research.

The author develops and publishes this project to promote technical exchange and learning, and does not provide any support for cheating, bypassing protection, or guidance on illegal use.

The following acts are strictly prohibited:

- Cheating in online games, creating plug-ins, and automated illegal operations
- Interfering with the normal operation of the server or client
- Unauthorized modification of third-party program data
- Undermining the level playing field
- Any use that violates laws, regulations, or platform rules

### Responsibility

Users should ensure that their use complies with local laws, regulations and relevant service terms. Any direct or indirect consequences arising from the use, dissemination and secondary development of this project shall be borne by the user and have nothing to do with the author.

The disclosure of the source code does not encourage abuse. Any modification, distribution, commercialization or illegal use by a third party based on this project has nothing to do with the original author's position. The author has the right to refuse support for any violating use and may adjust, suspend or terminate the project's public content at any time. By continuing to use this project, you are deemed to have read and agreed to this statement.

### AI features

The built-in AI functions are general intelligent assistance modules, mainly used for data analysis, content interpretation, result screening, information organization, operation guidance, learning and research, and other scenarios that improve user efficiency. They are auxiliary services and are not directly involved in the operation control, data destruction, permission bypass, cheat execution or other illegal operations of any target program.

For convenience, the project provides a default AI interface access service. Users may also configure and use legally obtained third-party AI service interfaces as needed, without any mandatory restriction. If some AI functions involve server resources, model call costs, compute consumption or interface fees, the project may charge a reasonable cost for the related service; this fee only corresponds to the consumption of AI service resources and does not represent support or charges for any violating use.

AI output is automatically generated by the model and may contain errors, omissions, inaccuracies or content unsuitable for specific scenarios. It is for reference only — users should make their own judgment and bear the responsibility for their final use.

It is strictly prohibited to use the AI features of this project to:

- Produce plug-ins, assist cheating, or perform automated illegal operations
- Crack, attack or interfere with third-party systems
- Infringe on the legitimate rights and interests of others
- Violate laws, regulations and platform rules

Any action and consequence implemented by the user based on the AI functions of this project shall be borne by the user and have nothing to do with the project author. The author advocates using AI technology only for legal, legitimate and positive learning, research and efficiency scenarios, and opposes any abuse.
