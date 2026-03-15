defmodule Linguafile.Repo.Migrations.CreateReviewGroups do
  use Ecto.Migration

  def change do
    create table(:review_groups) do
      add :name, :string, null: false
      add :description, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:review_groups, [:name])
  end
end
