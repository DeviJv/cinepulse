defmodule Cinepulse.Movies.Movie do
  use Ecto.Schema
  alias Cinepulse.Movies.MovieCredit
  import Ecto.Changeset

  import Cinepulse.ChangesetHelper
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "movies" do
    field :title, :string
    field :slug, :string
    field :synopsis, :string
    field :release_year, :integer
    field :duration_minutes, :integer
    field :poster_url, :string
    field :cover, :string, default: "/images/placeholder.jpg"

    many_to_many :genres, Cinepulse.Movies.Genre,
      join_through: "movie_genres",
      on_replace: :delete

    has_many :movie_credits, Cinepulse.Movies.MovieCredit, on_replace: :delete
    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(movie, attrs, genres \\ nil) do
    movie
    |> cast(attrs, [
      :title,
      :slug,
      :synopsis,
      :release_year,
      :duration_minutes,
      :poster_url,
      :cover
    ])
    |> normalize_fields(:title)
    |> maybe_generate_slug(:title)
    |> validate_required([
      :title,
      :slug,
      :release_year,
      :duration_minutes,
      :cover
    ])
    |> validate_length(:title, min: 2, max: 150)
    |> validate_length(:slug, min: 2, max: 200)
    |> validate_format(:slug, ~r/^[a-z0-9]+(?:-[a-z0-9]+)*$/,
      message: "Allowed Lower Case, Number, and dash (-)"
    )
    |> validate_number(:release_year, greater_than: 1887)
    |> validate_number(:duration_minutes, greater_than: 0)
    |> unique_constraint(:slug)
    |> cast_assoc(:movie_credits,
      with: &MovieCredit.nested_changeset/2,
      sort_param: :credits_sort,
      drop_param: :credits_drop
    )
    |> maybe_put_genre(genres)
  end

  defp maybe_put_genre(changeset, genres) when is_list(genres),
    do: changeset |> put_assoc(:genres, genres)

  defp maybe_put_genre(changeset, _genres),
    do: changeset
end
