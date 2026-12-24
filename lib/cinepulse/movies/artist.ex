defmodule Cinepulse.Movies.Artist do
  use Ecto.Schema
  import Ecto.Changeset
  import Cinepulse.ChangesetHelper

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "artists" do
    field :name, :string
    field :slug, :string
    field :bio, :string
    field :avatar_url, :string
    field :birth_date, :date
    has_many :movie_credits, Cinepulse.Movies.MovieCredit
    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(artist, attrs) do
    artist
    |> cast(attrs, [:name, :slug, :bio, :avatar_url, :birth_date])
    |> normalize_fields(:name)
    |> maybe_generate_slug(:name)
    |> validate_required([:name, :slug])
    |> unique_constraint(:slug)
    |> validate_length(:name, min: 3, max: 100)
    |> validate_length(:slug, min: 2, max: 120)
    |> validate_format(:slug, ~r/^[a-z0-9]+(?:-[a-z0-9]+)*$/,
      message: "Allowed Lower Case, Number, and dash (-)"
    )
    |> validate_birth_date(:birth_date)
    |> validate_url(:avatar_url)
  end
end
