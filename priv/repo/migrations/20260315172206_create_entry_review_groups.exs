defmodule Linguafile.Repo.Migrations.CreateEntryReviewGroups do
  use Ecto.Migration

  def change do
    create table(:entry_review_groups) do
      add :lexical_entry_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :review_group_id, references(:review_groups, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:entry_review_groups, [:lexical_entry_id, :review_group_id])
    create index(:entry_review_groups, [:review_group_id])
  end
end
