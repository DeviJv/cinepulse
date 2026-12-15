defmodule CinepulseWeb.Admin.GenreLive.Index do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Genres
        <:actions>
          <.button variant="primary" navigate={~p"/admin/genres/new"}>
            <.icon name="hero-plus" /> New Genre
          </.button>
        </:actions>
      </.header>

      <.table
        id="genres"
        rows={@streams.genres}
        row_click={fn {_id, genre} -> JS.navigate(~p"/admin/genres/#{genre}") end}
      >
        <:col :let={{_id, genre}} label="Name">{genre.name}</:col>
        <:col :let={{_id, genre}} label="Slug">{genre.slug}</:col>
        <:action :let={{_id, genre}}>
          <div class="sr-only">
            <.link navigate={~p"/admin/genres/#{genre}"}>Show</.link>
          </div>
          <.link navigate={~p"/admin/genres/#{genre}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, genre}}>
          <.link
            phx-click={JS.push("delete", value: %{id: genre.id}) |> hide("##{id}")}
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
     |> assign(:page_title, "Listing Genres")
     |> stream(:genres, list_genres())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    genre = Movies.get_genre!(id)
    {:ok, _} = Movies.delete_genre(genre)

    {:noreply, stream_delete(socket, :genres, genre)}
  end

  defp list_genres do
    Movies.list_genres()
  end
end
