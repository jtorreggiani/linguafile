# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What is Linguafile

Linguafile is a language-learning web application built with Elixir/Phoenix 1.8, LiveView 1.1, Ecto with PostgreSQL, and Tailwind CSS v4. It is in early development (v0.1.0).

## Common Commands

```bash
mix setup                # Install deps, create DB, run migrations, build assets
mix phx.server           # Start dev server (or: iex -S mix phx.server)
mix test                 # Run all tests (auto-creates/migrates test DB)
mix test test/path.exs   # Run a single test file
mix test --failed        # Re-run previously failed tests
mix precommit            # Compile (warnings-as-errors), unlock unused deps, format, test
mix ecto.gen.migration name  # Generate a new migration
mix ecto.migrate         # Run pending migrations
mix ecto.reset           # Drop, create, migrate, seed
```

Run `mix precommit` before committing — it enforces zero warnings, formatting, and passing tests.

## Architecture

Standard Phoenix 1.8 structure with two top-level namespaces:

- **`Linguafile`** — business logic (contexts, schemas, repo). Currently a skeleton — add contexts here.
- **`LinguafileWeb`** — web layer (router, controllers, LiveViews, components)

Database: PostgreSQL (`linguafile_dev` / `linguafile_test`), credentials `postgres:postgres` on localhost.

Assets: esbuild bundles `assets/js/app.js`, Tailwind v4 processes `assets/css/app.css`. Only these two entry points exist — all vendor JS/CSS must be imported into them (no external `<script>` or `<link>` tags in templates).

## Key Conventions from AGENTS.md

The `AGENTS.md` file contains detailed Phoenix 1.8 / LiveView / Ecto / HEEx rules. Key highlights:

- **HTTP client**: Use `Req` (already a dependency). Do not add HTTPoison, Tesla, or httpc.
- **LiveView templates**: Must begin with `<Layouts.app flash={@flash} ...>`. `Layouts` is already aliased.
- **Icons**: Use the `<.icon name="hero-x-mark">` component. Never use Heroicons modules directly.
- **Forms**: Always use `to_form/2` → `@form` assign → `<.form for={@form}>` / `<.input field={@form[:field]}>`. Never pass changesets to templates.
- **Streams**: Use LiveView streams for all collections. Never use deprecated `phx-update="append"/"prepend"`.
- **CSS**: Tailwind v4 — no `tailwind.config.js`, uses `@import "tailwindcss" source(none)` syntax. Never use `@apply`. Write Tailwind classes directly rather than using daisyUI components.
- **JS hooks**: Prefer colocated hooks (`:type={Phoenix.LiveView.ColocatedHook}`, name starts with `.`). Never write inline `<script>` tags in HEEx.
- **No `else if`**: Elixir doesn't support `if/else if`. Use `cond` or `case` for multiple branches.
- **Ecto**: `:string` type for both string and text columns. Use `Ecto.Changeset.get_field/2` to access changeset fields. Never put programmatic fields (like `user_id`) in `cast`.
- **Tests**: Use `start_supervised!/1` for processes. Avoid `Process.sleep`. Use `LazyHTML` for HTML assertions.
- **Router scopes**: The alias prefix is automatic — don't duplicate it in module names.
