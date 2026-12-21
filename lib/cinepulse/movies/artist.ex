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
    |> normalize_fields()
    |> maybe_generate_slug()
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

  defp validate_url(changeset, field) do
    validate_change(changeset, field, fn _, value ->
      case String.trim(value) do
        "" ->
          []

        trimmed_value ->
          validate_url_fix(trimmed_value, field)
      end
    end)
  end

  defp validate_url_fix(trimmed_value, field) do
    case URI.new(trimmed_value) do
      {:ok, %URI{scheme: scheme, host: host}}
      when scheme in ["http", "https"] and is_binary(host) and host != "" ->
        # Opsional: pastikan host punya titik (misal: "example.com", bukan "localhost")
        if String.contains?(host, ".") do
          []
        else
          [{field, "domain URL not valid"}]
        end

      {:ok, %URI{scheme: scheme}} when scheme not in ["http", "https"] ->
        [{field, "URL should start with http:// or https://"}]

      _ ->
        [{field, "format URL not valid"}]
    end
  end

  defp validate_birth_date(changeset, field) do
    validate_change(changeset, field, fn _, %Date{} = birth_date ->
      today = Date.utc_today()
      min_date = ~D[1850-01-01]

      cond do
        Date.after?(birth_date, today) ->
          [{field, "Birth date should not form the future"}]

        Date.before?(birth_date, min_date) ->
          [{field, "Birth date should not less than 1850-01-01"}]

        true ->
          []
      end
    end)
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
