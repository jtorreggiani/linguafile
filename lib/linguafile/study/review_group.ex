defmodule Linguafile.Study.ReviewGroup do
  use Ecto.Schema
  import Ecto.Changeset

  schema "review_groups" do
    field :name, :string
    field :description, :string

    many_to_many :entries, Linguafile.Vocabulary.LexicalEntry, join_through: "entry_review_groups"

    timestamps(type: :utc_datetime)
  end

  def changeset(group, attrs) do
    group
    |> cast(attrs, [:name, :description])
    |> validate_required([:name])
    |> unique_constraint(:name)
  end
end
