defmodule Cinepulse.Movies.Genre do
  use Ecto.Schema
  import Ecto.Changeset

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
    |> normalize_fields()
    |> maybe_generate_slug()
    |> validate_required([:name, :slug])
    |> validate_length(:name, min: 2, max: 50)
    |> validate_length(:slug, min: 2, max: 60)
    |> validate_format(:slug, ~r/^[a-z0-9]+(?:-[a-z0-9]+)*$/,
      message: "Allowed Lower Case, Number, and dash (-)"
    )
    |> unique_constraint(:slug)
    |> unique_constraint(:name)
  end

  defp normalize_fields(changeset) do
    changeset
    |> update_change(:name, fn
      name when is_binary(name) -> String.trim(name)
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
    case {get_field(changeset, :slug), get_change(changeset, :name)} do
      {slug, name} when slug in [nil, ""] and is_binary(name) ->
        generated =
          name
          |> slugify()

        put_change(changeset, :slug, generated)

      _ ->
        changeset
    end
  end

  def slugify(name) when is_binary(name) do
    name
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/u, "-")
    |> String.trim("-")
  end
end
