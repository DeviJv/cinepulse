defmodule Cinepulse.Movies.Movie do
  use Ecto.Schema
  import Ecto.Changeset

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
    |> normalize_fields()
    |> maybe_generate_slug()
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
    |> maybe_put_genre(genres)
  end

  defp maybe_put_genre(changeset, genres) when is_list(genres),
    do: changeset |> put_assoc(:genres, genres)

  defp maybe_put_genre(changeset, _genres),
    do: changeset

  defp normalize_fields(changeset) do
    changeset
    |> update_change(:title, fn
      title when is_binary(title) -> String.trim(title)
      other -> other
    end)
    |> update_change(:slug, fn
      slug when is_binary(slug) ->
        slug |> String.trim() |> String.downcase()

      other ->
        other
    end)
  end

  defp maybe_generate_slug(changeset) do
    case {get_field(changeset, :slug), get_change(changeset, :title)} do
      {slug, title} when slug in [nil, ""] and is_binary(title) ->
        generated =
          title
          |> slugify()

        put_change(changeset, :slug, generated)

      _ ->
        changeset
    end
  end

  def slugify(title) when is_binary(title) do
    title
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/u, "-")
    |> String.trim("-")
  end
end
