# Release & Signing

How to produce a signed release build of NEET Mitos. This is a **controlled
local beta**: the artifacts are for sideloading and real-device testing, not a
store listing. See `CHANGELOG.md` and the "Release status" section of
`README.md` for what is and isn't in scope.

## Why signing is enforced

`android/app/build.gradle.kts` **hard-fails** a release build when
`android/key.properties` is missing. This is deliberate: an earlier build
silently fell back to the public, well-known **debug** key when the keystore was
absent, producing an APK that looked valid and installable but could be forged
by anyone. A release variant must therefore always be signed with the real
release key, or the build stops.

To build an unsigned-by-intent local variant, use the debug flow instead
(`flutter run` or `flutter build apk --debug`), which never touches the signing
block.

## Keystore

The release keystore is **not** stored in the repository. On the build machine
it lives outside the project tree:

```
~/keystores/mitosis-upload-keystore.p12   (PKCS12, alias "upload")
```

Both the keystore and its password are sensitive. Treat them like any other
credential:

- **Back them up.** If the keystore is lost you cannot ship updates that Android
  accepts as coming from this app; if it is leaked, an attacker can.
- **Never commit them.** `.gitignore` already excludes `android/key.properties`,
  `**/*.jks`, and `**/*.keystore`. Keep the keystore outside the repo anyway.
- **Rotate deliberately.** For a future store publication, generate a fresh key
  under your own control and follow the platform's key-rotation guidance.

## `android/key.properties`

A gitignored file at `android/key.properties` supplies the signing credentials:

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=upload
storeFile=/absolute/path/to/mitosis-upload-keystore.p12
```

`storeFile` may be absolute or relative to `android/app/`. The passwords are the
ones chosen when the keystore was created; they are **not** recorded anywhere in
this repository.

## Regenerating the keystore

Only needed on a fresh machine or when deliberately rotating keys. Requires a
JDK (`keytool` on `PATH`, e.g. the Android toolchain JDK).

```bash
mkdir -p ~/keystores
keytool -genkeypair \
  -keystore ~/keystores/mitosis-upload-keystore.p12 \
  -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload \
  -storepass '<choose-a-password>' \
  -keypass  '<choose-a-password>' \
  -dname "CN=NEET Mitos, OU=NEET Mitos Mobile, O=NEET Mitos, L=Local, ST=Local, C=IN"
```

Then write `android/key.properties` with the same password and path.

## Building

### Build JDK

The Android release build needs a **full JDK 21 or newer** (a real `javac`),
not a JRE and not JDK 17. Two distinct failure modes await the wrong choice:

- **JRE-only / no compiler** — the system `java` here
  (`/usr/lib/jvm/java-25-openjdk`) ships no `javac`, so Gradle stops with
  `Toolchain installation '…/java-25-openjdk' does not provide the required
  capabilities: [JAVA_COMPILER]`.
- **JDK 17** — compiles, but this project's 2026-era toolchain (AGP 9.3.1 /
  Gradle 9.5) runs lint on Java 21 APIs, so a JDK 17 lint pass crashes with
  `NoSuchMethodError: java.util.List.removeLast()`.

Point `JAVA_HOME` at a complete JDK 21+ before building. On this machine a
Temurin 21 is installed at `~/android-toolchain/jdk21`:

```bash
export JAVA_HOME=/home/ankarranjan/android-toolchain/jdk21
export PATH="$JAVA_HOME/bin:$PATH"
```

To provision one elsewhere, download a Temurin/Corretto **JDK** (not JRE) 21+
for your architecture and extract it; no system package manager is required.

### Build commands

Release builds read cloud/AI configuration from a gitignored
`.dart-defines.local.json` (see `README.md` §Configuration). For the local beta
those defines are optional — with none supplied the app builds in guest/local
mode with cloud sync and the AI proxy disabled, which is the intended default.

```bash
# Signed release APK, split per ABI (requires android/key.properties)
flutter build apk --release --split-per-abi

# Web PWA shell (guest/local)
flutter build web --release
```

Output:

- APKs: `build/app/outputs/flutter-apk/app-*-release.apk`
- Web: `build/web/`

## Verifying a release build

```bash
# Confirm the APK is signed with the release key, not the debug key.
$ANDROID_HOME/build-tools/<ver>/apksigner verify --print-certs \
  build/app/outputs/flutter-apk/app-arm64-v64-release.apk
```

The signer certificate should match the release keystore's fingerprint
(`keytool -list -v` on the `.p12`), **not** the Android debug certificate.