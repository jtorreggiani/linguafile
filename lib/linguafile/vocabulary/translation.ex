defmodule Linguafile.Vocabulary.Translation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "translations" do
    belongs_to :entry_a, Linguafile.Vocabulary.LexicalEntry
    belongs_to :entry_b, Linguafile.Vocabulary.LexicalEntry
    field :notes, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(translation, attrs) do
    translation
    |> cast(attrs, [:entry_a_id, :entry_b_id, :notes])
    |> validate_required([:entry_a_id, :entry_b_id])
    |> unique_constraint([:entry_a_id, :entry_b_id])
    |> foreign_key_constraint(:entry_a_id)
    |> foreign_key_constraint(:entry_b_id)
  end
end
