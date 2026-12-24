defmodule Cinepulse.Repo.Migrations.CreateMovieCredits do
  use Ecto.Migration

  def change do
    create table(:movie_credits, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :movie_id, references(:movies, type: :binary_id, on_delete: :delete_all), null: false
      add :artist_id, references(:artists, type: :binary_id, on_delete: :delete_all), null: false
      add :role, :string, null: false
      add :character_name, :string
      add :billing_order, :integer, null: false
      timestamps(type: :utc_datetime)
    end

    create index(:movie_credits, [:movie_id])
    create unique_index(:movie_credits, [:movie_id, :artist_id, :role])
  end
end
