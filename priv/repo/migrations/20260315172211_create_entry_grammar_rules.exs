defmodule Linguafile.Repo.Migrations.CreateEntryGrammarRules do
  use Ecto.Migration

  def change do
    create table(:entry_grammar_rules) do
      add :lexical_entry_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :grammar_rule_id, references(:grammar_rules, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:entry_grammar_rules, [:lexical_entry_id, :grammar_rule_id])
    create index(:entry_grammar_rules, [:grammar_rule_id])
  end
end
