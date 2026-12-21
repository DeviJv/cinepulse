defmodule CinepulseWeb.Admin.ArtistLiveTest do
  use CinepulseWeb.ConnCase

  import Phoenix.LiveViewTest
  import Cinepulse.MoviesFixtures

  setup :register_and_log_in_user

  @create_attrs %{
    name: "some name",
    slug: "some-slug",
    bio: "some bio",
    avatar_url:
      "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg",
    birth_date: "2001-12-20"
  }
  @update_attrs %{
    name: "some updated name",
    slug: "some-updated-slug",
    bio: "some updated bio",
    avatar_url:
      "https://c4.wallpaperflare.com/wallpaper/482/418/496/portrait-art-robert-downey-jr-wallpaper-preview.jpg",
    birth_date: "2001-09-11"
  }
  @invalid_attrs %{name: nil, slug: nil, bio: nil, avatar_url: nil, birth_date: nil}
  defp create_artist(_) do
    artist = artist_fixture()

    %{artist: artist}
  end

  describe "Index" do
    setup [:create_artist]

    test "lists all artists", %{conn: conn, artist: artist} do
      {:ok, _index_live, html} = live(conn, ~p"/admin/artists")

      assert html =~ "Listing Artists"
      assert html =~ artist.name
    end

    test "saves new artist", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/artists")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Artist")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/artists/new")

      assert render(form_live) =~ "New Artist"

      assert form_live
             |> form("#artist-form", artist: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#artist-form", artist: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/artists")

      html = render(index_live)
      assert html =~ "Artist created successfully"
      assert html =~ "some name"
    end

    test "updates artist in listing", %{conn: conn, artist: artist} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/artists")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#artists-#{artist.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/artists/#{artist}/edit")

      assert render(form_live) =~ "Edit Artist"

      assert form_live
             |> form("#artist-form", artist: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#artist-form", artist: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/artists")

      html = render(index_live)
      assert html =~ "Artist updated successfully"
      assert html =~ "some updated name"
    end

    test "deletes artist in listing", %{conn: conn, artist: artist} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/artists")

      assert index_live |> element("#artists-#{artist.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#artists-#{artist.id}")
    end
  end

  describe "Show" do
    setup [:create_artist]

    test "displays artist", %{conn: conn, artist: artist} do
      {:ok, _show_live, html} = live(conn, ~p"/admin/artists/#{artist}")

      assert html =~ "Show Artist"
      assert html =~ artist.name
    end

    test "updates artist and returns to show", %{conn: conn, artist: artist} do
      {:ok, show_live, _html} = live(conn, ~p"/admin/artists/#{artist}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/artists/#{artist}/edit?return_to=show")

      assert render(form_live) =~ "Edit Artist"

      assert form_live
             |> form("#artist-form", artist: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#artist-form", artist: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/artists/#{artist}")

      html = render(show_live)
      assert html =~ "Artist updated successfully"
      assert html =~ "some updated name"
    end
  end
end
