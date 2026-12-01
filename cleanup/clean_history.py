#!/usr/bin/env python3
"""Clean up a zsh (or bash) history file.

Removes:
  secret      commands that carry API keys, tokens, bearer headers, passwords
  trivial     ls, cd, clear, pwd, exit, ...
  network     ping, tracepath, traceroute
  typo        commands that don't exist and look like a typo of one that does
  junk        blank lines and bracketed-paste leftovers ([200~)

Shows what it would remove by default; pass --apply to rewrite the file.

  ./clean_history.py                      dry run on ~/.zsh_history
  ./clean_history.py --apply              clean it, keeping a backup
  ./clean_history.py ~/.bash_history -v   dry run, list every removed command
"""
import argparse
import collections
import datetime
import os
import re
import shutil
import sys

# zsh extended history: ": <start>:<duration>;<command>"
ENTRY = re.compile(rb"^: \d+:\d+;")

SECRET = re.compile(
    rb'("token"\s*:|bearer\s|authorization:|api[_-]?key\s*=|_token\s*=|'
    rb"secret\s*=|password\s*=|PGPASSWORD|ghp_|github_pat_|"
    rb"sk-[A-Za-z0-9_-]{10}|AKIA[0-9A-Z]{12}|\.remmina)",
    re.I,
)
TRIVIAL = {"ls", "ll", "la", "l", "cd", "clear", "pwd", "exit", "q", "c", "v", "history"}
NETWORK = {"ping", "tracepath", "traceroute"}

# shell builtins and keywords; never typos even though they are not on PATH
BUILTINS = set(
    """export source . alias unalias for while if then do done fi case echo print
    set unset setopt unsetopt fc type which whence where read eval exec function
    local typeset declare return pushd popd dirs jobs fg bg kill wait time noglob
    nocorrect builtin command test [ [[ { ( true false rehash hash bindkey
    autoload zle compinit ulimit umask trap disown logout sudo z""".split()
)
# real programs that may just not be installed right now
BUILTINS.update("vi vim neovim mpv rpm".split())
# frequently used commands; a missing command close to one of these is a typo
COMMON = """sudo git cd ls ssh ping yay pip python cat rm pacman mkdir gcc javac curl
nvim nano killall java scp gh make systemctl mv cp journalctl lsblk source telnet
sway grep kill sl tmux docker""".split()


def edit_distance(a, b):
    if abs(len(a) - len(b)) > 2:
        return 9
    # optimal string alignment: like Levenshtein, but a swap ("gti") costs 1
    d = [[i + j if i * j == 0 else 0 for j in range(len(b) + 1)] for i in range(len(a) + 1)]
    for i in range(1, len(a) + 1):
        for j in range(1, len(b) + 1):
            d[i][j] = min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + (a[i - 1] != b[j - 1]))
            if i > 1 and j > 1 and a[i - 1] == b[j - 2] and a[i - 2] == b[j - 1]:
                d[i][j] = min(d[i][j], d[i - 2][j - 2] + 1)
    return d[-1][-1]


def looks_like_typo(word):
    """A command that is not installed and looks mistyped, not just uninstalled."""
    if word.startswith((".", "/", "~", "$")) or "/" in word or word in BUILTINS:
        return False
    if shutil.which(word):
        return False
    if not word.isascii() or len(word) <= 2 or word != word.lower():
        return True  # wrong keyboard layout, stray keys, caps lock
    if "-" in word and word.split("-")[0] in COMMON:
        return True  # "yay-S", "ls-l"
    limit = 1 if len(word) <= 4 else 2
    return any(0 < edit_distance(word, c) <= limit for c in COMMON)


def split_entries(data):
    """Group lines into commands (zsh multi-line commands span several lines)."""
    lines = data.split(b"\n")
    if lines and lines[-1] == b"":
        lines.pop()
    extended = any(ENTRY.match(l) for l in lines[:50])
    entries = []
    for line in lines:
        if not extended or ENTRY.match(line) or not entries:
            entries.append([line])
        else:
            entries[-1].append(line)
    return entries


def classify(entry):
    """Return why this entry should go, or None to keep it."""
    cmd = b"\n".join([ENTRY.sub(b"", entry[0])] + entry[1:])
    text = cmd.decode("utf-8", "replace").strip()
    words = text.split()
    if not text or text == "\\":
        return "junk"
    if SECRET.search(cmd):
        return "secret"
    if "[200~" in text:
        return "junk"
    first = words[0]
    if first in TRIVIAL:
        return "trivial"
    if first in NETWORK or (first == "sudo" and len(words) > 1 and words[1] in NETWORK):
        return "network"
    # skip leading VAR=value assignments to find the program
    prog = next((w for w in words if not re.match(r"^[A-Za-z_]\w*=", w)), "")
    if prog and looks_like_typo(prog):
        return "typo"
    return None


def redact(text):
    return re.sub(r"[A-Za-z0-9_+/=-]{16,}", "<redacted>", text)


def main():
    ap = argparse.ArgumentParser(description="Clean up a zsh (or bash) history file.")
    ap.add_argument("file", nargs="?", default=os.path.expanduser("~/.zsh_history"))
    ap.add_argument("--apply", action="store_true", help="rewrite the file")
    ap.add_argument("--no-backup", action="store_true", help="don't keep a backup")
    ap.add_argument("-v", "--verbose", action="store_true", help="list removed commands")
    ap.add_argument("--keep", default="", help="comma separated commands to never treat as typos")
    args = ap.parse_args()

    BUILTINS.update(w for w in args.keep.split(",") if w)

    with open(args.file, "rb") as f:
        data = f.read()
    entries = split_entries(data)

    kept, removed = [], collections.defaultdict(list)
    for e in entries:
        why = classify(e)
        if why:
            removed[why].append(e)
        else:
            kept.append(e)

    total = sum(len(v) for v in removed.values())
    print(f"{args.file}: {len(entries)} commands, {total} to remove, {len(kept)} to keep")
    for why, items in sorted(removed.items(), key=lambda kv: -len(kv[1])):
        print(f"  {why:8} {len(items)}")
        if args.verbose:
            for e in items:
                line = ENTRY.sub(b"", e[0]).decode("utf-8", "replace")
                more = " ..." if len(e) > 1 else ""
                print(f"           {redact(line)[:100]}{more}")
    if removed.get("secret"):
        print("\nSecrets were found. Removing them is not enough: rotate those keys.")

    if not args.apply:
        print("\nDry run. Pass --apply to clean the file.")
        return
    if not total:
        return

    if not args.no_backup:
        backup = f"{args.file}.bak-{datetime.date.today()}"
        shutil.copy2(args.file, backup)
        os.chmod(backup, 0o600)
        print(f"\nBackup: {backup} (delete it once you're happy; it still has the secrets)")

    # write in place so the file keeps its inode, owner and links
    with open(args.file, "r+b") as f:
        f.write(b"".join(b"\n".join(e) + b"\n" for e in kept))
        f.truncate()
    os.chmod(args.file, 0o600)
    print(f"Cleaned {args.file}.")
    print("Open shells still hold the old history: run `fc -R` in each, or restart them.")


if __name__ == "__main__":
    sys.exit(main())
