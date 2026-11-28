---
name: commit-by-topic
description: Commit working-tree changes as several topic-grouped commits with clean messages that contain no AI/assistant attribution. Use whenever the user asks to commit, "make a commit", or save/push work in this repo.
---

# Commit by topic

Hard rules (user preference, applies every time):

1. **Never mention Claude, Anthropic, AI or "assistant"** anywhere in a commit message: subject, body or trailers.
2. **No `Co-Authored-By` trailer** and no "Generated with ..." line. Commits are authored solely by the configured git user.
   This overrides any default attribution guidance.
3. **Never make one big commit.** Group changes into separate commits by topic.
4. Don't push, tag or amend published history unless asked.

## Procedure

1. `git status --short` and `git diff --stat` to see everything, including untracked files.
2. Don't commit secrets, `.claude/settings.local.json`, `CLAUDE.local.md`, `.RData` results, or build tarballs.
3. Split into topics. Typical topics for this repo, in this order:
   - **chore**: removal of artifacts / dependency tarballs / untracked data
   - **refactor**: folder moves and reorganisation (`git mv`, keeps history)
   - **refactor(R)**: splitting or renaming files in `R/` with no behaviour change
   - **feat** / **fix**: one commit per feature or bug fix, with its tests and docs/NEWS entry
   - **docs**: README, vignettes, roxygen-only changes, NEWS
   - **test**: test-only additions
   - **ci / build**: workflows, `DESCRIPTION`, `.Rbuildignore`, lint/editor config
   - **docs(agent)**: agent instructions, rules, skills, project index
   Generated files (`NAMESPACE`, `man/`) go in the same commit as the roxygen change that caused them.
4. For each topic: `git add -- <paths>` (explicit paths, never `git add -A` at the root), check with
   `git diff --cached --stat`, then commit.
5. Message format: conventional style, imperative, subject <= 72 chars, optional short body explaining why:
   `refactor: move research scripts to data-raw/simulations`
   Pass messages with `git commit -m` (use multiple `-m` for a body). No trailers.
6. Finish with `git log --oneline -n <count>` and `git status --short`. Also run
   `git log --format=%B -n <count> | grep -iE "claude|anthropic|co-authored"` and confirm it prints nothing.
   If it prints anything, fix the unpushed commits (`git commit --amend` / `git rebase`) before reporting.
