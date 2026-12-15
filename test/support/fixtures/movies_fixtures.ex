defmodule Cinepulse.MoviesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Cinepulse.Movies` context.
  """

  @doc """
  Generate a unique genre name.
  """
  def unique_genre_name, do: "some name#{System.unique_integer([:positive])}"

  @doc """
  Generate a unique genre slug.
  """
  def unique_genre_slug, do: "some-slug#{System.unique_integer([:positive])}"

  @doc """
  Generate a genre.
  """
  def genre_fixture(attrs \\ %{}) do
    {:ok, genre} =
      attrs
      |> Enum.into(%{
        name: unique_genre_name(),
        slug: unique_genre_slug()
      })
      |> Cinepulse.Movies.create_genre()

    genre
  end
end
