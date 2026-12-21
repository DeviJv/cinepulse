defmodule CinepulseWeb.Admin.MovieLive.Show do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  import CinepulseWeb.MovieComponents

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Movie {@movie.id}
        <:subtitle>This is a movie record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/admin/movies"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/admin/movies/#{@movie}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit movie
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Title">{@movie.title}</:item>
        <:item title="Slug">{@movie.slug}</:item>
        <:item title="Genres">
          <.genre_badge genres={@movie.genres} />
        </:item>
        <:item title="Synopsis">{@movie.synopsis}</:item>
        <:item title="Release year">{@movie.release_year}</:item>
        <:item title="Duration minutes">{@movie.duration_minutes}</:item>
        <:item title="Poster url">{@movie.poster_url}</:item>
        <:item title="Cover">{@movie.cover}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Movie")
     |> assign(:movie, Movies.get_movie!(id))}
  end
end
