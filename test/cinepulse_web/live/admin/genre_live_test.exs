defmodule CinepulseWeb.Admin.GenreLiveTest do
  use CinepulseWeb.ConnCase

  import Phoenix.LiveViewTest
  import Cinepulse.MoviesFixtures

  setup :register_and_log_in_user

  @create_attrs %{name: "some name", slug: "some-slug"}
  @update_attrs %{name: "some updated name", slug: "some-updated-slug"}
  @invalid_attrs %{name: nil, slug: nil}
  defp create_genre(_) do
    genre = genre_fixture()

    %{genre: genre}
  end

  describe "Index" do
    setup [:create_genre]

    test "lists all genres", %{conn: conn, genre: genre} do
      {:ok, _index_live, html} = live(conn, ~p"/admin/genres")

      assert html =~ "Listing Genres"
      assert html =~ genre.name
    end

    test "saves new genre", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/genres")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Genre")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/genres/new")

      assert render(form_live) =~ "New Genre"

      assert form_live
             |> form("#genre-form", genre: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#genre-form", genre: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/genres")

      html = render(index_live)
      assert html =~ "Genre created successfully"
      assert html =~ "some name"
    end

    test "updates genre in listing", %{conn: conn, genre: genre} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/genres")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#genres-#{genre.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/genres/#{genre}/edit")

      assert render(form_live) =~ "Edit Genre"

      assert form_live
             |> form("#genre-form", genre: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#genre-form", genre: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/genres")

      html = render(index_live)
      assert html =~ "Genre updated successfully"
      assert html =~ "some updated name"
    end

    test "deletes genre in listing", %{conn: conn, genre: genre} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/genres")

      assert index_live |> element("#genres-#{genre.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#genres-#{genre.id}")
    end
  end

  describe "Show" do
    setup [:create_genre]

    test "displays genre", %{conn: conn, genre: genre} do
      {:ok, _show_live, html} = live(conn, ~p"/admin/genres/#{genre}")

      assert html =~ "Show Genre"
      assert html =~ genre.name
    end

    test "updates genre and returns to show", %{conn: conn, genre: genre} do
      {:ok, show_live, _html} = live(conn, ~p"/admin/genres/#{genre}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/genres/#{genre}/edit?return_to=show")

      assert render(form_live) =~ "Edit Genre"

      assert form_live
             |> form("#genre-form", genre: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#genre-form", genre: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/genres/#{genre}")

      html = render(show_live)
      assert html =~ "Genre updated successfully"
      assert html =~ "some updated name"
    end

    test "auto-generate slug on new unless manually edited", %{conn: conn} do
      {:ok, form_live, _html} = live(conn, ~p"/admin/genres/new")

      form_live
      |> form("#genre-form", genre: %{name: "Sci-Fi!", slug: ""})
      |> render_change(%{"_target" => ["genre", "name"]})

      assert has_element?(form_live, ~s(input[name="genre[slug]"][value="sci-fi"]))

      form_live
      |> form("#genre-form", genre: %{name: "Sci-Fi!", slug: "custom-slug"})
      |> render_change(%{"_target" => ["genre", "slug"]})

      form_live
      |> form("#genre-form", genre: %{name: "Comedy", slug: "custom-slug"})
      |> render_change(%{"_target" => ["genre", "name"]})

      assert has_element?(form_live, ~s(input[name="genre[slug]"][value="custom-slug"]))
    end
  end
end
