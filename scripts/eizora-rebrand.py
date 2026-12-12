#!/usr/bin/env python3
"""Apply the Eizora Studio rebrand edits to the large files (CMakeLists.txt
and the theme JSONs) that are too big to push through the GitHub connector.
Idempotent: safe to run on an already-rebranded tree. The Android workflow
runs this before building; run it locally after a fresh clone too.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

EDITS = {
    "CMakeLists.txt": [
        ('set(DRIFT_UPDATE_FEED_URL "https://api.github.com/repos/CutWire-Studios/Drift/releases/latest"',
         'set(DRIFT_UPDATE_FEED_URL ""'),
        ('set(DRIFT_APP_ID "org.cutwire.Drift")', 'set(DRIFT_APP_ID "studio.eizora.app")'),
        ('set(DRIFT_APP_NAME "Drift")', 'set(DRIFT_APP_NAME "Eizora Studio")'),
        ('set(DRIFT_APP_ID "org.cutwire.Drift.Nightly")',
         'set(DRIFT_APP_ID "studio.eizora.app.nightly")'),
        ('set(DRIFT_APP_NAME "Drift Nightly")', 'set(DRIFT_APP_NAME "Eizora Studio Nightly")'),
        ('set(DRIFT_ANDROID_PACKAGE_NAME "org.cutwire.drift" CACHE STRING',
         'set(DRIFT_ANDROID_PACKAGE_NAME "studio.eizora.app" CACHE STRING'),
        ('"Android application id (use org.cutwire.drift.ci for side-by-side test builds)")',
         '"Android application id (use studio.eizora.app.ci for side-by-side test builds)")'),
        ('set(DRIFT_ANDROID_APP_NAME "Drift" CACHE STRING',
         'set(DRIFT_ANDROID_APP_NAME "Eizora Studio" CACHE STRING'),
    ],
}

THEME_EDITS = [
    ('"primary": "#F8B81C"', '"primary": "#0066FF"'),
    ('"primaryLiftedStrong": "#FFCD54"', '"primaryLiftedStrong": "#4DA3FF"'),
    ('"primaryLifted": "#FFC63B"', '"primaryLifted": "#2E8CFF"'),
    ('"primaryDisabled": "#A57B13"', '"primaryDisabled": "#7AA7D9"'),
    ('"primaryPressedStrong": "#D8A018"', '"primaryPressedStrong": "#0047B3"'),
    ('"primaryPressed": "#DDA419"', '"primaryPressed": "#0052CC"'),
    ('"primaryHover": "#FFC12A"', '"primaryHover": "#1A73FF"'),
    ('"searchHighlight": "#4DF8B81C"', '"searchHighlight": "#4D0066FF"'),
    ('"primaryForeground": "#221900"', '"primaryForeground": "#FFFFFF"'),
    ('"surfaceLearnFill": "#26F8B81C"', '"surfaceLearnFill": "#260066FF"'),
    ('"surfaceLearnArmed": "#59F8B81C"', '"surfaceLearnArmed": "#590066FF"'),
]
EDITS["resources/themes/light.json"] = THEME_EDITS
EDITS["resources/themes/dark.json"] = THEME_EDITS + [
    ('"accentOnPanel": "#F8B81C"', '"accentOnPanel": "#2E8CFF"'),
]


def main():
    for rel, pairs in EDITS.items():
        path = ROOT / rel
        text = path.read_text(encoding="utf-8")
        for old, new in pairs:
            if old in text:
                text = text.replace(old, new)
            elif new not in text:
                raise SystemExit(f"{rel}: neither old nor new text found for: {old}")
        path.write_text(text, encoding="utf-8")
        print(f"rebranded {rel}")


if __name__ == "__main__":
    main()
