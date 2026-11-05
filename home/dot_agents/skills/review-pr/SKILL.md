---
name: review-pr
description: Review one or more GitHub pull request URLs for critical defects through static analysis. Save local reports and Japanese comment drafts under docs/review without posting to GitHub. Use when the user requests a PR review or invokes /review-pr with PR URLs. Review multiple PRs in parallel when subagents are available.
---

# Review PR

Review the pull requests in `$ARGUMENTS` and record only critical findings. The arguments hold one or more GitHub pull request URLs separated by spaces or newlines; any other text is an instruction from the user that applies to the review, such as a re-review after a fix. The reader wants a short go/no-go signal, not a list of style remarks, so everything below critical stays out of the report.

## Workflow

1. Confirm GitHub CLI access.
   - Run `gh auth status`. Stop and tell the user to run `gh auth login` if no account is active.
   - Verify access to each target repository with `gh pr view` in step 2. The account need not match the repository owner. If access fails, report the error and suggest switching accounts only when another account has the required access.
2. Resolve the target.
   - Parse owner, repository, and PR number from the URL.
   - Find a clone of that repository by `git remote -v`. Check the current directory first, then the session's additional working directories and sibling directories (multi-repo workspaces such as vmr or Zed aggregate clones outside the current directory). Run every git command in that clone.
   - Stop and ask where to run only when no clone matches or several do.
   - Run `gh pr view <url> --json number,title,body,author,baseRefName,baseRefOid,headRefName,headRefOid,state,files,additions,deletions`.
3. Read the change statically.
   - Fetch from the remote whose URL matches the target repository; do not assume it is `origin`. Fetch the base branch and the target repository's `refs/pull/<number>/head`, which also covers fork PRs, into dedicated refs: `git fetch <remote> +refs/heads/<base>:refs/review/pr-<number>/base +refs/pull/<number>/head:refs/review/pr-<number>/head`.
   - Resolve both fetched refs to commit SHAs and compare them with `baseRefOid` and `headRefOid`. If they differ, refresh the PR metadata and fetch once more. If they still differ, report that the target changed during preparation and stop that PR's review.
   - Freeze these base and head SHAs for the review. Use `git diff <base-sha>...<head-sha>` and read files with `git show <head-sha>:<path>`. Do not check out the branch, create a worktree, install dependencies, or run tests. The working tree must stay untouched. If the user explicitly asks for a test run, do it in a separate worktree and remove it afterwards.
   - Read the PR body carefully. It usually states root cause, scope, and known risks. Treat its claims as hypotheses to verify, not as facts.
   - Follow every changed contract to its consumers: callers in this repository, and sibling repositories under the same parent directory when the change touches data that another service reads or writes (saved JSON shape, API payloads, environment-specific keys). A frontend change that alters what gets persisted is only safe if the backend reads it the same way.
   - Compare with the previous implementation when the PR replaces legacy behavior, so that a silently dropped field or changed default is caught.
4. Decide what is critical.
   - A finding is critical when it causes any of the following on a normal path, or on a path the PR explicitly claims to fix:
     - data loss, data corruption, or persisted values that another component misreads
     - a crash, hang, or unrecoverable UI state
     - a security or authorization defect
     - behavior that contradicts the PR's stated goal
   - Everything else (naming, duplication, test style, minor edge cases already acknowledged in the PR body) is not reported.
   - Report verified critical defects even when the author already acknowledges them. Identify them as known risks; acknowledgment alone does not reduce severity. Noncritical known risks may be summarized in notes when relevant to the merge decision.
5. Write `docs/review/pr-<number>.md` in the language the user uses in chat.
   - Copy the structure from `assets/report-template.md` (relative to this skill's directory) and fill every placeholder. Drop the `指摘` section when there is no finding.
   - Record the reviewed base and head SHAs. Cite evidence as `path:line` at the reviewed revision, identifying the repository and revision for evidence from other code. State plainly what was not verified.
   - Use an available file-editing tool to write the report.
6. Draft a PR comment when there is at least one finding.
   - Write `docs/review/pr-<number>-comment.md` in plain Japanese that the PR author can paste as is. Skip this step when there is no finding.
   - Copy the structure from `assets/comment-template.md`: a heading that states the defect in one line, then `問題`, `影響`, and `修正案`. Repeat the block for each finding.
   - Keep it short. Use short sentences and lists, and include only what the author needs to fix the defect.
   - Do not use parenthetical remarks; write a separate sentence or list item instead.
   - Do not add requests for confirmation, rejected alternatives, before/after tables, or verification notes. These belong in `pr-<number>.md`.
   - Use an available file-editing tool to write the comment draft.
7. Keep `docs/review/` out of git.
   - Run `git check-ignore -q docs/review/pr-<number>.md`. If it is not ignored, append `docs/review/` to `.git/info/exclude`. Do not edit `.gitignore`; the directory is a local artifact and must not show up in anyone's diff.
   - Confirm with `git status --short` that nothing tracked changed.
8. Report in chat: the conclusion, the output paths, and anything left unverified. Do not repeat the whole document.

## Multiple pull requests

When `$ARGUMENTS` holds more than one PR URL, assign each PR to one subagent when available. Respect the environment's concurrency limit and process remaining PRs as slots become available. If subagents are unavailable, review the PRs sequentially in the main session. With a single URL, skip this section and follow the workflow directly.

1. Run steps 1 and 2 of the workflow once in the main session for every URL: verify access to each target repository, resolve each clone, and run `gh pr view` for each PR.
2. Prepare the shared git state before fanning out, so that no two agents write to the same `.git` at once.
   - Fetch and freeze the base and head SHAs for every PR using step 3. Serialize fetches per clone, and finish preparing all targets before launching reviewers.
   - Run the exclude check of step 7 once per clone.
3. Use the available subagent tool within its concurrency limit. Give each reviewer a self-contained brief:
   - the path of this SKILL.md, with the instruction to follow steps 3 to 6 and the guardrails
   - the PR URL, the clone path, the base and head branch names, and the frozen base and head SHAs
   - the user's extra instruction, if any
   - the other PRs in the batch with their URLs, clone paths, and frozen SHAs, so that cross-PR contracts and stacked branches are checked
   - to skip the fetch and SHA-resolution steps already completed by the parent, use the supplied SHAs, and not edit `.git/info/exclude`
   - to return the verdict, each finding in one line, notes the PR author or the merger should know, what was not verified, and the output paths
   - to distinguish defects when the PR is merged alone from conditions resolved by related PRs; name the required PRs and merge or deploy order instead of assuming they are already applied
4. Review a PR in the main session when its subagent fails or returns without a report.
5. After all subagents finish, run `git status --short` in each clone, then report in chat:
   - one table with the PR, the verdict, and the most important note
   - merge and deploy order constraints across the batch, such as stacked branches or an API that must be deployed before its caller
   - the output paths; do not repeat each report

## Guardrails

- Do not comment on, approve, or otherwise modify the pull request on GitHub.
- Do not modify tracked files, switch branches, or leave temporary worktrees behind.
- Do not install dependencies or run the test suite unless the user asks for it in this conversation.
- Replace customer or project names with placeholders if the review text is ever to be shared outside the repository; the local file may keep them.
