defmodule Cinepulse.Repo.Migrations.CreateMovies do
  use Ecto.Migration

  def change do
    create table(:movies, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :title, :string, null: false
      add :slug, :string, null: false
      add :synopsis, :text
      add :release_year, :integer, null: false
      add :duration_minutes, :integer, null: false
      add :poster_url, :string
      add :cover, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:movies, [:slug])
  end
end
