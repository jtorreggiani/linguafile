defmodule Linguafile.Repo.Migrations.CreateEntryProgress do
  use Ecto.Migration

  def change do
    create table(:entry_progress) do
      add :lexical_entry_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :ease_factor, :float, null: false, default: 2.5
      add :interval, :integer, null: false, default: 0
      add :repetitions, :integer, null: false, default: 0
      add :next_review_date, :date

      timestamps(type: :utc_datetime)
    end

    create unique_index(:entry_progress, [:lexical_entry_id])
    create index(:entry_progress, [:next_review_date])
  end
end
