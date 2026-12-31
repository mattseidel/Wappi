#!/usr/bin/env python3
"""The tests play older releases out of git, where the addon is still Wuber/. For each commit given this makes a child
commit holding it as Wappi/ (same names as the fork's rebrand) and prints "name sha". Deterministic: the same input
gives the same sha. The tests read them as tags wappi/v<version> and old/<sha>.   Usage: python tools/translate-old.py REF [REF...]"""
import os, subprocess, sys, tempfile

def git(*args, data=None, env=None):
    return subprocess.run(["git", *args], input=data, env=env, check=True, capture_output=True).stdout

def rename(b):
    return b.replace(b"Wuber", b"Wappi").replace(b"wuber", b"wappi").replace(b"WUBER", b"WAPPI")

blobs = {}
def blob(sha):
    if sha not in blobs:
        old = git("cat-file", "blob", sha)
        blobs[sha] = sha if b"\0" in old[:8000] else git("hash-object", "-w", "--stdin", data=rename(old)).decode().strip()
    return blobs[sha]

with tempfile.TemporaryDirectory() as tmp:
    env = dict(os.environ, GIT_INDEX_FILE=os.path.join(tmp, "index"))
    for ref in sys.argv[1:]:
        rev = git("rev-parse", ref + "^{commit}").decode().strip()
        git("read-tree", rev, env=env)
        lines = []
        for row in git("ls-files", "-s", "-z", "--", "Wuber", env=env).split(b"\0"):
            if not row:
                continue
            meta, path = row.split(b"\t", 1)
            mode, sha, _ = meta.split()
            lines.append(b"0 " + b"0" * 40 + b"\t" + path)
            lines.append(mode + b" " + blob(sha.decode()).encode() + b"\t" + rename(path))
        if not lines:
            sys.exit(ref + " has no Wuber/ folder")
        git("update-index", "-z", "--index-info", data=b"\0".join(lines) + b"\0", env=env)
        tree = git("write-tree", env=env).decode().strip()
        date = git("log", "-1", "--format=%cI", rev).decode().strip()
        who = dict(env, GIT_AUTHOR_NAME="Wappi", GIT_AUTHOR_EMAIL="noreply@users.noreply.github.com", GIT_AUTHOR_DATE=date,
                   GIT_COMMITTER_NAME="Wappi", GIT_COMMITTER_EMAIL="noreply@users.noreply.github.com", GIT_COMMITTER_DATE=date)
        new = git("commit-tree", tree, "-p", rev, "-m", "The old release under the Wappi names", env=who).decode().strip()
        print(ref, new, flush=True)
