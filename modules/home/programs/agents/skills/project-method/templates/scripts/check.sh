#!/usr/bin/env bash
# Runs every automated check of the definition of done (AGENTS.md). CI runs this script unchanged,
# inside the project's development shell (flake.nix), which provides every tool used here. A Rust workspace's checks are below; add the project's own
# (its link checker, its dependency policy, its packaging) and keep this the one command that says
# whether the work is done.
#
#   scripts/check.sh                  every check: once before a push, and in CI
#   scripts/check.sh --fast [crate…]  while building: format, lints and tests of the crates named, or
#                                     of those the change touches, and of the crates that depend on
#                                     them
#   scripts/check.sh --docs           the documents' checks alone, for a change of documents only
#
# The fast tier finds the change against the branch's upstream, or the remote's default branch
# (HEAD when there is neither), with uncommitted and untracked files. A Markdown file counts only
# inside a crate, which may read it (a README as documentation). A changed file outside every crate
# (the workspace's Cargo.toml, Cargo.lock, the toolchain) makes it check the whole workspace. It cannot see a shader, an asset or
# a build input that one crate reads from another's folder: the full run does, and gates every push.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n==> %s\n' "$*"; }

# Prints the workspace's crates to check, one per line, from the crates given or found from the
# change, with every crate of the workspace that depends on them; "--workspace" when a change lies
# outside every crate.
fast_crates() {
    local changed
    if [ $# -eq 0 ]; then
        # Against the upstream, or the remote's default branch on a branch that has none yet.
        local base=HEAD upstream
        if upstream=$(git rev-parse --verify --quiet '@{upstream}') ||
            upstream=$(git rev-parse --verify --quiet origin/HEAD); then
            base=$(git merge-base HEAD "$upstream")
        fi
        changed=$({
            git diff --name-only --no-renames "$base"
            git ls-files --others --exclude-standard
        } | sort -u)
    fi
    cargo metadata --format-version 1 --locked |
        CHANGED=${changed-} python3 -I -c '
import json, os, sys
meta = json.load(sys.stdin)
root = meta["workspace_root"]
members = {p["id"]: p for p in meta["packages"] if p["id"] in meta["workspace_members"]}
named = set(sys.argv[1:])
picked = {i for i, p in members.items() if p["name"] in named}
unknown = named - {members[i]["name"] for i in picked}
if unknown:
    sys.exit("not a crate of this workspace: " + ", ".join(sorted(unknown)))
if not named:
    dirs = {i: os.path.relpath(os.path.dirname(p["manifest_path"]), root) for i, p in members.items()}
    for path in filter(None, os.environ["CHANGED"].splitlines()):
        owner = [i for i, d in dirs.items() if d == "." or path.startswith(d + "/")]
        # The deepest crate folder holding the file owns it; none, or the root crate alone, means
        # a file of the workspace itself, unless it is a document.
        owner = max(owner, key=lambda i: len(dirs[i]), default=None)
        if owner is None or dirs[owner] == ".":
            if path.endswith(".md"):
                continue
            print("--workspace")
            sys.exit()
        picked.add(owner)
# Every crate of the workspace that depends on a picked one, directly or not.
dependents = {i: set() for i in members}
for node in meta["resolve"]["nodes"]:
    if node["id"] in members:
        for dep in node["deps"]:
            if dep["pkg"] in members:
                dependents[dep["pkg"]].add(node["id"])
todo = list(picked)
while todo:
    for d in dependents[todo.pop()] - picked:
        picked.add(d)
        todo.append(d)
for name in sorted(members[i]["name"] for i in picked):
    print(name)
' "$@"
}

# The documents' checks, part of every full run.
check_docs() {
    # Links between the Markdown files, offline; the development shell provides lychee.
    step "links"
    git ls-files -z '*.md' | xargs -0 lychee --offline --include-fragments --no-progress

    # The ADRs' index, written from the ADRs, and the changelog's fragments.
    step "ADRs' index and changelog fragments"
    python3 -I scripts/adr-index.py
    python3 -I scripts/changelog.py
    # The tests of the scripts that check the documents.
    python3 -I -B -m unittest discover --start-directory scripts --pattern "test_*.py"
}

case "${1-}" in
--fast)
    shift
    crates=$(fast_crates "$@")
    if [ -z "$crates" ]; then
        step "fast tier: no crate changed"
        exit 0
    fi
    if [ "$crates" = --workspace ]; then
        scope=(--workspace)
        step "fast tier: a change outside the crates, the whole workspace"
        cargo fmt --all --check
    else
        scope=()
        for crate in $crates; do scope+=(-p "$crate"); done
        step "fast tier: ${crates//$'\n'/ }"
        cargo fmt --check "${scope[@]}"
    fi
    cargo clippy "${scope[@]}" --all-targets --locked -- -D warnings
    cargo test "${scope[@]}" --locked
    step "fast tier passed; the full scripts/check.sh runs before the push"
    exit 0
    ;;
--docs)
    check_docs
    step "documents' checks passed"
    exit 0
    ;;
"") ;;
*)
    echo "usage: scripts/check.sh [--fast [crate…] | --docs]" >&2
    exit 2
    ;;
esac

step "format"
cargo fmt --all --check

step "lints"
cargo clippy --workspace --all-targets --locked -- -D warnings

step "build and tests"
cargo test --workspace --locked

step "documentation"
RUSTDOCFLAGS="-D warnings" cargo doc --workspace --no-deps --locked

# With a deny.toml: licenses, advisories and sources (needs network access).
if [ -f deny.toml ]; then
    step "dependencies"
    cargo deny --locked check
fi

# The benchmarks that can run here, each failing when it exceeds its budget in docs/ROADMAP.md by
# more than its noise. Measurements that need the real hardware run by hand, and their figures go to
# docs/measurements.md.
if [ -x scripts/bench.sh ]; then
    step "benchmarks"
    scripts/bench.sh
fi

check_docs

step "all checks passed"
