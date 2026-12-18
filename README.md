# sacred-timeline

The multiverse of [*Avengers: Doomsday*](https://en.wikipedia.org/wiki/Avengers:_Doomsday) (2026), retold as the history of this git repository.

An unofficial fan work, not affiliated with Marvel Studios, Disney or GitHub. **Spoilers for the whole film**, including tag names and commit messages. Text only: no Marvel images, logos or stills.

A plain-language walkthrough is in two blog posts: [The Sacred Timeline is `main`](https://blog.hanjinlei.com/en/articles/sacred-timeline-is-main/) and [the Doomsday postmortem](https://blog.hanjinlei.com/en/articles/doomsday-postmortem/).

## How to read it

`main` is the Sacred Timeline, and you are looking at what Doom left of it: one straight line called Battleworld. What came before survives only as tags, and in an offline mirror that the replay script keeps.

Two things in this story are called an escape pod, and they are not the same:

- **The offline mirror** (`multiverse.escape-pod`, step 9 of the script) is a `git clone --mirror` taken before the force push. It holds `main` as it was before Doom overwrote it, and it survives only because nobody updates it. It exists only on the machine that runs the replay, never on GitHub.
- **`earth-1438`** is Tony Stark himself: a branch of his own, with no shared ancestor, whose only commit arrives in an escape pod with a Stark logo. It is on GitHub and was never overwritten.

### Without cloning

| In the film | Open on GitHub |
|---|---|
| Battleworld, what Doom left of `main` | [commits on `main`](https://github.com/Ryan02I5-Labs/sacred-timeline/commits/main) |
| Everything that still remembers | [tags](https://github.com/Ryan02I5-Labs/sacred-timeline/tags) |
| Earth-1127, lost in the opening incursion | [`before/earth-1127`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/before/earth-1127) |
| Earth-10005, lost to Doom | [`before/earth-10005`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/before/earth-10005) |
| `main` just before Battleworld | [`before/battleworld`](https://github.com/Ryan02I5-Labs/sacred-timeline/commits/before/battleworld) |
| The world tree to just before Battleworld | [compare `loki/world-tree...before/battleworld`](https://github.com/Ryan02I5-Labs/sacred-timeline/compare/loki/world-tree...before/battleworld) |
| Tony Stark, the last arrival, on a branch of his own | [`earth-1438`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/earth-1438) |

GitHub cannot compare `before/battleworld` with `main`: they share no ancestor, which is the point. Use `git diff` locally.

### Chapter by chapter

The story in order, as the script tells it. Each link opens on GitHub. Where a chapter has nothing on GitHub, that is part of the story: those histories exist only in a replay.

| Chapter | On GitHub |
|---|---|
| 1. The Sacred Timeline is `main` (Earth-616) | [He Who Remains](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/35089761d7882c993408c97e3a747600f0ce8557), then [the Avengers reassemble under Sam Wilson](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/4c218a4e3af49bfa92012204d5f975cda0a1fdd8) |
| 2. Loki holds the World Tree | tag [`loki/world-tree`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/loki/world-tree); roots of their own: [Earth-10005](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/dda5575542f3ce2ce2fe646d4024a5bc8a9ad750), [Earth-1127](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/98078389a47f4e17447a931681a05e3738b24db5); Earth-828's root is not on GitHub |
| 3. Incursion: Earth-10005 and Earth-1127 collide | tag [`before/earth-1127`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/before/earth-1127), all that is left of Earth-1127 |
| 4. The cannon plan: three Earths at the same time | [Earth-616's cannon](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/048db94fc404e0716d6ff033c2ad440b607670cc), [Earth-10005's cannon](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/b4f83897e22d75606d146cc7603d583c87be9d42); Earth-828's cannon is not on GitHub |
| 5. Twelve years earlier: Steve and Peggy are sent to Earth-828 | [Steve and Peggy leave Earth-616](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/06537d814ff59d0e6efc215535ed05625f3ed9d0); their copy on Earth-828 is not on GitHub |
| 6. The World Heart is taken and the TVA falls | nothing: the TVA's records were pruned, and no ref points to them |
| 7. Doom turns the cannons: Earth-10005 is lost | tag [`before/earth-10005`](https://github.com/Ryan02I5-Labs/sacred-timeline/tree/before/earth-10005) |
| 8. Under the mask: the same face, a different history | [Tony Stark on `earth-1438`](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/286fd342f68c9e1f8bdd8c810c951a9975c0b14c); Doom's commit on Earth-828 is not on GitHub, but [his face](https://github.com/Ryan02I5-Labs/sacred-timeline/blob/main/domains/earth-828/doom/face.txt) survives inside Battleworld |
| 9. Publish, and keep an offline mirror | tag [`before/battleworld`](https://github.com/Ryan02I5-Labs/sacred-timeline/commits/before/battleworld), `main` as the mirror keeps it; the mirror itself is not on GitHub |
| 10. Battleworld: Doom force-pushes a new history over `main` | [Battleworld](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/9a97b1e50d0278c26c7a64a86df420a49ab15f07), [Reed Richards](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/d7a9862d69b296542769208b15f1c2c4dcec4843), [Steve Rogers](https://github.com/Ryan02I5-Labs/sacred-timeline/commit/b9f5dd5f19157fd26ba88a25304865f84cd31cef) |
| 11. After: one straight line, and what still remembers | [commits on `main`](https://github.com/Ryan02I5-Labs/sacred-timeline/commits/main), [tags](https://github.com/Ryan02I5-Labs/sacred-timeline/tags) |
| 12. Earth-1218: the author steps in | the last commit on [`main`](https://github.com/Ryan02I5-Labs/sacred-timeline/commits/main), which adds this README and the script |

Doom's force push in chapter 10 happened inside the replay, against its local bare `origin`, so it is not in this repository's [activity log](https://github.com/Ryan02I5-Labs/sacred-timeline/activity). The pushes listed there are the author's: the finished history, published and later corrected.

### With a clone

```sh
git clone https://github.com/Ryan02I5-Labs/sacred-timeline
cd sacred-timeline
git log --graph --oneline origin/main    # Battleworld: one straight line
git tag -l                               # what still remembers
git log --oneline before/battleworld     # main before Battleworld
git diff --stat before/battleworld main  # what Doom kept, and where he put it
git show before/earth-1127               # the universe lost in the opening incursion
git log --graph --oneline --all          # every history the tags still remember
git rev-parse before/battleworld^{tree}  # trees and blobs outlive branches
git log -1 --format='%H %an' origin/earth-1438  # Tony Stark, on his own branch
git rev-parse main:domains/earth-828/doom/face.txt origin/earth-1438:stark/face.txt  # one face, two histories
```

The last command prints the same blob twice: Doom's face and Tony's face have the same content and unrelated histories.

Earth-828's own commits are not on GitHub. Doom deleted its branch, and no tag was left for it; its files survive inside Battleworld under `domains/earth-828`, and its history exists only in a replay.

## The layers

| Layer | Here | In Marvel terms |
|---|---|---|
| Inside the repository | Earth-616 (`main`), Earth-828, Earth-10005, Earth-1127, Earth-1438 (`earth-1438`), Battleworld | the Multiverse |
| The author | whoever runs `scripts/reenact.sh` and sets every commit date | Earth-1218, the real world |
| The platform | GitHub: rulesets, the activity log, the switch from private to public | the management plane above the author |

Commit dates are story order, set by the author from 2026-12-18 (UTC), mostly one hour apart. Events that happen at the same time on different worlds, such as the three cannons, share a time. The commit after them, Steve and Peggy leaving Earth-616, carries that same time as well: the script's clock did not move past the cannons. The tags pin these dates, so they stay as they are. GitHub's own records of pushes are not set by the author.

## Re-enact it

```sh
scripts/reenact.sh /tmp/multiverse
```

The script builds a fresh repository, a bare `origin` and an offline mirror next to it (the copy that `push --force` cannot reach), and prints every command with its real output. It ignores your git configuration, so the hashes match the ones in the article on any machine.

## Notes

- Authors are characters. Their addresses use `example.com` (RFC 2606), so no commit is linked to a real GitHub account.
- Doom is not a Tony Stark variant; Kevin Feige said so before release. The repository only says they share a face.
- Which universe was lost, who died and how follows public plot summaries; where they disagree, the article says so.

## License

The [MIT License](LICENSE) covers what was written for this repository: the script, the workflow, this README, and the text files under `domains/`, commit messages and tag messages. It grants no rights in the characters, names and story of the film, which belong to their owners. This is an unofficial fan work, not affiliated with Marvel Studios, Disney or GitHub.
