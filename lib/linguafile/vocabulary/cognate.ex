defmodule Linguafile.Vocabulary.Cognate do
  use Ecto.Schema
  import Ecto.Changeset

  schema "cognates" do
    belongs_to :entry_a, Linguafile.Vocabulary.LexicalEntry
    belongs_to :entry_b, Linguafile.Vocabulary.LexicalEntry
    field :cognate_type, :string
    field :match_type, :string
    field :notes, :string

    timestamps(type: :utc_datetime)
  end

  @cognate_types ~w(true_cognate false_friend false_match partial_cognate)

  def changeset(cognate, attrs) do
    cognate
    |> cast(attrs, [:entry_a_id, :entry_b_id, :cognate_type, :match_type, :notes])
    |> validate_required([:entry_a_id, :entry_b_id, :cognate_type])
    |> validate_inclusion(:cognate_type, @cognate_types)
    |> unique_constraint([:entry_a_id, :entry_b_id])
    |> foreign_key_constraint(:entry_a_id)
    |> foreign_key_constraint(:entry_b_id)
  end
end
