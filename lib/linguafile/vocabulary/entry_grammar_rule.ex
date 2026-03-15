defmodule Linguafile.Vocabulary.EntryGrammarRule do
  use Ecto.Schema
  import Ecto.Changeset

  schema "entry_grammar_rules" do
    belongs_to :lexical_entry, Linguafile.Vocabulary.LexicalEntry
    belongs_to :grammar_rule, Linguafile.Vocabulary.GrammarRule

    timestamps(type: :utc_datetime)
  end

  def changeset(entry_grammar_rule, attrs) do
    entry_grammar_rule
    |> cast(attrs, [:lexical_entry_id, :grammar_rule_id])
    |> validate_required([:lexical_entry_id, :grammar_rule_id])
    |> unique_constraint([:lexical_entry_id, :grammar_rule_id])
    |> foreign_key_constraint(:lexical_entry_id)
    |> foreign_key_constraint(:grammar_rule_id)
  end
end
