"""Replace server-panic's tracked tree in a NEW branch; never force-push main."""
from pathlib import Path
import shutil
import subprocess
import tempfile

SOURCE = Path(__file__).resolve().parents[1]
REMOTE = "https://github.com/sdchoi1981/server-panic.git"
REPO = "sdchoi1981/server-panic"
BRANCH = "feature/cable-cleanup-v10-alpha"
ARCHIVE = "archive/data-center-tycoon-rc76"

def run(args, cwd=None):
    subprocess.run(args, cwd=cwd, check=True)

if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="cable-import-") as tmp:
        dest = Path(tmp) / "repo"
        run(["git", "clone", "--branch", "main", REMOTE, str(dest)])
        run(["git", "rev-parse", "--verify", f"origin/{ARCHIVE}"], dest)
        run(["git", "switch", "-c", BRANCH], dest)
        run(["git", "rm", "-r", "--ignore-unmatch", "."], dest)
        for path in SOURCE.iterdir():
            if path.name in {".git", ".godot", "captures", "export", "__pycache__"}:
                continue
            if path.is_dir():
                shutil.copytree(path, dest / path.name, dirs_exist_ok=True, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
            else:
                shutil.copy2(path, dest / path.name)
        run(["git", "add", "-A"], dest)
        run(["git", "diff", "--cached", "--stat"], dest)
        run(["git", "commit", "-m", "Replace Data Center Tycoon with Cable Cleanup v1.0 Alpha"], dest)
        run(["git", "push", "-u", "origin", BRANCH], dest)
        if shutil.which("gh"):
            run(["gh", "pr", "create", "--repo", REPO, "--base", "main", "--head", BRANCH,
                 "--title", "Cable Cleanup v1.0 Alpha - Integrated Workshop", "--body", "Replace project; RC76 preserved on archive branch. Godot CI required before merge."], dest)
        else:
            print(f"Open PR at https://github.com/{REPO}/compare/main...{BRANCH}?expand=1")
