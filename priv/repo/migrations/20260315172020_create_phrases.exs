defmodule Linguafile.Repo.Migrations.CreatePhrases do
  use Ecto.Migration

  def change do
    create table(:phrases) do
      add :text, :string, null: false
      add :language, :string, null: false
      add :translation, :string
      add :notes, :string

      timestamps(type: :utc_datetime)
    end

    create index(:phrases, [:language])
    create index(:phrases, [:text])
  end
end
