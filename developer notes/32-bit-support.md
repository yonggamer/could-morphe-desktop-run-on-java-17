# Adding 32-bit support

If 32-bit support is added, the following six files must be updated:

- `yonggamer/morphe-desktop/build.gradle.kts`
  - Add every supported 32-bit target to the `skikoPlatformRuntimes` dependency list.
  - This list resolves the Skiko runtime artifacts that `GenerateBootstrapConstantsTask` hashes.
  - Only add a target if the selected Skiko version publishes that runtime artifact.
- `yonggamer/morphe-desktop/src/main/kotlin/app/morphe/MorpheLauncher.kt`
  - Add 32-bit Java architecture values such as `x86`, `i386`, and `i686` to `isSupportedArch`.
  - Without this change, the GUI launcher exits before bootstrap/download can run on a 32-bit Java runtime.
- `yonggamer/morphe-desktop/buildSrc/src/main/java/app/morphe/tasks/GenerateBootstrapConstantsTask.java`
  - Add SHA-256 generation for each supported 32-bit Skiko runtime artifact.
  - Add each 32-bit target to the generated `BootstrapConstants.SKIKO_HASHES` map.
- `yonggamer/morphe-desktop/gradle/libs.versions.toml`
  - Add Compose Desktop 32-bit dependency aliases for every supported operating system.
  - Add those aliases to the `compose-desktop` bundle.
  - Only add an alias if the selected Compose version actually publishes that 32-bit artifact.
- `yonggamer/morphe-desktop/src/main/kotlin/app/morphe/engine/PlatformDetector.kt`
  - Detect 32-bit Java architectures such as `x86`, `i386`, and `i686`.
  - Map each supported OS/architecture combination to the correct target identifier, such as `windows-x86` or `linux-x86`.
- `yonggamer/morphe-desktop/src/test/kotlin/app/morphe/engine/BootstrapDownloaderVerificationTest.kt`
  - Add every supported 32-bit target to `expectedPlatforms`.
  - Keep the SHA-256 verification loop for all generated platform hashes.

The first two files are additional requirements discovered outside the four files changed by PR 399. The remaining four files are the files changed by PR 399 for Windows ARM64 support.

32-bit support is platform-specific. Modern Compose and Skiko releases may not publish 32-bit artifacts for every operating system, so artifact availability must be verified before adding a target. macOS 32-bit support is generally not available in modern macOS/Java environments.
