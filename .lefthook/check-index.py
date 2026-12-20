"""Inspect the Git index, including partially staged files."""
import subprocess
import sys


def git(*args):
    return subprocess.check_output(["git", *args])


paths = git("ls-files", "-z").split(b"\0")
names = set()
for path in paths:
    key = path.decode(errors="surrogateescape").casefold()
    if key in names:
        sys.exit(f"Resolve case conflict for {path!r}")
    names.add(key)

added = git("diff", "--cached", "--name-only", "--diff-filter=A", "-z").split(b"\0")
changed = git("diff", "--cached", "--name-only", "--diff-filter=AMR", "-z")
for path in changed.split(b"\0"):
    if not path:
        continue
    entry = git("--literal-pathspecs", "ls-files", "-s", "--", path)
    if entry.startswith(b"160000 "):
        continue
    data = git("cat-file", "blob", b":" + path)
    if len(data) > 500 * 1024 and path in added:
        sys.exit(f"Keep new files below 500 KiB or use LFS for {path!r}")
    if b"\0" in data:
        continue
    text = data.decode(errors="replace")
    if any(line.startswith(("<<<<<<< ", ">>>>>>> ")) for line in text.splitlines()):
        sys.exit(f"Resolve conflict markers in {path!r}")
