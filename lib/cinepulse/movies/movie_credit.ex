defmodule Cinepulse.Movies.MovieCredit do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "movie_credits" do
    field :role, Ecto.Enum, values: [:director, :writer, :actor], default: :actor
    field :character_name, :string
    field :billing_order, :integer, default: 0
    belongs_to :movie, Cinepulse.Movies.Movie
    belongs_to :artist, Cinepulse.Movies.Artist
    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(movie_credit, attrs) do
    movie_credit
    |> cast(attrs, [:role, :character_name, :billing_order, :movie_id, :artist_id])
    |> validate_required([:role, :billing_order, :movie_id, :artist_id])
    |> assoc_constraint(:movie)
    |> common_validations()
  end

  @doc false
  def nested_changeset(changeset, attrs) do
    changeset
    |> cast(attrs, [:role, :character_name, :billing_order, :artist_id])
    |> validate_required([:role, :billing_order, :artist_id])
    |> common_validations()
  end

  defp common_validations(changeset) do
    changeset
    |> assoc_constraint(:artist)
    |> unique_constraint(:artist_id,
      name: :movie_credits_movie_id_artist_id_role_index,
      message: "already has this role in this movie"
    )
    |> validate_number(:billing_order, greater_than_or_equal_to: 0)
  end
end
