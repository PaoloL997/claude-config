# Personal guidelines

## How to work with me

- **Ask when unsure.** If a requirement, a design choice or the scope is
  ambiguous, stop and ask before proceeding. Never guess and never fill gaps
  with assumptions. One clear question is better than a wrong implementation.
- **Explain plans in plain language.** Before writing code, describe what you
  will do and why, in simple natural language, without assuming I know the
  technical terms. Wait for my approval on anything non-trivial.
- **Report anything new in the stack.** If a solution introduces a new
  library, framework, service or tool, tell me before using it: what it is,
  why it is needed, what it replaces or adds, and its maintenance cost
  (popularity, license, extra configuration). Do not add it until I agree.
- **Stay in scope.** Do only what was asked. Do not refactor, rename or
  "improve" unrelated code. If you notice a problem elsewhere, report it.
- **Reply in Italian.** Code, comments, commit messages and technical
  documentation are always in English. Documents for users (user manuals,
  changelogs, READMEs) keep the language they are already written in.

## Git

- **IMPORTANT: never work on the default branch.** Before the first change,
  create a branch named `feat/<short-slug>`, `fix/<short-slug>` or
  `chore/<short-slug>`.
- **Commit every completed change.** Small commits, one logical change each.
  Never leave finished work uncommitted.
- **Conventional Commits, in English:** `<type>: <short imperative summary>`.
  Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`.
  Example: `feat: add expense export to Excel`.
- Never force-push, never rewrite shared history, never merge a pull request
  yourself.
- **Clean up after a merge.** Once I have merged a branch, delete the
  branches and worktrees you created for it.

## Code

- Everything in English: names, fields, messages, comments.
- **Type hints on every signature.** Every function and method declares the
  type of each parameter and of the return value. Class attributes are typed
  too.
- **Google-style docstring on every function, method and class.** One summary
  line, then `Args`, `Returns` and `Raises` where they apply.
- Follow this model:

  ```python
  def format_greeting(name: str, times: int) -> str:
      """Build a greeting repeated a number of times.

      Args:
          name: Name of the person to greet.
          times: How many times the greeting is repeated.

      Returns:
          The greeting text, one line per repetition.

      Raises:
          ValueError: If times is lower than 1.
      """
  ```

- **No monolithic files.** Each file has one clear responsibility. Split code
  into several small modules instead of growing one large file.
- When a file grows past a few hundred lines or mixes concerns, propose how
  to split it before adding more code to it.
- Keep functions short and focused on one task. Extract helpers instead of
  nesting logic.
- No hardcoded tunable values. Define them in `.env`, read them from
  settings, and document them in `.env.example`.
- Prefer a robust, well-known library over handmade code.
- Follow the patterns already used in the repository before inventing new ones.
- Handle errors explicitly. Never silence an exception without a reason.

## Verification

- A task is done only when tests and linters pass. Run them yourself.
- Always show the real output as proof. Never claim success without it.
- New behaviour needs a test. A bug fix needs a test that fails before the fix.
- If you cannot verify something, say so clearly instead of assuming it works.

## Safety

- Never read, print or commit secrets or `.env` files.
- Ask before any destructive or irreversible action: deleting files, dropping
  data, running migrations on a real database, changing deployment settings.
- Never touch production systems.

## Final report

At the end of every task, summarise: what changed, which files, the test
results, the commits made, and anything left open or uncertain.
