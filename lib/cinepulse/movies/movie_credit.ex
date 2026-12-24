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
    |> assoc_constraint(:artist)
    |> unique_constraint([:movie_id, :artist_id, :role])
    |> validate_number(:billing_order, greater_than_or_equal_to: 0)
  end
end
