defmodule CinepulseWeb.Admin.ArtistLive.Form do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies
  alias Cinepulse.Movies.Artist

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage artist records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="artist-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:slug]} type="text" label="Slug" />
        <.input field={@form[:bio]} type="textarea" label="Bio" />
        <.input field={@form[:avatar_url]} type="text" label="Avatar url" />
        <.input
          field={@form[:birth_date]}
          type="date"
          label="Birth date"
          min="1850-01-01"
          max={Date.utc_today()}
        />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Artist</.button>
          <.button navigate={return_path(@return_to, @artist)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    artist = Movies.get_artist!(id)

    socket
    |> assign(:page_title, "Edit Artist")
    |> assign(:artist, artist)
    |> assign(:slug_edited?, true)
    |> assign(:form, to_form(Movies.change_artist(artist)))
  end

  defp apply_action(socket, :new, _params) do
    artist = %Artist{}

    socket
    |> assign(:page_title, "New Artist")
    |> assign(:artist, artist)
    |> assign(:slug_edited?, false)
    |> assign(:form, to_form(Movies.change_artist(artist)))
  end

  @impl true
  def handle_event("validate", %{"artist" => artist_params} = params, socket) do
    slug_edited? = slug_edited?(params, artist_params, socket.assigns.slug_edited?)
    artist_params = maybe_autofil_slug(artist_params, socket.assigns.live_action, slug_edited?)
    changeset = Movies.change_artist(socket.assigns.artist, artist_params)

    {:noreply,
     socket
     |> assign(:slug_edited?, slug_edited?)
     |> assign(form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"artist" => artist_params}, socket) do
    save_artist(socket, socket.assigns.live_action, artist_params)
  end

  defp save_artist(socket, :edit, artist_params) do
    case Movies.update_artist(socket.assigns.artist, artist_params) do
      {:ok, artist} ->
        {:noreply,
         socket
         |> put_flash(:info, "Artist updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, artist))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_artist(socket, :new, artist_params) do
    case Movies.create_artist(artist_params) do
      {:ok, artist} ->
        {:noreply,
         socket
         |> put_flash(:info, "Artist created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, artist))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _artist), do: ~p"/admin/artists"
  defp return_path("show", artist), do: ~p"/admin/artists/#{artist}"

  defp slug_edited?(%{"_target" => ["artist", "slug"]}, %{"slug" => slug}, _current),
    do: slug != ""

  defp slug_edited?(_params, _artist_params, current), do: current

  defp maybe_autofil_slug(artist_params, :new, false) do
    Map.put(artist_params, "slug", Cinepulse.ChangesetHelper.slugify(artist_params["name"] || ""))
  end

  defp maybe_autofil_slug(artist_params, _live_action, _slug_edited?), do: artist_params
end
