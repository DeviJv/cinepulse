defmodule Cinepulse.ChangesetHelper do
  import Ecto.Changeset

  @moduledoc """
  Changeset Helper For General File
  """

  def validate_url(changeset, field) do
    validate_change(changeset, field, fn _, value ->
      case String.trim(value) do
        "" ->
          []

        trimmed_value ->
          validate_url_fix(trimmed_value, field)
      end
    end)
  end

  def validate_url_fix(trimmed_value, field) do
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

  def validate_birth_date(changeset, field) do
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

  def normalize_fields(changeset, field \\ :name) do
    changeset
    |> update_change(field, fn
      value when is_binary(value) -> String.trim(value)
      other -> other
    end)
    |> update_change(:slug, fn
      slug when is_binary(slug) ->
        slug |> String.trim() |> String.downcase()

      other ->
        other
    end)
  end

  def maybe_generate_slug(changeset, field \\ :name) do
    case {get_field(changeset, :slug), get_change(changeset, field)} do
      {slug, value} when slug in [nil, ""] and is_binary(value) ->
        generated =
          value
          |> slugify()

        put_change(changeset, :slug, generated)

      _ ->
        changeset
    end
  end

  def slugify(field) when is_binary(field) do
    field
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/u, "-")
    |> String.trim("-")
  end
end
