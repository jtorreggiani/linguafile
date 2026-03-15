defmodule Linguafile.Repo.Migrations.CreateLexicalEntries do
  use Ecto.Migration

  def change do
    create table(:lexical_entries) do
      add :text, :string, null: false
      add :language, :string, null: false
      add :part_of_speech, :string
      add :notes, :string
      add :frequency_rank, :integer

      timestamps(type: :utc_datetime)
    end

    create unique_index(:lexical_entries, [:text, :language, :part_of_speech])
    create index(:lexical_entries, [:language])
    create index(:lexical_entries, [:text])
    create index(:lexical_entries, [:frequency_rank])
  end
end
