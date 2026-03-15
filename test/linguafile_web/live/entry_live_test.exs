defmodule LinguafileWeb.EntryLiveTest do
  use LinguafileWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Linguafile.Fixtures

  test "lists entries", %{conn: conn} do
    entry = entry_fixture(%{text: "parlare", language: "it"})

    {:ok, _view, html} = live(conn, ~p"/entries")
    assert html =~ "parlare"
    assert html =~ entry.language
  end

  test "filters by language", %{conn: conn} do
    entry_fixture(%{text: "cane", language: "it"})
    entry_fixture(%{text: "dog", language: "en"})

    {:ok, view, _html} = live(conn, ~p"/entries")

    html =
      view
      |> element("form")
      |> render_change(%{"language" => "it"})

    assert html =~ "cane"
    refute html =~ "dog"
  end

  test "creates a new entry", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/entries/new")

    view
    |> form("form", lexical_entry: %{text: "nuovo", language: "it"})
    |> render_submit()

    {path, flash} = assert_redirect(view)
    assert path =~ "/entries/"
    assert flash["info"] == "Entry created"
  end

  test "edits an entry", %{conn: conn} do
    entry = entry_fixture(%{text: "vecchio", language: "it"})

    {:ok, view, html} = live(conn, ~p"/entries/#{entry}/edit")
    assert html =~ "Edit: vecchio"

    view
    |> form("form", lexical_entry: %{text: "nuovo"})
    |> render_submit()

    {path, flash} = assert_redirect(view)
    assert path =~ "/entries/#{entry.id}"
    assert flash["info"] == "Entry updated"
  end

  test "shows entry detail", %{conn: conn} do
    entry = entry_fixture(%{text: "vedere", language: "it", part_of_speech: "verb"})

    {:ok, _view, html} = live(conn, ~p"/entries/#{entry}")
    assert html =~ "vedere"
    assert html =~ "Italian"
    assert html =~ "verb"
  end

  test "shows translations on entry detail", %{conn: conn} do
    it = entry_fixture(%{text: "gatto", language: "it"})
    en = entry_fixture(%{text: "cat", language: "en"})
    translation_fixture(it, en, "cat/feline")

    {:ok, _view, html} = live(conn, ~p"/entries/#{it}")
    assert html =~ "cat"
    assert html =~ "Translations"
  end

  test "shows cognates on entry detail", %{conn: conn} do
    it = entry_fixture(%{text: "parte", language: "it"})
    en = entry_fixture(%{text: "part", language: "en"})
    cognate_fixture(it, en, %{cognate_type: "true_cognate"})

    {:ok, _view, html} = live(conn, ~p"/entries/#{it}")
    assert html =~ "part"
    assert html =~ "True Cognate"
  end
end
