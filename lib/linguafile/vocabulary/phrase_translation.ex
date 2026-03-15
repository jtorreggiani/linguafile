defmodule Linguafile.Vocabulary.PhraseTranslation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "phrase_translations" do
    belongs_to :phrase_a, Linguafile.Vocabulary.Phrase
    belongs_to :phrase_b, Linguafile.Vocabulary.Phrase
    field :notes, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(phrase_translation, attrs) do
    phrase_translation
    |> cast(attrs, [:phrase_a_id, :phrase_b_id, :notes])
    |> validate_required([:phrase_a_id, :phrase_b_id])
    |> unique_constraint([:phrase_a_id, :phrase_b_id])
    |> foreign_key_constraint(:phrase_a_id)
    |> foreign_key_constraint(:phrase_b_id)
  end
end
