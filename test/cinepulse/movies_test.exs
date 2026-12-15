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
end
