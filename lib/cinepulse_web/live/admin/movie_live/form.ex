defmodule CinepulseWeb.Admin.MovieLive.Form do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies
  alias Cinepulse.Movies.Movie

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage movie records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="movie-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:title]} type="text" label="Title" />
        <.input field={@form[:slug]} type="text" label="Slug" />
        <.input field={@form[:synopsis]} type="textarea" label="Synopsis" />
        <.input field={@form[:release_year]} type="number" label="Release year" />
        <.input field={@form[:duration_minutes]} type="number" label="Duration minutes" />
        <.input field={@form[:poster_url]} type="text" label="Poster url" />
        <.input field={@form[:cover]} type="text" label="Cover" />
        <div class="space-y-2 mb-4">
          <span class="label text-sm font-semibold">Genres</span>
          <input type="hidden" name="movie[genre_ids][]" value="" />
          <div class="grid grid-cols-2 sm:grid-cols-3 gap-2">
            <label
              :for={{name, id} <- @genre_options}
              class="flex items-center gap-2 rounded-lg border border-base-300 px-3 py-2 cursor-pointer hover:bg-base-200 transition"
            >
              <input
                type="checkbox"
                name="movie[genre_ids][]"
                value={id}
                checked={id in @selected_genre_ids}
                class="checkbox checkbox-sm"
              />
              <span class="text-sm">{name}</span>
            </label>
          </div>
        </div>
        <div class="space-y-3 mb-6">
          <div class="flex items-center justify-between">
            <span class="label text-sm font-semibold">Cast &amp; Crew</span>
            <label class="btn btn-sm btn-outline cursor-pointer">
              <input type="checkbox" name="movie[credits_sort][]" value="new" class="hidden" />
              <.icon name="hero-plus" class="size-4" /> Add Cast / Crew
            </label>
          </div>

          <input type="hidden" name="movie[credits_drop][]" value="" />

          <div class="space-y-3">
            <.inputs_for :let={fc} field={@form[:movie_credits]}>
              <div class="grid grid-cols-1 md:grid-cols-12 gap-3 items-end rounded-xl border border-base-300 bg-base-200/40 p-4">
                <input type="hidden" name="movie[credits_sort][]" value={fc.index} />

                <div class="md:col-span-4">
                  <.input
                    field={fc[:artist_id]}
                    type="select"
                    label="Artist"
                    options={@artist_options}
                    prompt="Select artist..."
                  />
                </div>

                <div class="md:col-span-2">
                  <.input
                    field={fc[:role]}
                    type="select"
                    label="Role"
                    options={@role_options}
                  />
                </div>

                <div class="md:col-span-3">
                  <.input
                    field={fc[:character_name]}
                    type="text"
                    label="Character name"
                    placeholder="Optional for crew"
                  />
                </div>

                <div class="md:col-span-3 flex gap-2 items-end">
                  <div class="flex-1 min-w-16">
                    <.input field={fc[:billing_order]} type="number" label="Order" />
                  </div>
                  <label class="mb-2 btn btn-sm btn-ghost text-error cursor-pointer">
                    <input
                      type="checkbox"
                      name="movie[credits_drop][]"
                      value={fc.index}
                      class="hidden"
                    /> Remove
                  </label>
                </div>
              </div>
            </.inputs_for>
          </div>
        </div>
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Movie</.button>
          <.button navigate={return_path(@return_to, @movie)}>Cancel</.button>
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
     |> assign(:artist_options, Movies.get_artist_options())
     |> assign(:role_options, [
       {"Actor", :actor},
       {"Director", :director},
       {"Writer", :writer}
     ])
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    movie = Movies.get_movie!(id)

    socket
    |> assign(:page_title, "Edit Movie")
    |> assign(:movie, movie)
    |> assign(:genre_options, Movies.get_genre_options())
    |> assign(:selected_genre_ids, Enum.map(movie.genres, & &1.id))
    |> assign(:slug_edited?, true)
    |> assign(:form, to_form(Movies.change_movie(movie)))
  end

  defp apply_action(socket, :new, _params) do
    movie = %Movie{genres: [], movie_credits: []}

    socket
    |> assign(:page_title, "New Movie")
    |> assign(:movie, movie)
    |> assign(:genre_options, Movies.get_genre_options())
    |> assign(:selected_genre_ids, [])
    |> assign(:slug_edited?, false)
    |> assign(:form, to_form(Movies.change_movie(movie)))
  end

  @impl true
  def handle_event("validate", %{"movie" => movie_params} = params, socket) do
    slug_edited? = slug_edited?(params, movie_params, socket.assigns.slug_edited?)
    movie_params = maybe_autofil_slug(movie_params, socket.assigns.live_action, slug_edited?)
    changeset = Movies.change_movie(socket.assigns.movie, movie_params)

    socket =
      socket
      |> assign(
        :selected_genre_ids,
        Enum.reject(Map.get(movie_params, "genre_ids", []), &(&1 == ""))
      )
      |> assign(:slug_edited?, slug_edited?)
      |> assign(form: to_form(changeset, action: :validate))

    {:noreply, socket}
  end

  def handle_event("save", %{"movie" => movie_params}, socket) do
    save_movie(socket, socket.assigns.live_action, movie_params)
  end

  defp save_movie(socket, :edit, movie_params) do
    case Movies.update_movie(socket.assigns.movie, movie_params) do
      {:ok, movie} ->
        {:noreply,
         socket
         |> put_flash(:info, "Movie updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, movie))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_movie(socket, :new, movie_params) do
    case Movies.create_movie(movie_params) do
      {:ok, movie} ->
        {:noreply,
         socket
         |> put_flash(:info, "Movie created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, movie))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _movie), do: ~p"/admin/movies"
  defp return_path("show", movie), do: ~p"/admin/movies/#{movie}"

  defp slug_edited?(%{"_target" => ["genre", "slug"]}, %{"slug" => slug}, _current),
    do: slug != ""

  defp slug_edited?(_params, _genre_params, current), do: current

  defp maybe_autofil_slug(movie_params, :new, false) do
    Map.put(movie_params, "slug", Cinepulse.ChangesetHelper.slugify(movie_params["title"] || ""))
  end

  defp maybe_autofil_slug(movie_params, _live_action, _slug_edited?), do: movie_params
end
