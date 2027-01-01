"""Initialize the pinned core submodule omitted by pub's Git checkout."""

import json
import subprocess
import sys
from pathlib import Path
from urllib.parse import urlsplit
from urllib.request import url2pathname


def main(package):
    config = package / ".dart_tool" / "package_config.json"
    if not config.is_file():
        raise SystemExit(f"Run flutter pub get in {package} first.")
    roots = {}
    for item in json.loads(config.read_text(encoding="utf-8"))["packages"]:
        if item["name"] in ("nativeapi", "cnativeapi"):
            uri = urlsplit(item["rootUri"])
            if uri.scheme != "file" or uri.netloc:
                raise SystemExit("Expected NativeAPI packages from the pub Git cache.")
            roots[item["name"]] = Path(url2pathname(uri.path)).resolve()

    if set(roots) != {"nativeapi", "cnativeapi"}:
        raise SystemExit("Missing NativeAPI packages. Run flutter pub get again.")
    repo = roots["cnativeapi"].parents[2]
    if not (repo / ".git").is_dir() or any(
        path != repo / "bindings" / "dart" / name for name, path in roots.items()
    ):
        raise SystemExit("Both NativeAPI packages must use the same Git checkout.")

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=repo, text=True).strip()

    revision = git("rev-parse", "HEAD")
    core = git("rev-parse", "HEAD:core")
    if not (repo / "core" / ".git").exists():
        # Pub clones from a local mirror, so the relative URL in .gitmodules
        # would resolve to a nonexistent sibling of that mirror.
        git("-c", "submodule.nativeapi.url=https://github.com/libnativeapi/nativeapi-core.git",
            "submodule", "update", "--init", "--depth", "1", "--", "core")
    if git("-C", "core", "rev-parse", "HEAD") != core or not (
        repo / "core" / "src" / "CMakeLists.txt"
    ).is_file():
        raise SystemExit(f"Expected core {core} in {repo}. Check the cached checkout.")
    print(f"NativeAPI {revision} with core {core}")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path.cwd())
