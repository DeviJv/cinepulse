defmodule CinepulseWeb.Admin.ArtistLive.Show do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Artist {@artist.id}
        <:subtitle>This is a artist record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/admin/artists"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/admin/artists/#{@artist}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit artist
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Name">{@artist.name}</:item>
        <:item title="Slug">{@artist.slug}</:item>
        <:item title="Bio">{@artist.bio}</:item>
        <:item title="Avatar url">{@artist.avatar_url}</:item>
        <:item title="Birth date">{@artist.birth_date}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Artist")
     |> assign(:artist, Movies.get_artist!(id))}
  end
end
