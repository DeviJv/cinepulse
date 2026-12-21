defmodule Cinepulse.Repo.Migrations.CreateArtists do
  use Ecto.Migration

  def change do
    create table(:artists, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :slug, :string, null: false
      add :bio, :text
      add :avatar_url, :string
      add :birth_date, :date

      timestamps(type: :utc_datetime)
    end

    create index(:artists, :name)
    create unique_index(:artists, [:slug])
  end
end
