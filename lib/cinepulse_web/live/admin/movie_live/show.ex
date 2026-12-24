defmodule CinepulseWeb.Admin.MovieLive.Show do
  use CinepulseWeb, :live_view

  alias Cinepulse.Movies
  alias Cinepulse.Movies.MovieCredit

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

      <dl class="grid grid-cols-1 sm:grid-cols-2 gap-x-8 gap-y-4 rounded-xl border border-base-300 bg-base-200/30 p-5">
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">Title</dt>
          <dd class="mt-1 font-medium">{@movie.title}</dd>
        </div>
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">Slug</dt>
          <dd class="mt-1 text-sm text-base-content/80">{@movie.slug}</dd>
        </div>
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">
            Release year
          </dt>
          <dd class="mt-1">{@movie.release_year}</dd>
        </div>
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">
            Duration minutes
          </dt>
          <dd class="mt-1">{@movie.duration_minutes}</dd>
        </div>
        <div class="sm:col-span-2">
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">Genres</dt>
          <dd class="mt-1.5">
            <.genre_badge genres={@movie.genres} />
          </dd>
        </div>
        <div class="sm:col-span-2">
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">
            Synopsis
          </dt>
          <dd class="mt-1 text-sm leading-relaxed text-base-content/80">
            {@movie.synopsis || "-"}
          </dd>
        </div>
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">
            Poster url
          </dt>
          <dd class="mt-1 text-sm break-all text-base-content/80">{@movie.poster_url || "-"}</dd>
        </div>
        <div>
          <dt class="text-xs font-medium uppercase tracking-wider text-base-content/60">Cover</dt>
          <dd class="mt-1 text-sm break-all text-base-content/80">{@movie.cover}</dd>
        </div>
      </dl>
      <section class="mt-10 border-t border-base-300 pt-8 space-y-6 ">
        <div>
          <h2 class="text-lg font-semibold">Cast &amp; Crew</h2>
          <p class="text-sm text-base-content/60">
            Manage actors, directors, and writers for this movie.
          </p>
        </div>

        <.form
          for={@credit_form}
          id="movie-credit-form"
          phx-change="validate_credit"
          phx-submit="add_credit"
          class="grid grid-cols-1 md:grid-cols-12 gap-3 items-end rounded-xl border border-base-300 bg-base-200/40 p-4"
        >
          <div class="md:col-span-4">
            <.input
              field={@credit_form[:artist_id]}
              type="select"
              label="Artist"
              options={@artist_options}
              prompt="Select artist..."
            />
          </div>

          <div class="md:col-span-2">
            <.input
              field={@credit_form[:role]}
              type="select"
              label="Role"
              options={@role_options}
            />
          </div>

          <div class="md:col-span-3">
            <.input
              field={@credit_form[:character_name]}
              type="text"
              label="Character name"
              placeholder="Optional for crew"
            />
          </div>

          <div class="md:col-span-3 flex gap-2 items-end">
            <div class="flex-1 min-w-16">
              <.input field={@credit_form[:billing_order]} type="number" label="Order" />
            </div>
            <div class="mb-2">
              <.button variant="primary" phx-disable-with="Adding...">
                Add
              </.button>
            </div>
          </div>
        </.form>

        <div
          id="movie-credits"
          phx-update="stream"
          class="divide-y divide-base-300 rounded-xl border border-base-300"
        >
          <div
            id="movie-credits-empty"
            class="hidden only:block p-6 text-center text-sm text-base-content/60"
          >
            No cast or crew added yet.
          </div>

          <div
            :for={{dom_id, credit} <- @streams.movie_credits}
            id={dom_id}
            class="flex items-center justify-between gap-4 px-4 py-3"
          >
            <div class="flex flex-wrap items-center gap-2">
              <span class="font-medium">{credit.artist.name}</span>
              <span class="badge badge-sm badge-soft capitalize">{credit.role}</span>
              <span :if={credit.character_name not in [nil, ""]} class="text-sm text-base-content/70">
                as {credit.character_name}
              </span>
              <span class="text-xs text-base-content/50">#{credit.billing_order}</span>
            </div>

            <button
              type="button"
              phx-click="delete_credit"
              phx-value-id={credit.id}
              data-confirm="Remove this credit?"
              class="text-sm text-error hover:underline cursor-pointer"
            >
              Remove
            </button>
          </div>
        </div>
      </section>
      <%!-- <pre>
        {inspect(@credit_form, pretty: true)}
      </pre> --%>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Movie")
     |> assign(:movie, Movies.get_movie!(id))
     |> assign(:artist_options, Movies.get_artist_options())
     |> assign(:credit_form, to_form(Movies.change_movie_credit(%MovieCredit{movie_id: id})))
     |> stream(:movie_credits, Movies.list_movie_credits(id))
     |> assign(:role_options, role_options())}
  end

  @impl true
  def handle_event("validate_credit", %{"movie_credit" => credit_params}, socket) do
    changeset =
      %MovieCredit{}
      |> Movies.change_movie_credit(Map.put(credit_params, "movie_id", socket.assigns.movie.id))

    socket =
      socket
      |> assign(:credit_form, to_form(changeset, action: :validate))

    {:noreply, socket}
  end

  @impl true
  def handle_event("add_credit", %{"movie_credit" => credit_params}, socket) do
    movie_id = socket.assigns.movie.id
    params = Map.put(credit_params, "movie_id", movie_id)

    case Movies.create_movie_credit(params) do
      {:ok, credit} ->
        credit = Cinepulse.Repo.preload(credit, :artist)

        {:noreply,
         socket
         |> assign(:credit_form, new_credit_form(movie_id))
         |> put_flash(:info, "Credit added successfully")
         |> stream_insert(:movie_credits, credit)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :credit_form, to_form(changeset))}
    end
  end

  def handle_event("delete_credit", %{"id" => id}, socket) do
    credit = Movies.get_movie_credit!(id)
    {:ok, _} = Movies.delete_movie_credit(credit)

    {:noreply,
     socket
     |> stream_delete(:movie_credits, credit)
     |> put_flash(:info, "Credit Removed!")}
  end

  defp new_credit_form(movie_id) do
    to_form(Movies.change_movie_credit(%MovieCredit{movie_id: movie_id}))
  end

  defp role_options do
    MovieCredit
    |> Ecto.Enum.values(:role)
    |> Enum.map(fn role -> {role |> Atom.to_string() |> String.capitalize(), role} end)
  end
end
