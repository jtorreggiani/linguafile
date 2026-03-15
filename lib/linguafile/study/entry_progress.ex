defmodule Linguafile.Study.EntryProgress do
  use Ecto.Schema
  import Ecto.Changeset

  schema "entry_progress" do
    belongs_to :lexical_entry, Linguafile.Vocabulary.LexicalEntry
    field :ease_factor, :float, default: 2.5
    field :interval, :integer, default: 0
    field :repetitions, :integer, default: 0
    field :next_review_date, :date

    timestamps(type: :utc_datetime)
  end

  def changeset(progress, attrs) do
    progress
    |> cast(attrs, [:lexical_entry_id, :ease_factor, :interval, :repetitions, :next_review_date])
    |> validate_required([:lexical_entry_id])
    |> unique_constraint(:lexical_entry_id)
    |> foreign_key_constraint(:lexical_entry_id)
  end
end
