defmodule LinguafileWeb.SearchLiveTest do
  use LinguafileWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Linguafile.Fixtures

  test "renders search page", %{conn: conn} do
    {:ok, _view, html} = live(conn, ~p"/")
    assert html =~ "Linguafile"
    assert html =~ "Search across all languages"
  end

  test "search returns matching entries", %{conn: conn} do
    entry_fixture(%{text: "mangiare", language: "it"})
    entry_fixture(%{text: "dormire", language: "it"})

    {:ok, view, _html} = live(conn, ~p"/")

    html =
      view
      |> element("form")
      |> render_change(%{"query" => "mangi", "language" => ""})

    assert html =~ "mangiare"
    refute html =~ "dormire"
  end

  test "search filters by language", %{conn: conn} do
    entry_fixture(%{text: "test_filter_it", language: "it"})
    entry_fixture(%{text: "test_filter_en", language: "en"})

    {:ok, view, _html} = live(conn, ~p"/")

    html =
      view
      |> element("form")
      |> render_change(%{"query" => "test_filter", "language" => "it"})

    assert html =~ "test_filter_it"
    refute html =~ "test_filter_en"
  end
end
