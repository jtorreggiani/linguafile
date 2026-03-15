defmodule LinguafileWeb.PageControllerTest do
  use LinguafileWeb.ConnCase

  test "GET / renders search page", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Linguafile"
  end
end
