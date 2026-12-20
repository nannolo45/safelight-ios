"""Writes the SideStore/AltStore source JSON for the newest Safelight build.
Usage: make-source.py <version> <build> <date> <size> <raw base url> <notes>"""
import json, sys

ver, build, date, size, raw, notes = sys.argv[1:7]
source = {
    "name": "Safelight",
    "identifier": "dev.spektracam.safelight.source",
    "subtitle": "Film camera",
    "iconURL": f"{raw}/icon.png",
    "tintColor": "#C4402F",
    "apps": [{
        "name": "Safelight",
        "bundleIdentifier": "dev.spektracam.safelight",
        "developerName": "Safelight",
        "subtitle": "Film camera with spektrafilm looks",
        "localizedDescription": "Safelight for iPhone.",
        "iconURL": f"{raw}/icon.png",
        "tintColor": "#C4402F",
        "category": "photo-video",
        "versions": [{
            "version": ver,
            "buildVersion": build,
            "date": date,
            "localizedDescription": notes or f"Build {build}",
            "downloadURL": f"{raw}/Safelight.ipa",
            "size": int(size),
            "minOSVersion": "17.0",
        }],
        "appPermissions": {
            "entitlements": [],
            "privacy": {
                "NSCameraUsageDescription": "Safelight needs the camera to take photos.",
                "NSPhotoLibraryAddUsageDescription": "Safelight saves your photos to the Photos library.",
            },
        },
    }],
    "news": [],
}
print(json.dumps(source, indent=2))
