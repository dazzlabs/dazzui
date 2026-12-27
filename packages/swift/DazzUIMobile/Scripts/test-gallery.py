"""Smoke-test the installed Unified Gallery on one explicit device, without sending data."""
import argparse
import json
import re
import subprocess
import time
import xml.etree.ElementTree as ET

PACKAGE = "dev.dazzlabs.dazzui.mobile.example"


class Gallery:
    def __init__(self, args):
        self.android = args.platform == "android"
        self.bridge = [args.bridge or ("adb" if self.android else "hdc"),
                       "-s" if self.android else "-t", args.device, "shell"]
        self.path = "/data/local/tmp/dazz-gallery-" + str(time.time_ns()) + (".xml" if self.android else ".json")

    def shell(self, *command):
        return subprocess.check_output(self.bridge + list(map(str, command)), timeout=25, text=True)

    def guard(self):
        if self.android:
            displays = self.shell("dumpsys", "window", "displays")
            primary = re.search(r"(?ms)^\s*Display: mDisplayId=0\b(.*?)(?=Display: mDisplayId=|\Z)", displays)
            # Android dropdowns have localized window names. Resolve their owner by window ID.
            focus = primary and re.search(r"mCurrentFocus=Window\{(\w+) ", primary[1])
            windows = self.shell("dumpsys", "window", "windows")
            focused = focus and any(
                row.startswith(focus[1] + " ") and re.search(r"mOwnerUid=.*? package=" + re.escape(PACKAGE) + r"\s", row)
                for row in re.split(r"Window #\d+ Window\{", windows)[1:]
            )
        else:
            processes = self.shell("aa", "dump", "-a")
            pid = re.search(r"process name \[" + re.escape(PACKAGE) +
                            r"\]\s+pid #(\d+)[^\n]*\s+state #FOREGROUND", processes)
            windows = self.shell("hidumper -s WindowManagerService -a '-a'")
            focus = re.search(r"(?m)^Focus window:\s*(\d+)", windows)
            focused = pid and focus and any(row[2:4] == [pid[1], focus[1]]
                                            for row in map(str.split, windows.splitlines()))
        if not focused:
            raise RuntimeError("DazzUI Mobile does not have focus")

    def controls(self):
        self.guard()
        if self.android:
            self.shell("uiautomator", "dump", self.path)
            root = ET.fromstring(self.shell("cat", self.path))
            return [n.attrib for n in root.iter("node") if n.get("package") == PACKAGE]
        self.shell("uitest", "dumpLayout", "-p", self.path)
        root = json.loads(self.shell("cat", self.path))

        def walk(node, owner=None):
            attrs = node["attributes"]
            owner = attrs.get("bundleName") or owner
            if owner == PACKAGE:
                yield attrs
            for child in node["children"]:
                yield from walk(child, owner)

        return list(walk(root))

    def expect(self, *labels):
        for _ in range(4):
            controls = {c.get("text"): c for c in self.controls() if c.get("text")}
            missing = set(labels) - controls.keys()
            if not missing:
                return controls
            time.sleep(0.5)
        raise RuntimeError(f"Missing {sorted(missing)} in {list(controls)}")

    def tap(self, label):
        control = self.expect(label)[label]
        left, top, right, bottom = map(int, re.findall(r"-?\d+", control["bounds"]))
        if not (0 <= left < right and 0 <= top < bottom):
            raise RuntimeError("Invalid control bounds")
        self.guard()
        command = ["input", "tap"] if self.android else ["uitest", "uiInput", "click"]
        self.shell(*command, (left + right) // 2, (top + bottom) // 2)
        time.sleep(0.8)

    def back(self):
        self.guard()
        if self.android:
            self.shell("input", "keyevent", "KEYCODE_BACK")
        else:
            self.shell("uitest", "uiInput", "keyEvent", "Back")
        time.sleep(0.9)

    def check_scrolled_return(self):
        title = "Disclosure & Type"
        for _ in range(5):
            controls = self.expect("Adaptive", "Themes")
            left, bottom, right, _ = map(int, re.findall(r"-?\d+", controls["Adaptive"]["bounds"]))
            if title in controls:
                _, top, _, end = map(int, re.findall(r"-?\d+", controls[title]["bounds"]))
                if 0 < top < end < bottom:
                    break
            if not (0 <= left < right and bottom > 0):
                raise RuntimeError("Invalid tab bounds")
            x = (left + right) // 2
            start, stop = int(bottom * 0.84), int(bottom * 0.33)
            self.guard()
            if self.android:
                self.shell("input", "swipe", x, start, x, stop, 440)
            else:
                self.shell("uitest", "uiInput", "swipe", x, start, x, stop, 1900)
            time.sleep(1)
        else:
            raise RuntimeError("Could not reach the last Catalog module")
        self.tap(title)
        self.expect("Typography")
        self.back()
        self.expect(title, "Display")
        if self.android:
            # The tab label alone cannot establish that the collapsed title survived.
            labels = [c.get("text") for c in self.controls()]
            if labels.count("Catalog") < 2:
                raise RuntimeError("Collapsed Catalog title missing after returning from detail")

    def run(self):
        if self.android:
            self.shell("am", "start", "-S", "-W", "-n", PACKAGE + "/.MainActivity")
        else:
            self.shell("aa", "force-stop", PACKAGE)
            self.shell("aa", "start", "-a", "EntryAbility", "-b", PACKAGE)
        time.sleep(2)
        self.expect("Catalog", "Flows", "Adaptive", "Themes", "Buttons", "Menus & Links", "10 Modules")
        self.tap("Menus & Links")
        self.expect("Choose action", "Long press for actions")
        self.tap("Choose action")
        self.tap("Pin")
        self.expect("Menu: Pin")
        self.tap("Themes")
        self.tap("Catalog")
        self.expect("Choose action", "Menu: Pin")
        self.tap("Interactive Inspector")
        folded = self.expect("Interactive Inspector")
        if "Disabled" in folded or "Loading" in folded:
            raise RuntimeError("Inspector controls stayed visible after collapse")
        self.tap("Interactive Inspector")
        self.expect("Disabled", "Loading")
        self.back()
        self.check_scrolled_return()
        self.tap("Flows")
        self.expect("Ship Date: 2026-06-20", "Schedule Release")
        print("PASS: launch, tabs, menu, inspector, scrolled return and compact release date")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platform", choices=["android", "harmony"])
    parser.add_argument("--device", required=True)
    parser.add_argument("--bridge", help="Path to adb or hdc")
    gallery = Gallery(parser.parse_args())
    try:
        gallery.run()
    finally:
        gallery.shell("rm", "-f", gallery.path)
