defmodule Cinepulse.Movies.Artist do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "artists" do
    field :name, :string
    field :slug, :string
    field :bio, :string
    field :avatar_url, :string
    field :birth_date, :date

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(artist, attrs) do
    artist
    |> cast(attrs, [:name, :slug, :bio, :avatar_url, :birth_date])
    |> validate_required([:name, :slug, :bio, :avatar_url, :birth_date])
    |> unique_constraint(:slug)
  end
end
