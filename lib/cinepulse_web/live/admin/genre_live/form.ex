defmodule CinepulseWeb.Admin.GenreLive.Form do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies
  alias Cinepulse.Movies.Genre

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage genre records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="genre-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:name]} type="text" label="Name" />
        <.input field={@form[:slug]} type="text" label="Slug" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Genre</.button>
          <.button navigate={return_path(@return_to, @genre)}>Cancel</.button>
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
    genre = Movies.get_genre!(id)

    socket
    |> assign(:page_title, "Edit Genre")
    |> assign(:genre, genre)
    |> assign(:slug_edited?, true)
    |> assign(:form, to_form(Movies.change_genre(genre)))
  end

  defp apply_action(socket, :new, _params) do
    genre = %Genre{}

    socket
    |> assign(:page_title, "New Genre")
    |> assign(:genre, genre)
    |> assign(:slug_edited?, false)
    |> assign(:form, to_form(Movies.change_genre(genre)))
  end

  @impl true
  def handle_event("validate", %{"genre" => genre_params} = params, socket) do
    slug_edited? = slug_edited?(params, genre_params, socket.assigns.slug_edited?)
    genre_params = maybe_autofil_slug(genre_params, socket.assigns.live_action, slug_edited?)
    changeset = Movies.change_genre(socket.assigns.genre, genre_params)

    {:noreply,
     socket
     |> assign(:slug_edited?, slug_edited?)
     |> assign(form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"genre" => genre_params}, socket) do
    save_genre(socket, socket.assigns.live_action, genre_params)
  end

  defp save_genre(socket, :edit, genre_params) do
    case Movies.update_genre(socket.assigns.genre, genre_params) do
      {:ok, genre} ->
        {:noreply,
         socket
         |> put_flash(:info, "Genre updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, genre))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_genre(socket, :new, genre_params) do
    case Movies.create_genre(genre_params) do
      {:ok, genre} ->
        {:noreply,
         socket
         |> put_flash(:info, "Genre created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, genre))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _genre), do: ~p"/admin/genres"
  defp return_path("show", genre), do: ~p"/admin/genres/#{genre}"

  defp slug_edited?(%{"_target" => ["genre", "slug"]}, %{"slug" => slug}, _current),
    do: slug != ""

  defp slug_edited?(_params, _genre_params, current), do: current

  defp maybe_autofil_slug(genre_params, :new, false) do
    Map.put(genre_params, "slug", Cinepulse.ChangesetHelper.slugify(genre_params["name"] || ""))
  end

  defp maybe_autofil_slug(genre_params, _live_action, _slug_edited?), do: genre_params
end
