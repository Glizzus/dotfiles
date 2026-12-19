# Git config catalog

Everything in `dot_config/git/config` is a change from git's built-in behavior.
This file says, for each one: what git does without it, what changes, and the
catch. If something here surprises you on another machine, that machine
doesn't have this config.

Most come from [How Core Git Developers Configure Git](https://blog.gitbutler.com/how-git-core-devs-configure-git) (Scott Chacon, 2025).

## Diffing Office files

### `diff.xdiffy.command = xdiffy` + `~/.config/git/attributes`
- **Without it:** `.xlsx`/`.docx` are zip files, so `git diff` says `Binary files differ`.
- **With it:** the attributes file tags those extensions `diff=xdiffy`, and git
  hands both versions to `xdiffy` (git's 7-argument external diff protocol).
- **Catch:** `git log -p` and `git show` skip external diff drivers unless you
  pass `--ext-diff`. Needs `xdiffy` on PATH (installed by mise).

## Pager

### `core.pager = delta`
- **Without it:** diffs go through `less`, plain red/green.
- **With it:** syntax highlighting, word-level changes, line numbers off by default.
- **Catch:** delta also renders xdiffy's output; if that looks odd, run with `--no-pager`.

### `interactive.diffFilter = delta --color-only`
- **Without it:** `git add -p` shows plain colored hunks.
- **With it:** same hunks, delta's highlighting. `--color-only` keeps the line
  layout intact so git can still parse your answers.

### `delta.navigate = true`
- delta's own option, not git's. In the pager, `n`/`N` jump to the next/previous file.

## Listings

### `column.ui = auto`
- **Without it:** `git branch`, `git tag`, `git status` untracked list: one item per line.
- **With it:** packed into columns when writing to a terminal (never when piped).

### `branch.sort = -committerdate`
- **Without it:** `git branch` is alphabetical.
- **With it:** most recently committed-to branch first. Good with many agent/worktree branches.

### `tag.sort = version:refname`
- **Without it:** `git tag` sorts as text, so `v1.10` comes before `v1.9`.
- **With it:** sorts as version numbers.

### `init.defaultBranch = main`
- **Without it:** new repos start on `master` and git prints a hint every `git init`.
- **With it:** `main`, no hint.

## Diffs

### `diff.algorithm = histogram`
- **Without it:** Myers algorithm. Correct but often pairs the wrong lines (lone braces, blank lines),
  making a small change look like a big one.
- **With it:** anchors on rare lines first, so hunks line up with what you actually changed.
- **Catch:** none worth noting; git's own developers use it.

### `diff.colorMoved = plain`
- **Without it:** a block you moved shows as one red deletion and one green addition.
- **With it:** moved lines get a distinct color, so a refactor that only moved code is obvious.

### `diff.mnemonicPrefix = true`
- **Without it:** every diff header says `a/file` and `b/file`.
- **With it:** the prefix says what's being compared: `i/` index, `w/` working tree, `c/` commit, `o/` object.
- **Catch:** tools that parse diffs expecting `a/`/`b/` (rare; `git apply` is fine) may stumble.

## Push and fetch

### `push.autoSetupRemote = true`
- **Without it:** first `git push` of a new branch fails with "has no upstream branch"
  and tells you to run `git push --set-upstream origin <branch>`.
- **With it:** that first push sets the upstream for you.

### `push.followTags = true`
- **Without it:** `git push` never sends tags; you push them separately.
- **With it:** annotated tags that point into what you're pushing go along.
  Lightweight tags still don't.
- **Catch:** relevant for xdiffy releases: an annotated `v0.1.0` tag would go up with
  a normal push and trigger the release workflow.

### `fetch.prune = true`
- **Without it:** `origin/feature-x` hangs around locally forever after the branch is deleted on GitHub.
- **With it:** each fetch removes remote-tracking branches that no longer exist. Your own local branches are untouched.

### `fetch.pruneTags = true`
- **Without it:** tags deleted on the remote stay in your local repo.
- **With it:** fetch deletes local tags the remote no longer has.
- **Catch:** a tag you created locally and never pushed is deleted on the next fetch.

### `fetch.all = true`
- **Without it:** `git fetch` fetches only `origin` (or the branch's remote).
- **With it:** fetches every configured remote. Matters once you add forks/upstreams.

## Commit, rebase, merge

### `commit.verbose = true`
- **Without it:** the commit editor shows only the list of changed files.
- **With it:** the full diff is shown below the message, for reference. It's stripped from the saved message.

### `rebase.autoSquash = true`
- **Without it:** `git commit --fixup <sha>` makes a `fixup! ...` commit, but `git rebase -i` leaves it in place.
- **With it:** interactive rebase moves each fixup/squash commit under its target and marks it.

### `rebase.autoStash = true`
- **Without it:** rebase refuses to start with uncommitted changes.
- **With it:** git stashes them, rebases, then reapplies them.
- **Catch:** if reapplying conflicts, your changes stay in the stash list; check `git stash list`.

### `rebase.updateRefs = true`
- **Without it:** rebasing the top of a branch stack leaves the branches underneath pointing at the old commits.
- **With it:** every branch whose tip is inside the rebased range is moved too. Made for stacked PRs.

### `rerere.enabled = true` and `rerere.autoupdate = true`
- **Without it:** resolving the same conflict again (re-rebasing, re-merging) means redoing it by hand.
- **With it:** git records each resolution in `.git/rr-cache` and reapplies it next time;
  `autoupdate` also stages the result.
- **Catch:** a wrong resolution gets replayed too. Undo with `git rerere forget <path>`.

### `merge.conflictStyle = zdiff3`
- **Without it:** conflict markers show "ours" and "theirs" only.
- **With it:** also shows the original base between `|||||||` markers, with common lines trimmed,
  so you can see what each side changed.

## Typos

### `help.autocorrect = prompt`
- **Without it:** `git stauts` prints "did you mean status?" and stops.
- **With it:** asks `Run 'status' instead [y/N]?`.

## Left out on purpose

| Setting | Why not |
|---|---|
| `core.fsmonitor`, `core.untrackedCache` | Speed for huge repos; adds a background daemon per repo. |
| `pull.rebase = true` | Taste. Without it, `git pull` on a diverged branch errors and asks you to choose. |
| `push.default = simple` | Already git's default since 2.0. |
| `diff.renames = true` | Already git's default since 2.18. |
| `core.excludesfile` | Not needed: git already reads `~/.config/git/ignore`. |
