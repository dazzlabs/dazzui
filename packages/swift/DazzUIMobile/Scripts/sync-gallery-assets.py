#!/usr/bin/env python3
"""Sync canonical DazzUIMobile GalleryAssets into CrossSwift example sources.

Only sections delimited by `BEGIN/END DAZZUI GALLERY ASSETS` markers are
updated; app-specific wrappers, localization, and adapters stay local to
CrossSwift.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PACKAGE_ROOT = Path(__file__).resolve().parent.parent
GALLERY_ASSETS = PACKAGE_ROOT / "GalleryAssets"
ICON_SWIFT = PACKAGE_ROOT / "Sources" / "DazzUIMobile" / "Views" / "Icon" / "Icon.swift"


def load_icon_swift_phosphor_paths() -> dict[str, str]:
    text = ICON_SWIFT.read_text(encoding="utf-8")
    match = re.search(
        r"private func phosphorSVGPath\(for name: IconName\) -> String \{(.*?)\n\}",
        text,
        re.DOTALL,
    )
    if not match:
        raise RuntimeError(f"Could not locate phosphorSVGPath(for:) in {ICON_SWIFT}")
    paths: dict[str, str] = {}
    for names_raw, svg_path in re.findall(
        r'case ([^:]+):\s*return "([^"]+)"', match.group(1)
    ):
        for name in names_raw.split(","):
            paths[name.strip().lstrip(".")] = svg_path
    return paths


def resolve_icon_catalog() -> tuple[dict, dict[str, str]]:
    catalog = json.loads((GALLERY_ASSETS / "phosphor-icons.json").read_text(encoding="utf-8"))
    icon_swift_paths = load_icon_swift_phosphor_paths()
    resolved: dict[str, str] = {}
    for icon_id, spec in catalog["icons"].items():
        if "iconSwift" in spec:
            ref = spec["iconSwift"]
            if ref not in icon_swift_paths:
                raise KeyError(f"Icon.swift missing phosphor case '{ref}' for '{icon_id}'")
            resolved[icon_id] = icon_swift_paths[ref]
        elif "svgPath" in spec:
            resolved[icon_id] = spec["svgPath"]
        else:
            raise ValueError(f"Icon '{icon_id}' must define 'iconSwift' or 'svgPath'")
    return catalog, resolved


def render_arkui_icons(catalog: dict, resolved: dict[str, str]) -> str:
    blocks: list[str] = []
    for entry in catalog["targets"]["swiftArkUI"]:
        svg = resolved[entry["icon"]]
        lines: list[str] = []
        if "doc" in entry:
            lines.append(f'  /// {entry["doc"]}')
        lines.append(f'  public static let {entry["name"]} =')
        lines.append(f'    "{svg}"')
        blocks.append("\n".join(lines))
    return "\n\n".join(blocks)


def render_compose_icons(catalog: dict, resolved: dict[str, str]) -> str:
    blocks: list[str] = []
    for entry in catalog["targets"]["swiftCompose"]:
        svg = resolved[entry["icon"]]
        blocks.append(f'  public static let {entry["name"]}: String =\n    "{svg}"')
    return "\n\n".join(blocks)


def render_arkui_themes() -> str:
    data = json.loads((GALLERY_ASSETS / "arkui-themes.json").read_text(encoding="utf-8"))
    roles: list[str] = data["roles"]
    presets: list[dict] = data["presets"]
    derived: dict[str, dict[str, str]] = data["derivedTokens"]

    out: list[str] = [
        "/// Curated HarmonyOS Design color scheme presets with paired Light and Dark",
        "/// `WithTheme` (`CustomColors`) palettes.",
        "public enum ArkUIThemePreset: Int, CaseIterable, Equatable {",
    ]
    for p in presets:
        out.append(f'  case {p["id"]} = {p["rawValue"]}')
    out.append("")
    out.append("  public var displayName: String {")
    out.append("    switch self {")
    for p in presets:
        out.append(f'    case .{p["id"]}: return "{p["displayName"]}"')
    out.append("    }")
    out.append("  }")
    out.append("")
    out.append("  public var subtitle: String {")
    out.append("    switch self {")
    for p in presets:
        out.append(f'    case .{p["id"]}: return "{p["subtitle"]}"')
    out.append("    }")
    out.append("  }")
    out.append("")
    out.append("  public func palette(darkMode: Bool) -> ArkUIPalette {")
    out.append("    switch (self, darkMode) {")
    for idx, p in enumerate(presets):
        if idx > 0:
            out.append("")
        out.append(f'    // MARK: - {p["displayName"]}')
        for is_dark, key in ((False, "light"), (True, "dark")):
            flag = "true" if is_dark else "false"
            out.append(f'    case (.{p["id"]}, {flag}):')
            out.append("      return ArkUIPalette(")
            out.append(f"        darkMode: {flag},")
            scheme = p[key]
            for r_idx, role in enumerate(roles):
                comma = "," if r_idx < len(roles) - 1 else ""
                out.append(f"        {role}: {scheme[role]}{comma}")
            out.append("      )")
    out.append("    }")
    out.append("  }")
    out.append("}")
    out.append("")
    out.append("/// Complete HarmonyOS `CustomColors` token set passed into `Theme` (`WithTheme`).")
    out.append("public struct ArkUIPalette {")
    out.append("  public let darkMode: Bool")
    for role in roles:
        out.append(f"  public let {role}: UInt32")
    for token_name, pair in derived.items():
        out.append("")
        out.append(f"  public var {token_name}: UInt32 {{")
        out.append(f'    darkMode ? {pair["dark"]} : {pair["light"]}')
        out.append("  }")
    out.append("}")
    return "\n".join(out)


def render_material_themes() -> str:
    data = json.loads((GALLERY_ASSETS / "material-themes.json").read_text(encoding="utf-8"))
    roles: list[str] = data["roles"]
    presets: list[dict] = data["presets"]

    out: list[str] = [
        "/// Curated Material 3 color scheme presets, each with full 29-role Light & Dark",
        "/// tonal palettes applied live via `Theme`.",
        "public enum MaterialThemePreset: Int, CaseIterable, Equatable, Sendable {",
    ]
    for p in presets:
        out.append(f'  case {p["id"]} = {p["rawValue"]}')
    out.append("")
    out.append("  public var title: String {")
    out.append("    switch self {")
    for p in presets:
        out.append(f'    case .{p["id"]}: return "{p["title"]}"')
    out.append("    }")
    out.append("  }")
    out.append("")
    out.append("  public var subtitle: String {")
    out.append("    switch self {")
    for p in presets:
        out.append(f'    case .{p["id"]}: return "{p["subtitle"]}"')
    out.append("    }")
    out.append("  }")
    out.append("")
    out.append("  public func palette(dark: Bool) -> MaterialColorPalette {")
    out.append("    switch (self, dark) {")
    for p in presets:
        for is_dark, key in ((False, "light"), (True, "dark")):
            flag = "true" if is_dark else "false"
            out.append(f'    case (.{p["id"]}, {flag}):')
            out.append("      return MaterialColorPalette(")
            out.append(f"        darkTheme: {flag},")
            scheme = p[key]
            for r_idx, role in enumerate(roles):
                comma = "," if r_idx < len(roles) - 1 else ""
                out.append(f"        {role}: {scheme[role]}{comma}")
            out.append("      )")
    out.append("    }")
    out.append("  }")
    out.append("}")
    out.append("")
    out.append("public struct MaterialColorPalette: Equatable, Sendable {")
    out.append("  public let darkTheme: Bool")
    for role in roles:
        out.append(f"  public let {role}: UInt32")
    out.append("}")
    return "\n".join(out)


def load_swift_template(rel_path: str) -> str:
    text = (GALLERY_ASSETS / rel_path).read_text(encoding="utf-8")
    lines = text.splitlines()
    idx = 0
    while idx < len(lines) and (lines[idx].startswith("import ") or lines[idx].strip() == ""):
        idx += 1
    return "\n".join(lines[idx:]).rstrip()


def replace_managed_section(file_path: Path, section_id: str, generated_body: str) -> tuple[bool, str]:
    original = file_path.read_text(encoding="utf-8")
    begin_re = re.compile(
        rf"^([ \t]*)// BEGIN DAZZUI GALLERY ASSETS \({re.escape(section_id)}\).*$",
        re.MULTILINE,
    )
    end_re = re.compile(
        rf"^[ \t]*// END DAZZUI GALLERY ASSETS \({re.escape(section_id)}\)$",
        re.MULTILINE,
    )
    begin_match = begin_re.search(original)
    end_match = end_re.search(original)
    if not begin_match or not end_match or end_match.start() < begin_match.end():
        raise RuntimeError(
            f"Missing or malformed managed section '{section_id}' in {file_path}"
        )
    replacement = (
        original[: begin_match.end()]
        + "\n"
        + generated_body
        + "\n"
        + original[end_match.start() :]
    )
    return replacement != original, replacement


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Sync DazzUIMobile GalleryAssets into CrossSwift example files."
    )
    parser.add_argument(
        "--crossswift",
        required=True,
        type=Path,
        help="Path to the CrossSwift repository root.",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Verify managed sections are up to date without writing files.",
    )
    args = parser.parse_args()

    crossswift_root = args.crossswift.resolve()
    catalog, resolved_icons = resolve_icon_catalog()

    targets: list[tuple[Path, str, str]] = [
        (
            crossswift_root / "Examples/SwiftArkUIGallery/Sources/Shared/PhosphorIcons.swift",
            "phosphor-icons-arkui",
            render_arkui_icons(catalog, resolved_icons),
        ),
        (
            crossswift_root / "Examples/SwiftComposeGallery/Sources/Shared/PhosphorIcons.swift",
            "phosphor-icons-compose",
            render_compose_icons(catalog, resolved_icons),
        ),
        (
            crossswift_root / "Examples/SwiftArkUIGallery/Sources/Theme/ArkUIThemes.swift",
            "arkui-themes",
            render_arkui_themes(),
        ),
        (
            crossswift_root / "Examples/SwiftComposeGallery/Sources/Theme/MaterialThemes.swift",
            "material-themes",
            render_material_themes(),
        ),
        (
            crossswift_root / "Examples/MobileUIGallery/Sources/Shared/GallerySharedViews.swift",
            "mobile-ui-gallery-components",
            load_swift_template("SwiftUI/MobileUIGalleryComponents.swift"),
        ),
        (
            crossswift_root / "Examples/UIKitDemo/UIKitDemo/UIKitWorkbenchView.swift",
            "uikit-demo-components",
            load_swift_template("SwiftUI/UIKitDemoComponents.swift"),
        ),
    ]

    drifted: list[Path] = []
    for file_path, section_id, body in targets:
        if not file_path.is_file():
            raise FileNotFoundError(f"Expected target file not found: {file_path}")
        changed, updated = replace_managed_section(file_path, section_id, body)
        if changed:
            drifted.append(file_path)
            if not args.check:
                file_path.write_text(updated, encoding="utf-8")

    if args.check:
        if drifted:
            print("Out-of-sync GalleryAssets managed sections:", file=sys.stderr)
            for path in drifted:
                print(f"  - {path.relative_to(crossswift_root)}", file=sys.stderr)
            return 1
        print("All GalleryAssets managed sections are up to date.")
        return 0

    if drifted:
        print(f"Updated {len(drifted)} file(s):")
        for path in drifted:
            print(f"  - {path.relative_to(crossswift_root)}")
    else:
        print("All GalleryAssets managed sections already up to date.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
