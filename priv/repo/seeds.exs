# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Cinepulse.Repo.insert!(%Cinepulse.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias Cinepulse.Repo
alias Cinepulse.Movies.Genre

genre = [
  "Action",
  "Adventure",
  "Animation",
  "Comedy",
  "Crime",
  "Documentary",
  "Drama",
  "Family",
  "Fantasy",
  "Horror",
  "Mystery",
  "Romance",
  "Sci-Fi",
  "Thriller"
]

Enum.each(genre, fn name ->
  %Genre{}
  |> Genre.changeset(%{name: name})
  |> Repo.insert!(on_conflict: :nothing, config_target: :slug)
end)
