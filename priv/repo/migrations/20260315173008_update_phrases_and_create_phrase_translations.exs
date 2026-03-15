defmodule Linguafile.Repo.Migrations.UpdatePhrasesAndCreatePhraseTranslations do
  use Ecto.Migration

  def change do
    alter table(:phrases) do
      remove :translation
    end

    create table(:phrase_translations) do
      add :phrase_a_id, references(:phrases, on_delete: :delete_all), null: false
      add :phrase_b_id, references(:phrases, on_delete: :delete_all), null: false
      add :notes, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:phrase_translations, [:phrase_a_id, :phrase_b_id])
    create index(:phrase_translations, [:phrase_b_id])
  end
end
