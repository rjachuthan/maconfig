---
description: Stage this task's changes and commit them with a conventional title only, no review
argument-hint: "[commit title hint]"
---

Commit the changes in the current directory using Rituraj Achuthan's email.

1. Stage the changes this task made. Leave out files from other work, and
   never stage secrets (`.env`, credentials, `settings.local.json`).
2. Commit with a conventional commit title only (`fix(scope): …`), using
   `$ARGUMENTS` as a hint for the title if given. No description, and no
   Co-Authored-By, Claude-Session or other attribution line.
3. Show the commit hash and title.
