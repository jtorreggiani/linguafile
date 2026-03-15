defmodule Linguafile.Vocabulary.Phrase do
  use Ecto.Schema
  import Ecto.Changeset

  schema "phrases" do
    field :text, :string
    field :language, :string
    field :notes, :string

    many_to_many :entries, Linguafile.Vocabulary.LexicalEntry, join_through: "entry_phrases"

    timestamps(type: :utc_datetime)
  end

  @required_fields ~w(text language)a
  @optional_fields ~w(notes)a

  def changeset(phrase, attrs) do
    phrase
    |> cast(attrs, @required_fields ++ @optional_fields)
    |> validate_required(@required_fields)
  end
end
