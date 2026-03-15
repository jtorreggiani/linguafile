defmodule Linguafile.Repo.Migrations.CreateTranslations do
  use Ecto.Migration

  def change do
    create table(:translations) do
      add :entry_a_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :entry_b_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :notes, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:translations, [:entry_a_id, :entry_b_id])
    create index(:translations, [:entry_b_id])
  end
end
