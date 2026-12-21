defmodule CinepulseWeb.Admin.MovieLive.Index do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  import CinepulseWeb.MovieComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Listing Movies
        <:actions>
          <.button variant="primary" navigate={~p"/admin/movies/new"}>
            <.icon name="hero-plus" /> New Movie
          </.button>
        </:actions>
      </.header>

      <.table
        id="movies"
        rows={@streams.movies}
        row_click={fn {_id, movie} -> JS.navigate(~p"/admin/movies/#{movie}") end}
      >
        <:col :let={{_id, movie}} label="Title">{movie.title}</:col>
        <:col :let={{_id, movie}} label="Slug">{movie.slug}</:col>
        <:col :let={{_id, movie}} label="Genres">
          <.genre_badge genres={movie.genres} limit={3} />
        </:col>

        <:col :let={{_id, movie}} label="Synopsis">
          <div class="max-w-xs truncate" title={movie.synopsis}>
            {movie.synopsis}
          </div>
        </:col>
        <:col :let={{_id, movie}} label="Release year">{movie.release_year}</:col>
        <:col :let={{_id, movie}} label="Duration minutes">{movie.duration_minutes}</:col>
        <:col :let={{_id, movie}} label="Poster url">{movie.poster_url}</:col>
        <:col :let={{_id, movie}} label="Cover">{movie.cover}</:col>
        <:action :let={{_id, movie}}>
          <div class="sr-only">
            <.link navigate={~p"/admin/movies/#{movie}"}>Show</.link>
          </div>
          <.link navigate={~p"/admin/movies/#{movie}/edit"}>Edit</.link>
        </:action>
        <:action :let={{id, movie}}>
          <.link
            phx-click={JS.push("delete", value: %{id: movie.id}) |> hide("##{id}")}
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
     |> assign(:page_title, "Listing Movies")
     |> stream(:movies, list_movies())}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    movie = Movies.get_movie!(id)
    {:ok, _} = Movies.delete_movie(movie)

    {:noreply, stream_delete(socket, :movies, movie)}
  end

  defp list_movies do
    Movies.list_movies()
  end
end
