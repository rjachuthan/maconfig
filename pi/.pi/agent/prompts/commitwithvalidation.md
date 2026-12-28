---
description: Review the staged change against the user's request with three fresh reviewers, fix what fails, then commit with a conventional title only
argument-hint: "[extra acceptance criteria]"
---

# Commit with validation

Commit with Rituraj Achuthan's email, after fresh reviewers check the change
does what the user asked. You coordinate; they judge.

1. **Stage**: only this task's files. No other work, no secrets (`.env`,
   credentials, `settings.local.json`). Review = `git diff --cached`.
2. **Skip review** if all staged files are `*.md`, or user said "skip
   validation". Go to step 7, say which rule.
3. **Criteria**, two parts. _User asked_: each request, quoted, latest version,
   plus `$ARGUMENTS`. _Added_: unstated consequences, each with reason (other
   callers/pages, both themes, empty/error states, data edge cases, test for new
   logic, failing test for bug fix). Ask user before adding judgement calls.
4. **Review**: launch three fresh read-only subagents in parallel (using `Agent`
   or `SubagentWorkflow`), plus any project-specific reviewers under `.pi/` or
   `.claude/agents/` covering changed paths. Give each the exact same brief
   only: both criteria parts, repo path, `git diff --cached`; read `AGENTS.md`,
   `CLAUDE.md`, `.claude/rules/` for rules and lint/format/test commands; no
   file edits or git changes (stash/checkout/reset). Report each criterion met /
   not met / unverified with evidence (file:line, test, command output; none =
   unverified), then findings with severity (blocker/major/minor), file:line,
   failure scenario. Never pass your summary, reasoning or suspicions.
   - **Works?** Run lint, format, tests for touched packages; failure = not met.
     Exercise for real (endpoint, job, CLI, browser). Flag missing and
     unrequested changes.
   - **Keeps working?** Tests for new logic and bug fixes. Edge cases: empty,
     null, rerun, date/period boundaries. Respects contracts, ADRs, rules;
     scales to real data and CI time limits.
   - **Slips through?** How would prod notice: logs, audit rows, DQ checks,
     user errors? Silent failures: swallowed exceptions, hiding fallbacks,
     zeros/empties that look real. Blast radius and recovery (rerun, rollback,
     data fix).
5. **Merge and fix**: dedupe, rank by severity, keep evidence. All met and no
   blocker: step 6. Else fix unmet and in-scope blockers, list out-of-scope
   ones, re-stage, rerun step 4 with new subagents. Still unmet after two fix
   rounds: don't commit, report, ask user.
6. **Report** in chat, no file: criteria with verdict and evidence, fixes per
   round, open findings with severity, what each reviewer ran, returned and
   couldn't run.
7. **Commit**: conventional title only (`fix(scope): …`). No body, no
   attribution. And there should be no "Co-Authored" or related texts in
   commits.
