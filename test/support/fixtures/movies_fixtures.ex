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

  @doc """
  Generate a unique movie slug.
  """
  def unique_movie_slug, do: "some-slug-#{System.unique_integer([:positive])}"

  @doc """
  Generate a movie.
  """
  def movie_fixture(attrs \\ %{}) do
    {:ok, movie} =
      attrs
      |> Enum.into(%{
        cover: "some cover",
        duration_minutes: 42,
        poster_url: "some poster_url",
        release_year: 2024,
        slug: unique_movie_slug(),
        synopsis: "some synopsis",
        title: "some title"
      })
      |> Cinepulse.Movies.create_movie()

    Cinepulse.Repo.preload(movie, :genres)
  end

  @doc """
  Generate a unique artist slug.
  """
  def unique_artist_slug, do: "some-slug#{System.unique_integer([:positive])}"

  @doc """
  Generate a artist.
  """
  def artist_fixture(attrs \\ %{}) do
    {:ok, artist} =
      attrs
      |> Enum.into(%{
        avatar_url:
          "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg",
        bio: "some bio",
        birth_date: ~D[2001-12-20],
        name: "some name",
        slug: unique_artist_slug()
      })
      |> Cinepulse.Movies.create_artist()

    artist
  end

  @doc """
  Generate a movie_credit.
  """
  def movie_credit_fixture(attrs \\ %{}) do
    {:ok, movie_credit} =
      attrs
      |> Enum.into(%{
        billing_order: 42,
        character_name: "some character_name",
        role: :director,
        movie_id: movie_fixture().id,
        artist_id: artist_fixture().id
      })
      |> Cinepulse.Movies.create_movie_credit()

    movie_credit
  end
end
