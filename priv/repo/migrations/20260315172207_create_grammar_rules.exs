defmodule Linguafile.Repo.Migrations.CreateGrammarRules do
  use Ecto.Migration

  def change do
    create table(:grammar_rules) do
      add :title, :string, null: false
      add :language, :string, null: false
      add :explanation, :string
      add :examples, :string

      timestamps(type: :utc_datetime)
    end

    create index(:grammar_rules, [:language])
  end
end
