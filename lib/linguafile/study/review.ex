defmodule Linguafile.Study.Review do
  use Ecto.Schema
  import Ecto.Changeset

  schema "reviews" do
    belongs_to :lexical_entry, Linguafile.Vocabulary.LexicalEntry
    field :direction, :string
    field :correct, :boolean
    field :reviewed_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  def changeset(review, attrs) do
    review
    |> cast(attrs, [:lexical_entry_id, :direction, :correct, :reviewed_at])
    |> validate_required([:lexical_entry_id, :direction, :correct, :reviewed_at])
    |> foreign_key_constraint(:lexical_entry_id)
  end
end
