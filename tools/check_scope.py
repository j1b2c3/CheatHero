# Codex 가 맡은 파일만 고쳤는지 검사 (범위 설명은 AGENTS.md). 커밋 안 한 것과 새 파일도 봄
# 사용: python tools/check_scope.py [기준, 기본 origin/main]
import re, subprocess, sys

ALLOW = re.compile(r"""
    scripts/ui/.+
  | scenes/.+
  | assets/(?!sfx/).+
  | data/lang_en\.json
  | docs/images/.+
  | tools/(cut_art|fix_white|illust_to_pixel|make_bg_moods|tint_icons)\.py
  | tools/gen_(?!bgm|sfx|expected)\w+\.py
""", re.X)


def git(*a):
    return subprocess.run(["git", *a], check=True, capture_output=True).stdout.decode("utf-8")


sys.stdout.reconfigure(encoding="utf-8")
base = git("merge-base", sys.argv[1] if len(sys.argv) > 1 else "origin/main", "HEAD").strip()
root = git("rev-parse", "--show-toplevel").strip()
files = git("-C", root, "diff", "--name-only", "--no-renames", "-z", base) + git("-C", root, "ls-files", "--others", "--exclude-standard", "-z")
bad = sorted({f for f in files.split("\0") if f and not ALLOW.fullmatch(f)})
for f in bad:
    print("FAIL 맡은 범위 밖:", f)
print("check_scope: %d fail" % len(bad))
sys.exit(1 if bad else 0)
