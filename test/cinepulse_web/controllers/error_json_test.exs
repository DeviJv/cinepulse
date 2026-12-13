defmodule CinepulseWeb.ErrorJSONTest do
  use CinepulseWeb.ConnCase, async: true

  test "renders 404" do
    assert CinepulseWeb.ErrorJSON.render("404.json", %{}) == %{errors: %{detail: "Not Found"}}
  end

  test "renders 500" do
    assert CinepulseWeb.ErrorJSON.render("500.json", %{}) ==
             %{errors: %{detail: "Internal Server Error"}}
  end
end
