defmodule LinguafileWeb.PageController do
  use LinguafileWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
