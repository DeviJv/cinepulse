defmodule CinepulseWeb.Admin.ArtistLive.Index do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Artists
        <:actions>
          <.button variant="primary" navigate={~p"/admin/artists/new"}>
            <.icon name="hero-plus" /> New Artist
          </.button>
        </:actions>
      </.header>

      <.table
        id="artists"
        rows={@streams.artists}
        row_click={fn {_id, artist} -> JS.navigate(~p"/admin/artists/#{artist}") end}
      >
        <:col :let={{_id, artist}} label="Name">{artist.name}</:col>
        <:col :let={{_id, artist}} label="Slug">{artist.slug}</:col>
        <:col :let={{_id, artist}} label="Bio">{artist.bio}</:col>
        <:col :let={{_id, artist}} label="Avatar url">{artist.avatar_url}</:col>
        <:col :let={{_id, artist}} label="Birth date">{artist.birth_date}</:col>
        <:action :let={{_id, artist}}>
          <div class="sr-only">
            <.link navigate={~p"/admin/artists/#{artist}"}>Show</.link>
          </div>
          <.link navigate={~p"/admin/artists/#{artist}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, artist}}>
          <.link
            phx-click={JS.push("delete", value: %{id: artist.id}) |> hide("##{id}")}
            data-confirm="Are you sure?"
          >
            Delete
          </.link>
        </:action>
      </.table>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Listing Artists")
     |> stream(:artists, list_artists())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    artist = Movies.get_artist!(id)
    {:ok, _} = Movies.delete_artist(artist)

    {:noreply, stream_delete(socket, :artists, artist)}
  end

  defp list_artists() do
    Movies.list_artists()
  end
end
