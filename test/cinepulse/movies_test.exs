defmodule Cinepulse.MoviesTest do
  use Cinepulse.DataCase

  alias Cinepulse.Movies

  describe "genres" do
    alias Cinepulse.Movies.Genre

    import Cinepulse.MoviesFixtures

    @invalid_attrs %{name: nil, slug: nil}

    test "list_genres/0 returns all genres" do
      genre = genre_fixture()
      assert Movies.list_genres() == [genre]
    end

    test "get_genre!/1 returns the genre with given id" do
      genre = genre_fixture()
      assert Movies.get_genre!(genre.id) == genre
    end

    test "create_genre/1 with valid data creates a genre" do
      valid_attrs = %{name: "some name", slug: "some-slug"}

      assert {:ok, %Genre{} = genre} = Movies.create_genre(valid_attrs)
      assert genre.name == "some name"
      assert genre.slug == "some-slug"
    end

    test "create_genre/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Movies.create_genre(@invalid_attrs)
    end

    test "update_genre/2 with valid data updates the genre" do
      genre = genre_fixture()
      update_attrs = %{name: "some updated name", slug: "some-updated-slug"}

      assert {:ok, %Genre{} = genre} = Movies.update_genre(genre, update_attrs)
      assert genre.name == "some updated name"
      assert genre.slug == "some-updated-slug"
    end

    test "update_genre/2 with invalid data returns error changeset" do
      genre = genre_fixture()
      assert {:error, %Ecto.Changeset{}} = Movies.update_genre(genre, @invalid_attrs)
      assert genre == Movies.get_genre!(genre.id)
    end

    test "delete_genre/1 deletes the genre" do
      genre = genre_fixture()
      assert {:ok, %Genre{}} = Movies.delete_genre(genre)
      assert_raise Ecto.NoResultsError, fn -> Movies.get_genre!(genre.id) end
    end

    test "change_genre/1 returns a genre changeset" do
      genre = genre_fixture()
      assert %Ecto.Changeset{} = Movies.change_genre(genre)
    end

    test "create_genre/1 with valid without slug data creates a genre " do
      create_attrs = %{name: "some name", slug: ""}

      assert {:ok, %Genre{} = genre} = Movies.create_genre(create_attrs)
      assert genre.name == "some name"
      assert genre.slug == "some-name"
    end

    test "create_genre/1 with valid name and invalid slug " do
      invalid_attrs = %{name: "some name", slug: "bad Slug!"}

      assert {:error, %Ecto.Changeset{} = changeset} = Movies.create_genre(invalid_attrs)
      assert %{slug: ["Allowed Lower Case, Number, and dash (-)"]} = errors_on(changeset)
    end

    test "update_genre/2 updating only name preserves existing slug" do
      genre = genre_fixture(%{name: "Action", slug: "action"})

      assert {:ok, %Genre{} = updated} = Movies.update_genre(genre, %{name: "Action Reboot"})
      assert updated.name == "Action Reboot"
      assert updated.slug == "action"
    end
  end

  describe "movies" do
    alias Cinepulse.Movies.Movie

    import Cinepulse.MoviesFixtures

    @invalid_attrs %{
      title: nil,
      cover: nil,
      slug: nil,
      synopsis: nil,
      release_year: nil,
      duration_minutes: nil,
      poster_url: nil
    }

    test "list_movies/0 returns all movies" do
      movie = movie_fixture()
      assert Movies.list_movies() == [movie]
    end

    test "get_movie!/1 returns the movie with given id" do
      movie = movie_fixture()
      assert Movies.get_movie!(movie.id) == Cinepulse.Repo.preload(movie, movie_credits: :artist)
    end

    test "create_movie/1 with valid data creates a movie" do
      valid_attrs = %{
        title: "some title",
        cover: "some cover",
        slug: "some-slug",
        synopsis: "some synopsis",
        release_year: 2024,
        duration_minutes: 42,
        poster_url: "some poster_url"
      }

      assert {:ok, %Movie{} = movie} = Movies.create_movie(valid_attrs)
      assert movie.title == "some title"
      assert movie.cover == "some cover"
      assert movie.slug == "some-slug"
      assert movie.synopsis == "some synopsis"
      assert movie.release_year == 2024
      assert movie.duration_minutes == 42
      assert movie.poster_url == "some poster_url"
    end

    test "create_movie/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Movies.create_movie(@invalid_attrs)
    end

    test "update_movie/2 with valid data updates the movie" do
      movie = movie_fixture()

      update_attrs = %{
        title: "some updated title",
        cover: "some updated cover",
        slug: "some-updated-slug",
        synopsis: "some updated synopsis",
        release_year: 2025,
        duration_minutes: 43,
        poster_url: "some updated poster_url"
      }

      assert {:ok, %Movie{} = movie} = Movies.update_movie(movie, update_attrs)
      assert movie.title == "some updated title"
      assert movie.cover == "some updated cover"
      assert movie.slug == "some-updated-slug"
      assert movie.synopsis == "some updated synopsis"
      assert movie.release_year == 2025
      assert movie.duration_minutes == 43
      assert movie.poster_url == "some updated poster_url"
    end

    test "update_movie/2 with invalid data returns error changeset" do
      movie = movie_fixture()
      assert {:error, %Ecto.Changeset{}} = Movies.update_movie(movie, @invalid_attrs)
      assert Cinepulse.Repo.preload(movie, movie_credits: :artist) == Movies.get_movie!(movie.id)
    end

    test "delete_movie/1 deletes the movie" do
      movie = movie_fixture()
      assert {:ok, %Movie{}} = Movies.delete_movie(movie)
      assert_raise Ecto.NoResultsError, fn -> Movies.get_movie!(movie.id) end
    end

    test "change_movie/1 returns a movie changeset" do
      movie = movie_fixture()
      assert %Ecto.Changeset{} = Movies.change_movie(movie)
    end

    test "create_movie/1 with genre_ids associates genres" do
      genres = for _ <- 1..3, do: genre_fixture()

      valid_attrs = %{
        title: "some title",
        cover: "some cover",
        slug: "some-movie-with-genres",
        synopsis: "some synopsis",
        release_year: 2024,
        duration_minutes: 120,
        poster_url: "some poster_url",
        genre_ids: Enum.map(genres, & &1.id)
      }

      assert {:ok, %Movie{} = movie} = Movies.create_movie(valid_attrs)

      assert Enum.sort_by(Movies.get_movie!(movie.id).genres, & &1.id) ==
               Enum.sort_by(genres, & &1.id)
    end

    test "update_movie/2 with genre_ids replaces and clears genres" do
      genres = for _ <- 1..3, do: genre_fixture()
      movie = movie_fixture()

      assert {:ok, %Movie{} = movie} =
               Movies.update_movie(movie, %{genre_ids: Enum.map(genres, & &1.id)})

      assert Enum.sort_by(Movies.get_movie!(movie.id).genres, & &1.id) ==
               Enum.sort_by(genres, & &1.id)

      subset = Enum.take(genres, 2)

      assert {:ok, %Movie{} = movie} =
               Movies.update_movie(movie, %{genre_ids: Enum.map(subset, & &1.id)})

      assert Enum.sort_by(Movies.get_movie!(movie.id).genres, & &1.id) ==
               Enum.sort_by(subset, & &1.id)

      assert {:ok, %Movie{}} = Movies.update_movie(movie, %{genre_ids: []})
      assert Movies.get_movie!(movie.id).genres == []
    end

    test "create_movie/1 and update_movie/2 with nested movie_credits" do
      director = artist_fixture(%{name: "Christopher Nolan", slug: "christopher-nolan"})
      actor = artist_fixture(%{name: "Cillian Murphy", slug: "cillian-murphy"})

      valid_attrs = %{
        title: "Oppenheimer",
        cover: "some cover",
        slug: "oppenheimer",
        synopsis: "Atomic bomb drama",
        release_year: 2023,
        duration_minutes: 180,
        poster_url: "https://example.com/oppenheimer.jpg",
        movie_credits: %{
          "0" => %{
            "artist_id" => director.id,
            "role" => "director",
            "billing_order" => "0"
          },
          "1" => %{
            "artist_id" => actor.id,
            "role" => "actor",
            "character_name" => "J. Robert Oppenheimer",
            "billing_order" => "1"
          }
        }
      }

      assert {:ok, %Movie{} = movie} = Movies.create_movie(valid_attrs)
      loaded = Movies.get_movie!(movie.id)
      assert length(loaded.movie_credits) == 2
      assert Enum.map(loaded.movie_credits, & &1.artist_id) == [director.id, actor.id]

      assert {:ok, %Movie{}} =
               Movies.update_movie(loaded, %{
                 "credits_drop" => ["0"],
                 "credits_sort" => ["1"],
                 "movie_credits" => %{
                   "1" => %{
                     "id" => Enum.at(loaded.movie_credits, 1).id,
                     "artist_id" => actor.id,
                     "role" => "actor",
                     "character_name" => "J. Robert Oppenheimer",
                     "billing_order" => "1"
                   }
                 }
               })

      reloaded = Movies.get_movie!(movie.id)
      assert length(reloaded.movie_credits) == 1
      assert hd(reloaded.movie_credits).artist_id == actor.id
    end
  end

  describe "artists" do
    alias Cinepulse.Movies.Artist

    import Cinepulse.MoviesFixtures

    @invalid_attrs %{name: nil, slug: nil, bio: nil, avatar_url: nil, birth_date: nil}

    test "list_artists/0 returns all artists" do
      artist = artist_fixture()
      assert Movies.list_artists() == [artist]
    end

    test "get_artist!/1 returns the artist with given id" do
      artist = artist_fixture()
      assert Movies.get_artist!(artist.id) == artist
    end

    test "create_artist/1 with valid data creates a artist" do
      valid_attrs = %{
        name: "some name",
        slug: "some-slug",
        bio: "some bio",
        avatar_url:
          "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg",
        birth_date: ~D[2001-12-20]
      }

      assert {:ok, %Artist{} = artist} = Movies.create_artist(valid_attrs)
      assert artist.name == "some name"
      assert artist.slug == "some-slug"
      assert artist.bio == "some bio"

      assert artist.avatar_url ==
               "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg"

      assert artist.birth_date == ~D[2001-12-20]
    end

    test "create_artist/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Movies.create_artist(@invalid_attrs)
    end

    test "update_artist/2 with valid data updates the artist" do
      artist = artist_fixture()

      update_attrs = %{
        name: "some updated name",
        slug: "some-updated-slug",
        bio: "some updated bio",
        avatar_url:
          "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg",
        birth_date: ~D[2001-12-21]
      }

      assert {:ok, %Artist{} = artist} = Movies.update_artist(artist, update_attrs)
      assert artist.name == "some updated name"
      assert artist.slug == "some-updated-slug"
      assert artist.bio == "some updated bio"

      assert artist.avatar_url ==
               "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg"

      assert artist.birth_date == ~D[2001-12-21]
    end

    test "update_artist/2 with invalid data returns error changeset" do
      artist = artist_fixture()
      assert {:error, %Ecto.Changeset{}} = Movies.update_artist(artist, @invalid_attrs)
      assert artist == Movies.get_artist!(artist.id)
    end

    test "delete_artist/1 deletes the artist" do
      artist = artist_fixture()
      assert {:ok, %Artist{}} = Movies.delete_artist(artist)
      assert_raise Ecto.NoResultsError, fn -> Movies.get_artist!(artist.id) end
    end

    test "change_artist/1 returns a artist changeset" do
      artist = artist_fixture()
      assert %Ecto.Changeset{} = Movies.change_artist(artist)
    end
  end

  describe "movie_credits" do
    alias Cinepulse.Movies.MovieCredit

    import Cinepulse.MoviesFixtures

    @invalid_attrs %{role: nil, character_name: nil, billing_order: nil}

    test "list_movie_credits/0 returns all movie_credits" do
      movie_credit = movie_credit_fixture()

      assert Movies.list_movie_credits(movie_credit.movie_id) == [
               Cinepulse.Repo.preload(movie_credit, :artist)
             ]
    end

    test "get_movie_credit!/1 returns the movie_credit with given id" do
      movie_credit = movie_credit_fixture()

      assert Movies.get_movie_credit!(movie_credit.id) == movie_credit
    end

    test "create_movie_credit/1 with valid data creates a movie_credit" do
      movie_id = movie_fixture().id
      artist_id = artist_fixture().id

      valid_attrs = %{
        role: :director,
        character_name: "some character_name",
        billing_order: 42,
        movie_id: movie_id,
        artist_id: artist_id
      }

      assert {:ok, %MovieCredit{} = movie_credit} = Movies.create_movie_credit(valid_attrs)
      assert movie_credit.role == :director
      assert movie_credit.character_name == "some character_name"
      assert movie_credit.billing_order == 42
      assert movie_credit.movie_id == movie_id
      assert movie_credit.artist_id == artist_id
    end

    test "create_movie_credit/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Movies.create_movie_credit(@invalid_attrs)
    end

    test "update_movie_credit/2 with valid data updates the movie_credit" do
      movie_credit = movie_credit_fixture()
      movie_id = movie_fixture().id
      artist_id = artist_fixture().id

      update_attrs = %{
        role: :writer,
        character_name: "some updated character_name",
        billing_order: 43,
        movie_id: movie_id,
        artist_id: artist_id
      }

      assert {:ok, %MovieCredit{} = movie_credit} =
               Movies.update_movie_credit(movie_credit, update_attrs)

      assert movie_credit.role == :writer
      assert movie_credit.character_name == "some updated character_name"
      assert movie_credit.billing_order == 43
      assert movie_credit.movie_id == movie_id
      assert movie_credit.artist_id == artist_id
    end

    test "update_movie_credit/2 with invalid data returns error changeset" do
      movie_credit = movie_credit_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Movies.update_movie_credit(movie_credit, @invalid_attrs)

      assert movie_credit == Movies.get_movie_credit!(movie_credit.id)
    end

    test "delete_movie_credit/1 deletes the movie_credit" do
      movie_credit = movie_credit_fixture()
      assert {:ok, %MovieCredit{}} = Movies.delete_movie_credit(movie_credit)
      assert_raise Ecto.NoResultsError, fn -> Movies.get_movie_credit!(movie_credit.id) end
    end

    test "change_movie_credit/1 returns a movie_credit changeset" do
      movie_credit = movie_credit_fixture()
      assert %Ecto.Changeset{} = Movies.change_movie_credit(movie_credit)
    end
  end
end
