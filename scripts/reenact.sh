#!/usr/bin/env bash
# Re-enacts the multiverse of Avengers: Doomsday (2026) as git history.
# Usage: scripts/reenact.sh [target-dir]   (default: ./multiverse)
# The script builds a fresh repository, a local bare "origin" and an "escape pod" clone
# next to it, and prints every command with its real output. Re-running it gives the same
# commit hashes, because every author, committer and date is fixed.
# Requires bash 3.2 or later, git 2.32 or later (GIT_CONFIG_GLOBAL; init -b needs 2.28) and perl.
set -Eeuo pipefail
trap 'echo "failed at line $LINENO" >&2' ERR

refuse() { echo "reenact.sh: $*" >&2; exit 1; }
git_re='^git version ([0-9]+)\.([0-9]+)'
[[ $(git version) =~ $git_re ]] || refuse "cannot read the git version"
if (( BASH_REMATCH[1] < 2 || (BASH_REMATCH[1] == 2 && BASH_REMATCH[2] < 32) )); then
  refuse "git 2.32 or later is required, found: $(git version)"
fi
command -v perl >/dev/null 2>&1 || refuse "perl is required (step 10 rewords commits with perl -pi)"

TARGET=${1:-multiverse}
[ -n "$TARGET" ] || refuse "the target directory must not be empty"
SRC=$(cd "$(dirname "$0")/.." && pwd)
PARENT=$(cd "$(dirname "$TARGET")" 2>/dev/null && pwd) ||
  refuse "the parent directory of $TARGET must exist"
NAME=$(basename "$TARGET")
case $NAME in .|..|/) refuse "the target must name a new directory, not $TARGET" ;; esac
ROOT=$PARENT/$NAME

# Only remove what an earlier run of this script left behind. Every directory it creates
# carries a marker file; anything else at these paths is someone else's and stops the run.
MARK=sacred-timeline-reenact
owned_or_absent() { # owned_or_absent <path> <marker>
  if [ -e "$1" ] || [ -L "$1" ]; then
    [ -f "$2" ] || refuse "refusing to run: $1 exists and was not created by this script (no $2); choose another target or remove it yourself"
  fi
}
owned_or_absent "$ROOT" "$ROOT/.git/$MARK"
owned_or_absent "$ROOT.origin.git" "$ROOT.origin.git/$MARK"
owned_or_absent "$ROOT.escape-pod" "$ROOT.escape-pod/$MARK"
for w in 616 828 10005; do
  # A leftover worktree must belong to the repository at $ROOT, as git itself reports it.
  wt=$PARENT/wt-$w
  if [ -e "$wt" ] || [ -L "$wt" ]; then
    ours=$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
    theirs=$(git -C "$wt" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
    [ -n "$ours" ] && [ "$ours" = "$theirs" ] ||
      refuse "refusing to run: $wt exists and is not a worktree left by an earlier run at $ROOT; remove it yourself"
  fi
done
for w in 616 828 10005; do
  if [ -e "$PARENT/wt-$w" ]; then git -C "$ROOT" worktree remove --force --force "$PARENT/wt-$w"; fi
done
for d in "$ROOT" "$ROOT.origin.git" "$ROOT.escape-pod"; do
  if [ -e "$d" ] || [ -L "$d" ]; then rm -rf "$d"; fi
done
mkdir -p "$ROOT"
cd "$ROOT"

# Isolate from the reader's own git configuration so hashes are reproducible.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export TZ=UTC LC_ALL=C

say() { printf '\n## %s\n' "$*"; }
# quote prints its arguments as shell words, quoted where needed, so a printed command can
# be copied and run as is. (bash 3.2 has no ${var@Q}, and printf %q escapes every space.)
quote() {
  local a out=""
  for a in "$@"; do
    case $a in
      *"'"*) a=$(printf '%q' "$a") ;;
      ""|*[!A-Za-z0-9_./:=,+%@-]*) a="'$a'" ;;
    esac
    out="$out${out:+ }$a"
  done
  printf '%s' "$out"
}
run() { printf '$ %s\n' "$(quote "$@")"; "$@"; }
# expect_fail runs a command that is supposed to fail and shows its output.
expect_fail() { printf '$ %s\n' "$(quote "$@")"; if "$@" 2>&1; then echo "(unexpectedly succeeded)"; exit 1; fi; }

# Story clock: story-order timestamps from the film's release day, not real events.
# Every call to `as` (a commit, an annotated tag, the cherry-pick, the rebase) first moves the
# clock forward one hour. Two exceptions show up in the dates:
# - The three cannon commits in step 4 run in subshells, so their tick is not passed back:
#   all three share one time, and the next commit (Steve and Peggy, step 5) gets it too.
# - The rebase in step 10 keeps each reworded commit's own date
#   (--committer-date-is-author-date), so the hour it takes appears on no commit.
# The tags pin these dates; changing the clock would change every hash after it.
CLOCK=1797552000 # 2026-12-18T00:00:00Z
tick() { CLOCK=$((CLOCK + 3600)); }
as() { # as "Name" "mail-local" -- command...
  local name=$1 mail=$2; shift 2
  tick
  GIT_AUTHOR_NAME=$name GIT_AUTHOR_EMAIL="$mail@multiverse.example.com" \
  GIT_COMMITTER_NAME=$name GIT_COMMITTER_EMAIL="$mail@multiverse.example.com" \
  GIT_AUTHOR_DATE="@$CLOCK +0000" GIT_COMMITTER_DATE="@$CLOCK +0000" "$@"
}
write() { mkdir -p "$(dirname "$1")"; printf '%s\n' "$2" > "$1"; }
commit() { # commit "Name" "mail" "message"
  git add -A
  as "$1" "$2" git commit -q -m "$3"
  git log -1 --format='%h %an: %s'
}

git init -q -b main --object-format=sha1
: > ".git/$MARK"
git config core.autocrlf false
git config commit.gpgsign false
git config user.name "Narrator"
git config user.email narrator@multiverse.example.com

say "1. The Sacred Timeline is main (Earth-616)"
write earth.txt "Earth-616"
write roster.md "Avengers (Sam Wilson), New Avengers (Yelena Belova), Thor, Shuri, Namor"
commit "He Who Remains" he-who-remains "Earth-616: the Sacred Timeline"
write roster.md "Avengers (Sam Wilson), New Avengers (Yelena Belova), Thor, Shuri, Namor, Scott Lang"
commit "Sam Wilson" sam "Earth-616: Avengers reassemble under Sam Wilson"

say "2. Loki holds the World Tree: unrelated timelines grow beside main"
for u in "828:Reed Richards:reed:Fantastic Four (Reed, Sue, Johnny, Ben); Victor von Doom" \
         "10005:Charles Xavier:charles:X-Men (Charles, Cyclops, Magneto, Mystique, Nightcrawler, Beast)" \
         "1127:Peter Parker:peter-1127:Peter Parker"; do
  IFS=: read -r num who mail roster <<<"$u"
  git checkout -q --orphan "earth-$num"
  git rm -rq --cached . && rm -f earth.txt roster.md
  write earth.txt "Earth-$num"
  write roster.md "$roster"
  commit "$who" "$mail" "Earth-$num: a timeline of its own"
done
git checkout -q main
# Each universe is a root commit of its own: no parent, no shared ancestor.
run git log --all --max-parents=0 --format='%h %s'
as "Loki" loki git tag -a loki/world-tree -m "Every branch is still held by the tree"

say "3. Incursion: Earth-10005 and Earth-1127 collide"
git checkout -q earth-10005
expect_fail git merge earth-1127
expect_fail git merge --allow-unrelated-histories earth-1127 -m "Incursion"
run git merge --abort
as "Magneto" magneto git tag -a before/earth-1127 earth-1127 -m "Earth-1127 before the bomb"
run git branch -D earth-1127

say "4. The cannon plan: three worktrees, three Earths, at the same time"
git checkout -q main
# One timeline cannot be lived twice: the branch checked out here cannot be checked out again.
expect_fail git worktree add -q ../wt-616 main
git switch -q --detach
run git worktree add -q ../wt-616 main
run git worktree add -q ../wt-828 earth-828
run git worktree add -q ../wt-10005 earth-10005
(cd ../wt-616   && write cannon.txt "plasma cannon: Sue, Shuri, Namor, Ben" && commit "Sue Storm" sue "Earth-616: cannon raised")
(cd ../wt-828   && write cannon.txt "plasma cannon: Red Guardian, Johnny, Scott Lang" && commit "Johnny Storm" johnny "Earth-828: cannon raised")
(cd ../wt-10005 && write cannon.txt "plasma cannon: Doom, Reed, Yelena, Shang-Chi" && commit "Yelena Belova" yelena "Earth-10005: cannon raised")
run git worktree list
for w in 616 828 10005; do git worktree remove "../wt-$w"; done

say "5. Twelve years earlier: Steve and Peggy are sent to Earth-828"
git checkout -q main
write steve-and-peggy.md "Steve Rogers and Peggy Carter, moved by a Loki variant"
commit "Loki" loki "Earth-616: Steve and Peggy leave the timeline"
STEVE=$(git rev-parse HEAD)
git checkout -q earth-828
as "Loki" loki git cherry-pick "$STEVE" >/dev/null
run git log -1 --format='%h %s (parent %p)' main
run git log -1 --format='%h %s (parent %p)' earth-828
git checkout -q main

say "6. The World Heart is taken and the TVA falls: records that nothing points to are gone"
git checkout -q -b tva-records main
write tva/records.md "Nexus events, pruned variants, the path to the end of time"
commit "Mobius" mobius "TVA: case files"
TVA=$(git rev-parse HEAD)
git checkout -q main
run git branch -D tva-records
# The branch is gone, but HEAD's reflog still points at the commit, so gc will keep it.
run git reflog --format='%h %gs' -1 "HEAD@{1}"
run git show -s --format='%h %an: %s' "$TVA"
run git reflog expire --expire=now --expire-unreachable=now --all
run git gc -q --prune=now
expect_fail git cat-file -t "$TVA"

say "7. Doom turns the cannons: Earth-10005 is lost"
as "Charles Xavier" charles git tag -a before/earth-10005 earth-10005 -m "Earth-10005 before the Sentinels"
run git branch -D earth-10005

say "8. Under the mask: the same face, a different history"
git checkout -q earth-828
write doom/face.txt "a familiar face"
commit "Victor von Doom" doom "Earth-828: Doom"
git checkout -q --orphan earth-1438
git rm -rq --cached . && git clean -fdq
write stark/face.txt "a familiar face"
commit "Tony Stark" tony-1438 "Earth-1438: an escape pod with a Stark logo"
git checkout -q earth-828
run git rev-parse earth-828:doom/face.txt earth-1438:stark/face.txt
run git log -1 --format='%H %an' earth-828
run git log -1 --format='%H %an' earth-1438

say "9. Publish the multiverse to origin, and keep an offline copy (the escape pod)"
git init -q --bare -b main --object-format=sha1 "$ROOT.origin.git"
: > "$ROOT.origin.git/$MARK"
git remote add origin "$ROOT.origin.git"
run git push -q origin main earth-828 earth-1438 --tags
git clone -q --mirror "$ROOT.origin.git" "$ROOT.escape-pod"
: > "$ROOT.escape-pod/$MARK"

say "10. Battleworld: Doom starts a new history and force-pushes it over main"
as "Narrator (Earth-1218)" narrator git tag -a before/battleworld main -m "Main before Battleworld"
git checkout -q --orphan battleworld
git rm -rq --cached . && git clean -fdq
git read-tree --prefix=domains/earth-616/ main
git read-tree --prefix=domains/earth-828/ earth-828
git checkout-index -a
as "Victor von Doom" doom git commit -q -m "Battleworld"
write domains/earth-828/reed.md "Reed Richards: herald of God Emperor Doom"
commit "Reed Richards" reed "Reed Richards: one of us"
write domains/earth-616/arena.md "Steve Rogers: gladiator"
commit "Steve Rogers" steve "Steve Rogers: an ordinary life"
# Rewrite the remembered lives: reword every commit after the root.
# perl -pi works the same with GNU and BSD tools (sed -i does not).
GIT_SEQUENCE_EDITOR="perl -pi -e 's/^pick/reword/ if \$. > 1'" \
GIT_EDITOR="perl -pi -e 's/one of us/herald of God Emperor Doom/; s/an ordinary life/gladiator of the arena/'" \
  as "Victor von Doom" doom git rebase -q -i --root --committer-date-is-author-date >/dev/null
run git log --format='%h author: %an, committer: %cn: %s' battleworld
run git push --force origin battleworld:main
run git push origin --delete earth-828
run git push -q origin --tags

say "11. After: one straight line, and what still remembers"
git fetch -q origin
run git log --oneline --graph origin/main
run git ls-remote --refs origin
echo "The escape pod still has the old main:"
run git --git-dir="$ROOT.escape-pod" log --oneline -3 main
echo "(it survives only because nobody has run git remote update in it since)"
echo "Doom's own reflog still has the words before he rewrote them:"
printf '$ %s\n' "git reflog --format='%h %gs' battleworld | grep -e 'one of us' -e 'an ordinary life'"
git reflog --format='%h %gs' battleworld | grep -e 'one of us' -e 'an ordinary life'
run git diff --stat before/battleworld origin/main

say "12. Earth-1218: the author steps in"
git checkout -q battleworld
mkdir -p scripts .github/workflows
for f in README.md LICENSE .gitattributes scripts/reenact.sh .github/workflows/replay.yml; do
  cp "$SRC/$f" "$f"
done
git add -A
# Fix file modes explicitly: they differ between filesystems otherwise.
chmod 644 README.md LICENSE .gitattributes .github/workflows/replay.yml && chmod 755 scripts/reenact.sh
git update-index --chmod=-x README.md LICENSE .gitattributes .github/workflows/replay.yml
git update-index --chmod=+x scripts/reenact.sh
commit "Narrator (Earth-1218)" narrator "Earth-1218: how to read this repository"
run git push -q origin battleworld:main
run git log --oneline --graph origin/main
