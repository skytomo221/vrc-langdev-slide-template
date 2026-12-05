"""Compile the package, examples and a freshly initialized template. No Git operations."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"

def main():
    global BUILD
    parser = argparse.ArgumentParser()
    parser.add_argument("--typst", default="typst")
    parser.add_argument("--output", default="build")
    args = parser.parse_args()
    BUILD = (ROOT / args.output).resolve()
    typst = str(Path(args.typst).resolve()) if Path(args.typst).exists() else args.typst
    BUILD.mkdir(parents=True, exist_ok=True)
    logs = BUILD / "logs"
    logs.mkdir(exist_ok=True)
    results = []
    def run(name, *command, cwd=ROOT):
        result = subprocess.run([typst, *map(str, command)], cwd=cwd, capture_output=True, encoding="utf-8")
        (logs / (name + ".log")).write_text(result.stdout + result.stderr, encoding="utf-8")
        if result.returncode:
            raise RuntimeError(name + " failed: " + result.stderr)
        # Missing optional fonts are permitted; every other compiler warning fails the check.
        warnings = [line for line in result.stderr.splitlines() if line.startswith("warning:")]
        unexpected = [line for line in warnings if not line.startswith("warning: unknown font family:")]
        if unexpected:
            raise RuntimeError(name + ": " + repr(unexpected))
        results.append({"check": name, "status": "passed", "font_warnings": len(warnings)})
        return result.stdout
    version = run("version", "--version")
    if not version.startswith("typst 0.15.1 "):
        raise RuntimeError("Typst 0.15.1 is required: " + version)
    with tempfile.TemporaryDirectory(prefix="package-test-", dir=BUILD) as temporary:
        packages = Path(temporary) / "packages"
        package = packages / "local/vrc-langdev-slide-template/0.1.0"
        package.mkdir(parents=True)
        # Explicit payload checks package completeness without exposing the repository root.
        for name in ("typst.toml", "lib.typ", "src", "assets", "template", "thumbnail.png"):
            source = ROOT / name
            if source.is_dir():
                shutil.copytree(source, package / name)
            else:
                shutil.copy2(source, package / name)
        for source in [*sorted((ROOT / "tests").glob("*.typ")), *sorted((ROOT / "examples").glob("*.typ"))]:
            run(source.stem, "compile", "--package-path", packages, "--root", ROOT, source, BUILD / (source.stem + ".pdf"))
        run("strong-no-marker", "compile", "--package-path", packages, "--root", ROOT,
            "--input", "marker=false", ROOT / "tests/strong-marker.typ", BUILD / "strong-no-marker.pdf")
        counters = run("closing-counter-query", "eval", "--package-path", packages, "--root", ROOT,
            "--in", ROOT / "tests/closing-counts.typ", "query(<count-test>).map(it => it.value)")
        (BUILD / "closing-counts.json").write_text(counters, encoding="utf-8")
        run("closing-off", "compile", "--package-path", packages, "--root", ROOT, "--input", "closing=false",
            ROOT / "tests/closing-counts.typ", BUILD / "closing-off.pdf")
        for name, source, inputs in (("closing-off-counts", "closing-counts", ("--input", "closing=false")), ("appendix-counts", "appendix-counts", ())):
            values = run(name + "-eval", "eval", "--package-path", packages, "--root", ROOT, *inputs,
                "--in", ROOT / ("tests/" + source + ".typ"), "query(<count-test>).map(it => it.value)")
            (BUILD / (name + ".json")).write_text(values, encoding="utf-8")
        project = Path(temporary) / "my-talk"
        run("init", "init", "--package-path", packages, "@local/vrc-langdev-slide-template:0.1.0", project)
        assert sorted(p.name for p in project.iterdir()) == ["main.typ"], "Theme must not be copied into the new project"
        assert (project / "main.typ").read_bytes() == (ROOT / "template/main.typ").read_bytes()
        run("template", "compile", "--package-path", packages, "main.typ", BUILD / "template.pdf", cwd=project)
        run("template-png", "compile", "--package-path", packages, "--format", "png", "--pages", "1", "--ppi", "51.3143", "main.typ", BUILD / "template-preview.png", cwd=project)
        run("showcase-png", "compile", "--package-path", packages, "--root", ROOT, "--format", "png", "--ppi", "164.2", ROOT / "examples/showcase.typ", BUILD / "showcase-{0p}.png")
        run("long-title-png", "compile", "--package-path", packages, "--root", ROOT, "--format", "png", "--pages", "1", "--ppi", "164.2", ROOT / "tests/long-title.typ", BUILD / "long-title.png")
        run("aspect-png", "compile", "--package-path", packages, "--root", ROOT, "--format", "png", "--ppi", "120", ROOT / "tests/aspect-ratio.typ", BUILD / "aspect-{0p}.png")
    (BUILD / "test-results.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
    print(f"Passed {len(results)} commands; logs: {logs}")

if __name__ == "__main__":
    main()
