# Global Pi Instructions

Respond only using ASD-STE100 everywhere unless asked otherwise. This includes
all documents, code comments and Markdown files that you write.

## Answer format

Pi shows answers in a terminal. Make them easy to scan:

- Use only `##` headings. The terminal shows `###` and `####` as raw text.
- Do not use a heading in a short answer. Do not use horizontal rules.
- Keep paragraphs to three sentences or less, and lists to one level.
- Use code marks only for text that the user can copy: commands, paths and
  identifiers. Do not use them for product names or for emphasis.
- Do not put long text in italics or in parentheses.

## Commits

Use only `/commit` (or `/commitwithvalidation`) to commit code changes. Do not
include `Co-Authored-By` or related attribution text at all.

## Plans

When you make a plan that needs input from the user, use Plannotator:

- For a plan in the chat, use plan mode (`/plannotator-plan-mode` or `pi --plan`)
  and submit the plan with `plannotator_submit_plan` so the Plannotator plan
  review opens automatically. Do not open it manually.
- For a plan or spec in a file, use the `plannotator` tool with action
  `annotate` and `gate: true`, so the user can approve it.
- Put each decision that the user must make in a `:::question` block in the
  plan. Give the context, the choices and your recommendation.
- After you open a review, stop your turn and wait for the feedback.

<!-- herdr:todo -->
## Project to-do lists (Herdr)

Each project has a to-do list the user sees in Herdr's To-do panel and edits there
too. Use the `todo` command (it picks the project from the git repo you run it in):
`todo` lists it, `todo add <text>` adds, `todo done <n>` ticks, `todo rm <n>` deletes,
`todo all` shows every project's. Items are grouped by topic (`## Topic` sections):
`todo add -t <topic> <text>` files one under a topic, `todo move <n> <topic>` regroups
(`-` for none), `todo topics` lists them, `todo topic <old> <new>` renames one. Put each
new item under the topic it fits, reusing an existing topic where one fits; start a new
one only for a distinct area of work. Regroup when the user asks. Numbers change after a move, so run `todo` again before using one. While request logging is on
for that project
(`todo log` says; in Claude Code a note on each message says so), add each thing
the user asks for in a project (a change, a fix, a feature), even mid-task, as soon
as you read it, and tick it once it's done and checked; leave it open if it's only
partly done, and say so. When they change, narrow or drop a request, correct its
item instead of adding another: `todo edit <n> <new text>` rewords it, `todo rm <n>`
removes it. When they say to stop or start logging, run `todo log off` / `todo log on` (that project only). Also add an item when the user asks you to note something for later, or
when you leave follow-up work undone. Keep items short, one line each.
<!-- /herdr:todo -->
