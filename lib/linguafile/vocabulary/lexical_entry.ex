defmodule Linguafile.Vocabulary.LexicalEntry do
  use Ecto.Schema
  import Ecto.Changeset

  schema "lexical_entries" do
    field :text, :string
    field :language, :string
    field :part_of_speech, :string
    field :notes, :string
    field :frequency_rank, :integer

    timestamps(type: :utc_datetime)
  end

  @required_fields ~w(text language)a
  @optional_fields ~w(part_of_speech notes frequency_rank)a

  def changeset(entry, attrs) do
    entry
    |> cast(attrs, @required_fields ++ @optional_fields)
    |> validate_required(@required_fields)
    |> unique_constraint([:text, :language, :part_of_speech])
  end
end
