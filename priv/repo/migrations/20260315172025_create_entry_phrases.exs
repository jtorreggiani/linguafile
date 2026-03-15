defmodule Linguafile.Repo.Migrations.CreateEntryPhrases do
  use Ecto.Migration

  def change do
    create table(:entry_phrases) do
      add :lexical_entry_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :phrase_id, references(:phrases, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:entry_phrases, [:lexical_entry_id, :phrase_id])
    create index(:entry_phrases, [:phrase_id])
  end
end
