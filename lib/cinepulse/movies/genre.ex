defmodule Cinepulse.Movies.Genre do
  use Ecto.Schema
  import Ecto.Changeset

  import Cinepulse.ChangesetHelper

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "genres" do
    field :name, :string
    field :slug, :string

    many_to_many :movies, Cinepulse.Movies.Movie,
      join_through: "movie_genres",
      on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(genre, attrs) do
    genre
    |> cast(attrs, [:name, :slug])
    |> normalize_fields(:name)
    |> maybe_generate_slug(:name)
    |> validate_required([:name, :slug])
    |> validate_length(:name, min: 2, max: 50)
    |> validate_length(:slug, min: 2, max: 60)
    |> validate_format(:slug, ~r/^[a-z0-9]+(?:-[a-z0-9]+)*$/,
      message: "Allowed Lower Case, Number, and dash (-)"
    )
    |> unique_constraint(:slug)
    |> unique_constraint(:name)
  end
end
