defmodule Linguafile.Vocabulary.GrammarRule do
  use Ecto.Schema
  import Ecto.Changeset

  schema "grammar_rules" do
    field :title, :string
    field :language, :string
    field :explanation, :string
    field :examples, :string

    many_to_many :entries, Linguafile.Vocabulary.LexicalEntry, join_through: "entry_grammar_rules"

    timestamps(type: :utc_datetime)
  end

  def changeset(rule, attrs) do
    rule
    |> cast(attrs, [:title, :language, :explanation, :examples])
    |> validate_required([:title, :language])
  end
end
