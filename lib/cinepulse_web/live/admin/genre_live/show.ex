defmodule CinepulseWeb.Admin.GenreLive.Show do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Genre {@genre.id}
        <:subtitle>This is a genre record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/admin/genres"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/admin/genres/#{@genre}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit genre
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@genre.name}</:item>
        <:item title="Slug">{@genre.slug}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Genre")
     |> assign(:genre, Movies.get_genre!(id))}
  end
end
