defmodule Cinepulse.Repo.Migrations.CreateGenres do
  use Ecto.Migration

  def change do
    create table(:genres, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, size: 50, null: false
      add :slug, :string, size: 60, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:genres, [:slug])
    create unique_index(:genres, [:name])
  end
end
