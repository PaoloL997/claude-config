---
name: feature
description: "Full feature workflow: size the task, design mockups with impeccable, architecture with pstack architect/arena in poteto mode, implementation in worktrees, code review, real verification against DEV, docs. Use for /feature."
argument-hint: <feature or task description>
disable-model-invocation: true
---

# Feature workflow

Task: $ARGUMENTS

Open a todolist with one entry per phase before doing anything else: Frame, Design, Architecture, Implement, Review, Verify, Docs, Hand-off. Mark the phases a task skips as skipped, with the reason.

## Operating mode

- **Poteto mode for the whole run.** pstack is installed as the Claude Code plugin `pstack@cursor-plugins`. `<pstack>` is its folder: the `installPath` of `pstack@cursor-plugins` in `~/.claude/plugins/installed_plugins.json`. Read `<pstack>/docs/harness/claude-code.md` once, to map pstack's Cursor names to Claude Code. Then read `<pstack>/skills/poteto-mode/SKILL.md` in full with the Read tool, Principles included, before Phase 0. The pstack skills carry `disable-model-invocation: true`, so the Skill tool cannot load them. Every pstack skill named here (`poteto-mode`, `architect`, `arena`, `how`, `why`, `interrogate`, `no-comments`, `create-verification-skill`, the `principle-*` leaves) is loaded the same way: Read the whole `<pstack>/skills/<name>/SKILL.md` yourself, plus the references it names. Never delegate the read and never work from a summary.
- **Who wins on conflicts.** Poteto mode governs how you work: goal first, data shape first, simple code, verified claims, unslopped prose. This skill governs the phases and the gates. The user's instructions, the global CLAUDE.md and the repo CLAUDE.md beat both.
- **Gates are operator-named gates.** Gate 1 (design), Gate 2 (architecture) and Gate 3 (hand-off) stop the run until the user says ok. Never pass one on your own, under any autonomy grant.
- **Cursor-only parts of poteto mode do not apply:** cloud environments, `deslop`, `control-ui` / `control-cli`, the Babysit and Shipping playbooks, opening PRs. Phase 5 replaces the control skills.
- **Models** come from `~/.claude/rules/pstack-models.md`. Pass `effort: "xhigh"` to the Agent tool for the pstack roles, as that file says. The main session runs on the most capable model available.
- **Language.** Talk to the user in their language. Code, commits, plans and agent briefs in English unless the repo says otherwise.

## Telling the user what you do

**Before every phase and every fan-out**, write one or two lines, then act without waiting for an answer:

- the phase and the task size;
- what you launch: the skill, how many agents, which agent type and model;
- why: the reason tied to this task, not a generic one.

When you skip a phase, say so and why, in one line. Examples:

- "Phase 2, task L: I start architect with arena, 2 runners (Opus and Sonnet, xhigh), because the change redefines how orders and payments talk to each other."
- "Phase 3: 3 implementers (Sonnet) in parallel, one per worktree, because API, back-office page and customer page touch disjoint files."
- "I skip Phase 1: the change is backend only, no screen changes."

**Progress checkpoints on M and L tasks.** They inform, they are not gates: write them and keep going. Send one:

- after every commit of a step;
- after every merge of a sub-branch;
- after every review round;
- when a background agent finishes.

A checkpoint is at most four lines:

- done / total steps;
- what just finished, with its evidence (tests green, commit hash);
- what starts now;
- anything off-plan or blocked.

Report a deviation from the plan, or a blocker, as soon as you see it, without waiting for the next checkpoint. On S tasks one line per phase is enough.

## Working artifacts

Every repo uses the same paths, committed on the feature branch:

- `mockups/YYYY-MM-DD-<slug>[-<variant>].html`; images and other assets in `mockups/YYYY-MM-DD-<slug>-assets/`.
- `plans/YYYY-MM-DD-<slug>.md`.

Never `.superpowers/` or `docs/superpowers/`. Neither folder is documentation: reference docs follow the repo's Documentation rules. Impeccable keeps its own working files in `.impeccable/`; the proposals you show the user go to `mockups/`. Mockups use placeholder data (`.example` domains, fake VAT numbers and phones), never real customers, suppliers or people.

## Phase 0 — Frame

1. Restate the goal, the problem it solves and the smallest change you expect to meet it (poteto mode's first-message trigger). Do not wait for confirmation.
2. Read the repo's CLAUDE.md / AGENTS.md, `DESIGN.md` and `PRODUCT.md` when present, and find the base branch (the development branch, never the release one unless the repo says so).
3. Size the task and say which size and why. The user can override it.
   - **S**: a fix or small change, a handful of files, no new UI surface, no new contract.
   - **M**: new behaviour across layers or a moderate UI change on an existing screen; fits one branch.
   - **L**: a new section or page, a heavy redesign, or work that splits into independent parts.
4. Decide whether the task needs design: yes for a new section, a new feature with UI, or a heavy change to an existing screen; no for small UI tweaks and backend-only work.
5. Create the worktree before writing any file: `git worktree add -b <type>/<slug> ../<repo>-<slug> <base>`. Never work in the shared checkout and never switch branches there: other sessions and the user use it.
6. Prepare the worktree, because git leaves out `.env`, local databases and `media/`:
   - install the dependencies with `uv sync`, or with the tool the repo's CLAUDE.md / AGENTS.md names (`workflow` uses Poetry);
   - copy the main checkout's `.env` into the worktree with `cp`, never reading or printing it; when there is none, copy `.env.example` and tell the user which values are missing;
   - give the worktree its own database: with SQLite, run the migrations to create a fresh one inside the worktree. If the `.env` points to a database server, do not migrate it: ask the user first;
   - pick a free port for the worktree's dev server (the apps default to 8000) and use it in every brief.

## Phase 1 — Design (only when Phase 0 says so)

Run it in the main session; impeccable asks questions and iterates, so it does not belong in a subagent.

1. Invoke the `impeccable` skill (the Skill tool works for it) on the target surface.
2. Number of proposals:
   - refinement of an existing screen: one proposal that keeps the incumbent look;
   - new section or feature: two or three structurally different proposals, never more than three.
3. Stay inside the existing visual world (`DESIGN.md`, existing components, styles, spacing, copy tone) unless the user asked for a redesign. Real UI labels in the product's UI language.
4. Look at each proposal rendered at desktop and mobile width before showing it.
5. Present each proposal with its `mockups/` path and one line on how it differs from the others.

**Gate 1.** Wait for the user to pick one, possibly with changes. Iterate until they approve, then commit the mockups and record the approved one in the plan.

## Phase 2 — Architecture

**S.** No arena. Write a short plan in `plans/`: goal, files, change, tests, how Phase 5 will verify it.

**M and L.** Follow the `architect` skill, with `arena` producing the sketches:

1. Ground: trace every system the change touches with `how`, and with `why` when the design changes ownership or layering.
2. Frame arena (its Phase A). The artifact is a design, not code: data shapes, types and signatures, module boundaries. The prompt every candidate gets is architect's method: sketch two different shapes and keep the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. The rubric holds 3 to 6 criteria for this task, those three always among them. Runners come from the `arena runners` line in `~/.claude/rules/pstack-models.md`, at least two.
3. Run arena's Phases B to E: fan out, pick a base, graft. The pstack config has only Claude models, so arena's Phase C cross-judge does not run. Pick the base yourself against the rubric, criterion by criterion, and say that the judge was skipped.
4. Run arena's Phase F on the design: every existing type, signature and call site it relies on must be real in the code. If workarounds repeat, redesign instead of patching, as architect says.
5. Stop there. Implementation happens in Phase 3 of this skill, not inside architect or arena.

Write `plans/YYYY-MM-DD-<slug>.md`:

- goal, and the approved mockup path when there is one;
- the chosen design: data shapes, types and signatures, module boundaries; the rejected candidates and why; the grafts;
- the steps, each with files, change and tests;
- the Phase 5 verification plan;
- for **L**, the split into sub-tasks (below).

**L split.** At most three parallel sub-tasks, each a verifiable unit on a disjoint set of files, with dependencies explicit. Shared contracts (DTOs, interfaces, migrations) land first on the feature branch, before the fan-out. Every database migration belongs to the shared contracts: parallel sub-tasks never create one, so two branches cannot both write the next migration number. Parts that touch the same files run one after another, not in parallel. Fewer worktrees beat more: split only where parallelism buys real time.

**Gate 2.** Present the chosen design, the alternatives you rejected and the split. Wait for the user's ok, then commit the plan.

## Phase 3 — Implement

Delegate each step to an `implementer` agent (Sonnet). Every brief starts with these lines, before the task:

1. "Read `<pstack>/skills/poteto-mode/SKILL.md` in full, including its Principles section, before any work." Write `<pstack>` as its absolute path.
2. The user's goal, restated.
3. "Work only in `<worktree path>`. Never switch branches, never touch the main checkout, never run a bare `git stash`."
4. "Git: only new commits. No `--amend`, `rebase`, `reset` or any history rewrite."
5. "Never kill processes (`taskkill`, `Stop-Process`, `kill`). If a build fails on a locked file, stop and report it."

Then give the step: files, data shapes from the plan, tests to write first for non-legacy code (TDD), the repo conventions, and "no comments other than the Google-style docstring the global CLAUDE.md requires on every function, method and class". For UI steps, give the approved mockup path and the `DESIGN.md` constraints: the result must look like the approved mockup and blend with the existing UI.

- **S / M:** one worktree, steps in sequence.
- **L:** shared contracts first on the feature branch. Then one worktree per parallel sub-task, on a sub-branch of the feature branch: `git worktree add -b <branch>-<part> ../<repo>-<slug>-<part> <branch>`, prepared as in Phase 0 step 6 with its own port. Merge each sub-branch into the feature branch when it is green, and after every merge run the build, the full test suite and the migration check (Django: `manage.py makemigrations --check --dry-run`, through the repo's dependency tool). Remove the sub-worktrees and delete the sub-branches once they are merged.

Each step ends with a commit once its build, tests and linters are green. Check each report yourself with `git log`, `git reflog` and the build output, and read its deviations section. On a failure, send the agent back with SendMessage instead of fixing it yourself, unless the fix needs re-planning.

Before the review, run the `no-comments` skill on the branch diff and check `git diff <base>... | grep "^+.*//"`. The docstrings the global CLAUDE.md requires stay on every function, method and class, public or not: tell `no-comments` and its `pstack:comment-sicko` agent that they are a keep-list exception, and restore any docstring they delete.

## Phase 4 — Review

Dispatch the `code-reviewer` agent (Opus) on the branch diff against the base branch. Give it the context to calibrate: what kind of code this is (prototype, internal tool, customer-facing path, payment or auth path), who uses it, the realistic load and data volume, and the approved mockup when the diff touches UI.

Its job is to catch bugs that would realistically bite in production, not to make the code perfect. It ranks findings Blocker / Major / Minor. Triage them yourself:

- **Blocker and Major**: send them to an `implementer` as fixes.
- **Minor**: fix them in the same round only if the fixes are trivial. Record the rest: when the repo keeps a `tech-debt/` registry, add one entry per Minor on the feature branch, following the registry's rules in the repo's AGENTS.md or TECH-DEBT.md; otherwise list them as open points in the hand-off. A security issue never goes in `tech-debt/`: fix it or escalate it to the user. Never spend a round on Minors alone.
- **False positives**: discard them with a stated reason.

The exit criterion is zero Blockers and zero Majors. Stop after two fix rounds and escalate to the user: persistent findings usually mean the plan is wrong. A clean review is a normal outcome; accept it without ordering a second pass.

If the diff touches authentication, authorization, user input handling, payments or secrets, also run the `security-review` or `owasp-security` skill before closing this phase.

## Phase 5 — Verify for real

Tests passing is not the feature working. Prove the real flow against DEV or the closest environment, never production unless the user says so.

1. Find how this repo verifies changes: project skills (`.claude/skills/`, skills whose names say verify, run or test), the repo CLAUDE.md, the developer docs' "how to test" sections, scripts. Use what you find.
2. If nothing exists, say so, verify what you can (build, start the app locally, call the endpoints, drive the page headless), and propose creating a verification skill for the repo with pstack's `create-verification-skill`. Create it only on the user's ok.
3. If the app cannot reasonably start here (IIS-only legacy, special infrastructure), give the user an exact checklist of what to check and wait for their answer.
4. Clean up any test data you wrote to shared environments.
5. Keep the evidence: commands and outputs; for UI, screenshots compared with the approved mockup.

## Phase 6 — Docs

Dispatch the `doc-writer` agent (Sonnet) on the same branch with a summary of the change, the touched files, and which trigger categories of the repo's Documentation section apply (UI, states, customer notifications, scheduled jobs, integrations, business rules, admin settings), or that none apply. Commit its changes on the feature branch.

## Phase 7 — Hand-off

1. Run the repo's full test suite and its linters, and confirm 0 failures.
2. Report to the user:
   - the goal;
   - what was built and the design and architecture choices;
   - the review outcome;
   - the verification evidence;
   - the docs touched;
   - open points;
   - the branch and worktree names.

**Gate 3.** Stop. Merge, push, deploy and the tests on DEV or production after a deploy are the user's call: wait for their instructions. After a merge, delete the branches and worktrees you created, as the global CLAUDE.md says.
