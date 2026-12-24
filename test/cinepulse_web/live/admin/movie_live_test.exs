defmodule CinepulseWeb.Admin.MovieLiveTest do
  use CinepulseWeb.ConnCase

  import Phoenix.LiveViewTest
  import Cinepulse.MoviesFixtures

  setup :register_and_log_in_user

  @create_attrs %{
    title: "some title",
    cover: "some cover",
    slug: "some-slug",
    synopsis: "some synopsis",
    release_year: 2024,
    duration_minutes: 42,
    poster_url: "some poster_url"
  }
  @update_attrs %{
    title: "some updated title",
    cover: "some updated cover",
    slug: "some-updated-slug",
    synopsis: "some updated synopsis",
    release_year: 2025,
    duration_minutes: 43,
    poster_url: "some updated poster_url"
  }
  @invalid_attrs %{
    title: nil,
    cover: nil,
    slug: nil,
    synopsis: nil,
    release_year: nil,
    duration_minutes: nil,
    poster_url: nil
  }
  defp create_movie(_) do
    movie = movie_fixture()

    %{movie: movie}
  end

  describe "Index" do
    setup [:create_movie]

    test "lists all movies", %{conn: conn, movie: movie} do
      {:ok, _index_live, html} = live(conn, ~p"/admin/movies")

      assert html =~ "Listing Movies"
      assert html =~ movie.title
    end

    test "saves new movie", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/movies")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Movie")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/movies/new")

      assert render(form_live) =~ "New Movie"

      assert form_live
             |> form("#movie-form", movie: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#movie-form", movie: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies")

      html = render(index_live)
      assert html =~ "Movie created successfully"
      assert html =~ "some title"
    end

    test "updates movie in listing", %{conn: conn, movie: movie} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/movies")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#movies-#{movie.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/movies/#{movie}/edit")

      assert render(form_live) =~ "Edit Movie"

      assert form_live
             |> form("#movie-form", movie: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#movie-form", movie: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies")

      html = render(index_live)
      assert html =~ "Movie updated successfully"
      assert html =~ "some updated title"
    end

    test "deletes movie in listing", %{conn: conn, movie: movie} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/movies")

      assert index_live |> element("#movies-#{movie.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#movies-#{movie.id}")
    end

    test "saves new movie with multiple genres and collapses extra badges", %{conn: conn} do
      genres =
        for i <- 1..4 do
          genre_fixture(%{name: "Genre #{i}", slug: "genre-#{i}"})
        end

      {:ok, form_live, _html} = live(conn, ~p"/admin/movies/new")

      assert {:ok, index_live, _html} =
               form_live
               |> form("#movie-form",
                 movie: Map.put(@create_attrs, :genre_ids, Enum.map(genres, & &1.id))
               )
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies")

      html = render(index_live)
      assert html =~ "Movie created successfully"
      assert html =~ "+1"
    end

    test "saves new movie with bulk movie credits", %{conn: conn} do
      director = artist_fixture(%{name: "Denis Villeneuve", slug: "denis-villeneuve"})
      actor = artist_fixture(%{name: "Zendaya", slug: "zendaya"})

      {:ok, form_live, _html} = live(conn, ~p"/admin/movies/new")

      form_live
      |> render_change("validate", %{"movie" => %{"credits_sort" => ["new"]}})

      form_live
      |> render_change("validate", %{"movie" => %{"credits_sort" => ["0", "new"]}})

      attrs =
        @create_attrs
        |> Map.put(:movie_credits, %{
          "0" => %{
            "artist_id" => director.id,
            "role" => "director",
            "billing_order" => "0"
          },
          "1" => %{
            "artist_id" => actor.id,
            "role" => "actor",
            "character_name" => "Chani",
            "billing_order" => "1"
          }
        })

      assert {:ok, index_live, _html} =
               form_live
               |> form("#movie-form", movie: attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies")

      assert render(index_live) =~ "Movie created successfully"

      movie = Cinepulse.Movies.list_movies() |> Enum.find(&(&1.slug == "some-slug"))
      {:ok, _show_live, show_html} = live(conn, ~p"/admin/movies/#{movie}")
      assert show_html =~ "Denis Villeneuve"
      assert show_html =~ "Zendaya"
      assert show_html =~ "Chani"
    end
  end

  describe "Show" do
    setup [:create_movie]

    test "displays movie", %{conn: conn, movie: movie} do
      {:ok, _show_live, html} = live(conn, ~p"/admin/movies/#{movie}")

      assert html =~ "Show Movie"
      assert html =~ movie.title
    end

    test "updates movie and returns to show", %{conn: conn, movie: movie} do
      {:ok, show_live, _html} = live(conn, ~p"/admin/movies/#{movie}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/movies/#{movie}/edit?return_to=show")

      assert render(form_live) =~ "Edit Movie"

      assert form_live
             |> form("#movie-form", movie: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#movie-form", movie: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies/#{movie}")

      html = render(show_live)
      assert html =~ "Movie updated successfully"
      assert html =~ "some updated title"
    end

    test "updates movie genres and displays all badges on show", %{conn: conn, movie: movie} do
      genres =
        for i <- 1..4 do
          genre_fixture(%{name: "ShowGenre #{i}", slug: "show-genre-#{i}"})
        end

      {:ok, form_live, _html} = live(conn, ~p"/admin/movies/#{movie}/edit?return_to=show")

      assert {:ok, show_live, _html} =
               form_live
               |> form("#movie-form",
                 movie: Map.put(@update_attrs, :genre_ids, Enum.map(genres, & &1.id))
               )
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/movies/#{movie}")

      html = render(show_live)
      assert html =~ "Movie updated successfully"

      for genre <- genres do
        assert html =~ genre.name
      end

      refute html =~ "+1"
    end

    test "adds and removes movie credit on show", %{conn: conn, movie: movie} do
      artist = artist_fixture(%{name: "Cillian Murphy", slug: "cillian-murphy"})
      {:ok, show_live, _html} = live(conn, ~p"/admin/movies/#{movie}")

      html =
        show_live
        |> form("#movie-credit-form",
          movie_credit: %{
            artist_id: artist.id,
            role: :actor,
            character_name: "J. Robert Oppenheimer",
            billing_order: 1
          }
        )
        |> render_submit()

      assert html =~ "Credit added successfully"
      assert html =~ "Cillian Murphy"
      assert html =~ "J. Robert Oppenheimer"

      html =
        show_live
        |> element("#movie-credits button", "Remove")
        |> render_click()

      assert html =~ "Credit Removed!"
      refute html =~ "J. Robert Oppenheimer"
    end
  end
end
