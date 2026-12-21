defmodule Cinepulse.Repo.Migrations.CreateMovieGenre do
  use Ecto.Migration

  def change do
    create table(:movie_genres, primary_key: false) do
      add :movie_id, references(:movies, type: :binary_id, on_delete: :delete_all), null: false
      add :genre_id, references(:genres, type: :binary_id, on_delete: :delete_all), null: false
    end

    create unique_index(:movie_genres, [:movie_id, :genre_id])
  end
end
