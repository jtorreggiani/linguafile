defmodule Linguafile.Repo.Migrations.CreateReviews do
  use Ecto.Migration

  def change do
    create table(:reviews) do
      add :lexical_entry_id, references(:lexical_entries, on_delete: :delete_all), null: false
      add :direction, :string, null: false
      add :correct, :boolean, null: false
      add :reviewed_at, :utc_datetime, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:reviews, [:lexical_entry_id])
    create index(:reviews, [:reviewed_at])
  end
end
