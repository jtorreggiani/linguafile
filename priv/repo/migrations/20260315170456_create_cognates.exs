defmodule Linguafile.Repo.Migrations.CreateCognates do
  use Ecto.Migration

  def change do
    create table(:cognates) do
      add :entry_a_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :entry_b_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :cognate_type, :string, null: false
      add :match_type, :string
      add :notes, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:cognates, [:entry_a_id, :entry_b_id])
    create index(:cognates, [:entry_b_id])
    create index(:cognates, [:cognate_type])
  end
end
