defmodule CinepulseWeb.MovieComponents do
  @moduledoc """
  Provides core UI Components For Movies
  """
  use Phoenix.Component

  @doc """
  Genres Badges.
  """

  attr :genres, :list, required: true
  attr :limit, :integer, default: nil

  def genre_badge(assigns) do
    {visible, rest} =
      case assigns.limit do
        nil -> {assigns.genres, []}
        limit -> Enum.split(assigns.genres, limit)
      end

    assigns = assign(assigns, visible: visible, rest: rest)

    ~H"""
    <%= if @genres==[] do %>
      <span class="text-base-content/50">-</span>
    <% else %>
      <div class="flex flex-wrap gap-1">
        <span :for={genre <- @visible} class="badge badge-sm badge-soft">
          {genre.name}
        </span>
        <span
          :if={@rest != []}
          class="badge badge-sm badge-ghost"
          title={Enum.map_join(@rest, ", ", & &1.name)}
        >
          +{length(@rest)}
        </span>
      </div>
    <% end %>
    """
  end
end
