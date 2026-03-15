# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What is Linguafile

Linguafile is a language-learning web application built with Elixir/Phoenix 1.8, LiveView 1.1, Ecto with PostgreSQL, and Tailwind CSS v4. It is designed to support multiple languages with cross-language cognate analysis. Currently in early development (v0.1.0).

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

Standard Phoenix 1.8 structure with three context boundaries:

- **`Linguafile.Vocabulary`** — core linguistic data: lexical entries, translations, cognates, phrases, phrase translations, grammar rules. Language-agnostic — each entry has a `language` field (e.g. "it", "en", "es").
- **`Linguafile.Study`** — spaced repetition and review: review groups, entry progress, reviews, SM2 algorithm. Manages flashcard sessions and dashboard stats.
- **`LinguafileWeb`** — web layer (router, LiveViews, components)

### Data Model

The schema is language-agnostic. Words are stored as `lexical_entries` with a `language` field. Relationships between words across languages use join tables:

- **`lexical_entries`** — text, language, part_of_speech, notes, frequency_rank. Unique on [text, language, part_of_speech].
- **`translations`** — bidirectional link between two lexical entries across languages (entry_a_id, entry_b_id, notes). IDs are normalized (smaller first) to prevent duplicates.
- **`cognates`** — typed cognate link between entries (cognate_type: true_cognate, false_friend, false_match, partial_cognate; match_type: exact, stem_heuristic, etc.).
- **`phrases`** — text, language, literal_translation, notes. Linked to entries via `entry_phrases` join table.
- **`phrase_translations`** — bidirectional link between two phrases across languages (phrase_a_id, phrase_b_id, notes). Normalized like translations.
- **`grammar_rules`** — title, language, description, examples. Linked to entries via `entry_grammar_rules` join table.
- **`review_groups`** — named collections of entries for focused study. Linked to entries via `entry_review_groups` join table.
- **`entry_progress`** — SM2 spaced repetition state per entry: ease_factor, interval, repetitions, next_review_date.
- **`reviews`** — individual review log: lexical_entry_id, direction, correct, reviewed_at.

### Routes

| Path | LiveView | Description |
|------|----------|-------------|
| `/` | `SearchLive` | Root search page — search across all languages with language filter |
| `/entries` | `EntryLive.Index` | Browse, filter, create, edit, delete lexical entries |
| `/entries/new` | `EntryLive.Edit` (:new) | New entry form |
| `/entries/:id` | `EntryLive.Show` | Entry detail with translations and cognates |
| `/entries/:id/edit` | `EntryLive.Edit` (:edit) | Edit entry form |
| `/phrases` | `PhraseLive.Index` | Browse, filter phrases |
| `/phrases/new` | `PhraseLive.Edit` (:new) | New phrase form |
| `/phrases/:id` | `PhraseLive.Show` | Phrase detail with translations and linked entries |
| `/phrases/:id/edit` | `PhraseLive.Edit` (:edit) | Edit phrase form |
| `/groups` | `ReviewGroupLive.Index` | Browse review groups |
| `/groups/new` | `ReviewGroupLive.Edit` (:new) | New review group form |
| `/groups/:id` | `ReviewGroupLive.Show` | Review group detail with entries |
| `/groups/:id/edit` | `ReviewGroupLive.Edit` (:edit) | Edit review group form |
| `/grammar` | `GrammarRuleLive.Index` | Browse grammar rules |
| `/grammar/new` | `GrammarRuleLive.Edit` (:new) | New grammar rule form |
| `/grammar/:id` | `GrammarRuleLive.Show` | Grammar rule detail with linked entries |
| `/grammar/:id/edit` | `GrammarRuleLive.Edit` (:edit) | Edit grammar rule form |
| `/review` | `FlashcardLive` | Flashcard review session (all due entries) |
| `/review/:group_id` | `FlashcardLive` | Flashcard review session (scoped to group) |
| `/dashboard` | `DashboardLive` | Study dashboard with stats and recent activity |

### Seed Data

`priv/repo/seeds.exs` imports from JSON files in `learn/humanities/languages/italian/`:

- `top-10000-italian-words.json` — 10k Italian entries with frequency ranks
- `top-10000-english-words.json` — 10k English entries with frequency ranks
- `unique_italian.json` — Italian words with no English cognate match
- `cognate_classifications.json` — creates translation + cognate links between Italian and English entries

All imports use upsert (on_conflict) for idempotency.

### Test Fixtures

`test/support/fixtures.ex` provides `entry_fixture/1`, `translation_fixture/3`, `cognate_fixture/3`, `phrase_fixture/1`, and `review_group_fixture/1` for test data creation.

## Database

PostgreSQL (`linguafile_dev` / `linguafile_test`), credentials `postgres:postgres` on localhost.

## Assets

esbuild bundles `assets/js/app.js`, Tailwind v4 processes `assets/css/app.css`. Only these two entry points exist — all vendor JS/CSS must be imported into them (no external `<script>` or `<link>` tags in templates).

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
