from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")
if not manifest.exists():
    raise SystemExit("AndroidManifest.xml was not generated")

text = manifest.read_text(encoding="utf-8")
permissions = [
    '    <uses-permission android:name="android.permission.RECORD_AUDIO"/>',
    '    <uses-permission android:name="android.permission.INTERNET"/>',
    '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
]
for permission in permissions:
    if permission not in text:
        text = text.replace("<application", permission + "\\n    <application", 1)

queries = """    <queries>
        <intent>
            <action android:name="android.speech.RecognitionService" />
        </intent>
    </queries>
"""
if "<queries>" not in text:
    text = text.replace("<application", queries + "    <application", 1)

manifest.write_text(text, encoding="utf-8")

# flutter_local_notifications needs Java core library desugaring on Android.
gradle = Path("android/app/build.gradle.kts")
if not gradle.exists():
    raise SystemExit("android/app/build.gradle.kts was not generated")

build = gradle.read_text(encoding="utf-8")
compile_options = "compileOptions {"
if compile_options not in build:
    raise SystemExit("Could not find compileOptions in app/build.gradle.kts")

if "isCoreLibraryDesugaringEnabled = true" not in build:
    build = build.replace(
        compile_options,
        compile_options + "\\n        isCoreLibraryDesugaringEnabled = true",
        1,
    )

dependency = 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'
if dependency not in build:
    if "dependencies {" in build:
        build = build.replace("dependencies {", "dependencies {\\n    " + dependency, 1)
    else:
        build += "\\ndependencies {\\n    " + dependency + "\\n}\\n"

gradle.write_text(build, encoding="utf-8")
