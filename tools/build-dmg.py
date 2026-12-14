"""Build a styled, reproducible DMG without driving the user's Finder UI."""
import pathlib
import sys

import dmgbuild


def main():
    if len(sys.argv) != 5:
        raise SystemExit("Usage: build-dmg.py stage output.dmg background.tiff version")
    stage, output, background = [pathlib.Path(p).resolve() for p in sys.argv[1:4]]
    version = sys.argv[4]
    for path in [stage / "Pizza².app", stage / "Installation.txt", background]:
        if not path.exists():
            raise SystemExit(f"Required installer input is missing: {path}")
    settings = {
        "format": "UDZO",
        "filesystem": "HFS+",
        "files": [str(stage / "Pizza².app"), str(stage / "Installation.txt")],
        "symlinks": {"Applications": "/Applications"},
        "background": str(background),
        "icon_locations": {
            "Pizza².app": (200, 254),
            "Applications": (560, 254),
            # Keep internal files outside the initial viewport, even if Finder shows hidden files.
            ".background.tiff": (200, 900),
            "Installation.txt": (560, 900),
        },
        "hide": ["Installation.txt"],
        # Finder's title bar occupies another 28 points above the 500-point content area.
        "window_rect": ((220, 180), (760, 528)),
        "icon_size": 144,
        "text_size": 16,
        "default_view": "icon-view",
        "include_icon_view_settings": True,
        "include_list_view_settings": False,
        "show_icon_preview": False,
        "arrange_by": None,
        "show_status_bar": False,
        "show_tab_view": False,
        "show_toolbar": False,
        "show_pathbar": False,
        "show_sidebar": False,
    }
    dmgbuild.build_dmg(str(output), f"Pizza² {version}", settings=settings)
    print(f"Styled installer ready: {output}")


if __name__ == "__main__":
    main()
