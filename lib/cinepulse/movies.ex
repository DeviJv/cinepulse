defmodule Cinepulse.Movies do
  @moduledoc """
  The Movies context.
  """

  import Ecto.Query, warn: false
  alias Cinepulse.Movies.MovieCredit
  alias Cinepulse.Repo

  alias Cinepulse.Movies.Genre

  @doc """
  Returns the list of genres.

  ## Examples

      iex> list_genres()
      [%Genre{}, ...]

  """
  def list_genres do
    Repo.all(Genre)
  end

  @doc """
  Gets a single genre.

  Raises `Ecto.NoResultsError` if the Genre does not exist.

  ## Examples

      iex> get_genre!(123)
      %Genre{}

      iex> get_genre!(456)
      ** (Ecto.NoResultsError)

  """
  def get_genre!(id), do: Repo.get!(Genre, id)

  @doc """
  Creates a genre.

  ## Examples

      iex> create_genre(%{field: value})
      {:ok, %Genre{}}

      iex> create_genre(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_genre(attrs) do
    %Genre{}
    |> Genre.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a genre.

  ## Examples

      iex> update_genre(genre, %{field: new_value})
      {:ok, %Genre{}}

      iex> update_genre(genre, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_genre(%Genre{} = genre, attrs) do
    genre
    |> Genre.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a genre.

  ## Examples

      iex> delete_genre(genre)
      {:ok, %Genre{}}

      iex> delete_genre(genre)
      {:error, %Ecto.Changeset{}}

  """
  def delete_genre(%Genre{} = genre) do
    Repo.delete(genre)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking genre changes.

  ## Examples

      iex> change_genre(genre)
      %Ecto.Changeset{data: %Genre{}}

  """
  def change_genre(%Genre{} = genre, attrs \\ %{}) do
    Genre.changeset(genre, attrs)
  end

  alias Cinepulse.Movies.Movie

  @doc """
  Returns the list of movies.

  ## Examples

      iex> list_movies()
      [%Movie{}, ...]

  """
  def list_movies do
    Movie
    |> Repo.all()
    |> Repo.preload(:genres)
  end

  @doc """
  Gets a single movie.

  Raises `Ecto.NoResultsError` if the Movie does not exist.

  ## Examples

      iex> get_movie!(123)
      %Movie{}

      iex> get_movie!(456)
      ** (Ecto.NoResultsError)

  """
  def get_movie!(id),
    do:
      Movie
      |> Repo.get!(id)
      |> Repo.preload([
        :genres,
        movie_credits:
          from(mc in MovieCredit, order_by: [asc: mc.billing_order], preload: [:artist])
      ])

  @doc """
  Creates a movie.

  ## Examples

      iex> create_movie(%{field: value})
      {:ok, %Movie{}}

      iex> create_movie(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_movie(attrs) do
    genres = genres_from_attrs(attrs)

    %Movie{}
    |> Movie.changeset(attrs, genres)
    |> Repo.insert()
  end

  @doc """
  Updates a movie.

  ## Examples

      iex> update_movie(movie, %{field: new_value})
      {:ok, %Movie{}}

      iex> update_movie(movie, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_movie(%Movie{} = movie, attrs) do
    genres = genres_from_attrs(attrs)

    movie
    |> Movie.changeset(attrs, genres)
    |> Repo.update()
  end

  @doc """
  Deletes a movie.

  ## Examples

      iex> delete_movie(movie)
      {:ok, %Movie{}}

      iex> delete_movie(movie)
      {:error, %Ecto.Changeset{}}

  """
  def delete_movie(%Movie{} = movie) do
    Repo.delete(movie)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking movie changes.

  ## Examples

      iex> change_movie(movie)
      %Ecto.Changeset{data: %Movie{}}

  """
  def change_movie(%Movie{} = movie, attrs \\ %{}) do
    Movie.changeset(movie, attrs)
  end

  def get_genre_options do
    query =
      from c in Genre,
        order_by: [desc: :name],
        select: {c.name, c.id}

    Repo.all(query)
  end

  def list_genres_by_ids(ids) when is_list(ids) do
    case Enum.reject(ids, &(&1 in ["", nil])) do
      [] -> []
      clean_ids -> from(g in Genre, where: g.id in ^clean_ids) |> Repo.all()
    end
  end

  def list_genres_by_ids(_), do: []

  defp genres_from_attrs(attrs) do
    case Map.get(attrs, "genre_ids") || Map.get(attrs, :genre_ids) do
      nil -> nil
      ids -> list_genres_by_ids(ids)
    end
  end

  alias Cinepulse.Movies.Artist

  @doc """
  Returns the list of artists.

  ## Examples

      iex> list_artists()
      [%Artist{}, ...]

  """
  def list_artists do
    Repo.all(Artist)
  end

  @doc """
  Gets a single artist.

  Raises `Ecto.NoResultsError` if the Artist does not exist.

  ## Examples

      iex> get_artist!(123)
      %Artist{}

      iex> get_artist!(456)
      ** (Ecto.NoResultsError)

  """
  def get_artist!(id), do: Repo.get!(Artist, id)

  @doc """
  Creates a artist.

  ## Examples

      iex> create_artist(%{field: value})
      {:ok, %Artist{}}

      iex> create_artist(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_artist(attrs) do
    %Artist{}
    |> Artist.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a artist.

  ## Examples

      iex> update_artist(artist, %{field: new_value})
      {:ok, %Artist{}}

      iex> update_artist(artist, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_artist(%Artist{} = artist, attrs) do
    artist
    |> Artist.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a artist.

  ## Examples

      iex> delete_artist(artist)
      {:ok, %Artist{}}

      iex> delete_artist(artist)
      {:error, %Ecto.Changeset{}}

  """
  def delete_artist(%Artist{} = artist) do
    Repo.delete(artist)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking artist changes.

  ## Examples

      iex> change_artist(artist)
      %Ecto.Changeset{data: %Artist{}}

  """
  def change_artist(%Artist{} = artist, attrs \\ %{}) do
    Artist.changeset(artist, attrs)
  end

  alias Cinepulse.Movies.MovieCredit

  @doc """
  Returns the list of movie_credits.

  ## Examples

      iex> list_movie_credits()
      [%MovieCredit{}, ...]

  """
  def list_movie_credits(movie_id) do
    MovieCredit
    |> where([mc], mc.movie_id == ^movie_id)
    |> order_by(asc: :billing_order)
    |> Repo.all()
    |> Repo.preload([:artist])
  end

  def get_artist_options do
    query =
      from c in Artist,
        order_by: [asc: :name],
        select: {c.name, c.id}

    Repo.all(query)
  end

  @doc """
  Gets a single movie_credit.

  Raises `Ecto.NoResultsError` if the Movie credit does not exist.

  ## Examples

      iex> get_movie_credit!(123)
      %MovieCredit{}

      iex> get_movie_credit!(456)
      ** (Ecto.NoResultsError)

  """
  def get_movie_credit!(id), do: Repo.get!(MovieCredit, id)

  @doc """
  Creates a movie_credit.

  ## Examples

      iex> create_movie_credit(%{field: value})
      {:ok, %MovieCredit{}}

      iex> create_movie_credit(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_movie_credit(attrs) do
    %MovieCredit{}
    |> MovieCredit.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a movie_credit.

  ## Examples

      iex> update_movie_credit(movie_credit, %{field: new_value})
      {:ok, %MovieCredit{}}

      iex> update_movie_credit(movie_credit, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_movie_credit(%MovieCredit{} = movie_credit, attrs) do
    movie_credit
    |> MovieCredit.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a movie_credit.

  ## Examples

      iex> delete_movie_credit(movie_credit)
      {:ok, %MovieCredit{}}

      iex> delete_movie_credit(movie_credit)
      {:error, %Ecto.Changeset{}}

  """
  def delete_movie_credit(%MovieCredit{} = movie_credit) do
    Repo.delete(movie_credit)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking movie_credit changes.

  ## Examples

      iex> change_movie_credit(movie_credit)
      %Ecto.Changeset{data: %MovieCredit{}}

  """
  def change_movie_credit(%MovieCredit{} = movie_credit, attrs \\ %{}) do
    MovieCredit.changeset(movie_credit, attrs)
  end
end
