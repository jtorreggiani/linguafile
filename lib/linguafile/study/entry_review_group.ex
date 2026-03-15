defmodule Linguafile.Study.EntryReviewGroup do
  use Ecto.Schema
  import Ecto.Changeset

  schema "entry_review_groups" do
    belongs_to :lexical_entry, Linguafile.Vocabulary.LexicalEntry
    belongs_to :review_group, Linguafile.Study.ReviewGroup

    timestamps(type: :utc_datetime)
  end

  def changeset(entry_review_group, attrs) do
    entry_review_group
    |> cast(attrs, [:lexical_entry_id, :review_group_id])
    |> validate_required([:lexical_entry_id, :review_group_id])
    |> unique_constraint([:lexical_entry_id, :review_group_id])
    |> foreign_key_constraint(:lexical_entry_id)
    |> foreign_key_constraint(:review_group_id)
  end
end
