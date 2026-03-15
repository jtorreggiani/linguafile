defmodule Linguafile.Vocabulary.EntryPhrase do
  use Ecto.Schema
  import Ecto.Changeset

  schema "entry_phrases" do
    belongs_to :lexical_entry, Linguafile.Vocabulary.LexicalEntry
    belongs_to :phrase, Linguafile.Vocabulary.Phrase

    timestamps(type: :utc_datetime)
  end

  def changeset(entry_phrase, attrs) do
    entry_phrase
    |> cast(attrs, [:lexical_entry_id, :phrase_id])
    |> validate_required([:lexical_entry_id, :phrase_id])
    |> unique_constraint([:lexical_entry_id, :phrase_id])
    |> foreign_key_constraint(:lexical_entry_id)
    |> foreign_key_constraint(:phrase_id)
  end
end
