"""Wrap each platform installer in its own release ZIP."""

import argparse
from pathlib import Path
import zipfile


PACKAGES = {
    "api100_android": "app-api100-release.apk",
    "api101_android": "app-api101-release.apk",
    "api102_android": "app-api102-release.apk",
    "desktop_linux": "JsxposedX-linux-x64.tar.gz",
    "desktop_macos": "JsxposedX-macos.dmg",
    "desktop_windows": "JsxposedX-windows-x64.zip",
}


def package_release(artifacts: Path, output: Path, tag: str) -> list[Path]:
    version = tag.removeprefix("V").removeprefix("v")
    if not version or any(character in version for character in "/\\"):
        raise ValueError(f"Invalid release tag {tag!r}")

    sources = {}
    for platform, filename in PACKAGES.items():
        matches = [path for path in artifacts.rglob(filename) if path.is_file()]
        if len(matches) != 1:
            raise ValueError(f"Expected one {filename}, found {len(matches)}")
        sources[platform] = matches[0]

    output.mkdir(parents=True, exist_ok=True)
    if any(output.iterdir()):
        raise ValueError("Release output directory must be empty")

    packages = []
    for platform, source in sources.items():
        destination = output / f"Jsxposedx_v{version}_{platform}.zip"
        with zipfile.ZipFile(
            destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9
        ) as archive:
            archive.write(source, arcname=source.name)
        packages.append(destination)
        print(destination.name)
    return packages


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--artifacts", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--tag", required=True)
    arguments = parser.parse_args()
    package_release(arguments.artifacts, arguments.output, arguments.tag)
