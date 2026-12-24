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
alias Cinepulse.Movies.{Artist, Genre}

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

artists = [
  %{
    name: "Christopher Nolan",
    birth_date: ~D[1970-07-30],
    bio: "British-American filmmaker known for nonlinear storytelling."
  },
  %{
    name: "Denis Villeneuve",
    birth_date: ~D[1967-10-03],
    bio: "Canadian filmmaker known for Dune, Arrival, and Blade Runner 2049."
  },
  %{
    name: "Greta Gerwig",
    birth_date: ~D[1983-08-04],
    bio: "American actress, screenwriter, and director of Lady Bird and Barbie."
  },
  %{
    name: "Bong Joon-ho",
    birth_date: ~D[1969-09-14],
    bio: "South Korean filmmaker and Academy Award winner for Parasite."
  },
  %{
    name: "Hayao Miyazaki",
    birth_date: ~D[1941-01-05],
    bio: "Japanese animator, filmmaker, and co-founder of Studio Ghibli."
  },
  %{
    name: "Quentin Tarantino",
    birth_date: ~D[1963-03-27],
    bio: "American filmmaker known for stylized dialogue and nonlinear plots."
  },
  %{
    name: "Martin Scorsese",
    birth_date: ~D[1942-11-17],
    bio: "American filmmaker celebrated for crime and biographical dramas."
  },
  %{
    name: "Steven Spielberg",
    birth_date: ~D[1946-12-18],
    bio: "American filmmaker and pioneer of the modern blockbuster era."
  },
  %{
    name: "Ridley Scott",
    birth_date: ~D[1937-11-30],
    bio: "British filmmaker known for Alien, Blade Runner, and Gladiator."
  },
  %{
    name: "James Cameron",
    birth_date: ~D[1954-08-16],
    bio: "Canadian filmmaker known for Terminator, Titanic, and Avatar."
  },
  %{
    name: "Cillian Murphy",
    birth_date: ~D[1976-05-25],
    bio: "Irish actor known for Oppenheimer and Peaky Blinders."
  },
  %{
    name: "Emma Stone",
    birth_date: ~D[1988-11-06],
    bio: "American actress and two-time Academy Award winner."
  },
  %{
    name: "Leonardo DiCaprio",
    birth_date: ~D[1974-11-11],
    bio: "American actor and producer known for dramatic leading roles."
  },
  %{
    name: "Florence Pugh",
    birth_date: ~D[1996-01-03],
    bio: "English actress known for Midsommar, Little Women, and Dune: Part Two."
  },
  %{
    name: "Margot Robbie",
    birth_date: ~D[1990-07-02],
    bio: "Australian actress and producer known for Barbie and I, Tonya."
  },
  %{
    name: "Ryan Gosling",
    birth_date: ~D[1980-11-12],
    bio: "Canadian actor known for La La Land, Drive, and Blade Runner 2049."
  },
  %{
    name: "Song Kang-ho",
    birth_date: ~D[1967-01-17],
    bio: "South Korean actor known for Parasite, Memories of Murder, and Broker."
  },
  %{
    name: "Keanu Reeves",
    birth_date: ~D[1964-09-02],
    bio: "Canadian actor known for The Matrix and John Wick franchises."
  },
  %{
    name: "Scarlett Johansson",
    birth_date: ~D[1984-11-22],
    bio: "American actress known for Marriage Story and Lost in Translation."
  },
  %{
    name: "Zendaya",
    birth_date: ~D[1996-09-01],
    bio: "American actress and singer known for Dune and Challengers."
  }
]

Enum.each(artists, fn attrs ->
  %Artist{}
  |> Artist.changeset(attrs)
  |> Repo.insert!(on_conflict: :nothing, conflict_target: :slug)
end)
