defmodule CinepulseWeb.PageController do
  use CinepulseWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
