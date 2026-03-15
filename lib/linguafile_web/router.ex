defmodule LinguafileWeb.Router do
  use LinguafileWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {LinguafileWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", LinguafileWeb do
    pipe_through :browser

    live "/", SearchLive
    live "/entries", EntryLive.Index, :index
    live "/entries/new", EntryLive.Edit, :new
    live "/entries/:id", EntryLive.Show, :show
    live "/entries/:id/edit", EntryLive.Edit, :edit
    live "/phrases", PhraseLive.Index, :index
    live "/phrases/new", PhraseLive.Edit, :new
    live "/phrases/:id", PhraseLive.Show, :show
    live "/phrases/:id/edit", PhraseLive.Edit, :edit
    live "/groups", ReviewGroupLive.Index, :index
    live "/groups/new", ReviewGroupLive.Edit, :new
    live "/groups/:id", ReviewGroupLive.Show, :show
    live "/groups/:id/edit", ReviewGroupLive.Edit, :edit
    live "/grammar", GrammarRuleLive.Index, :index
    live "/grammar/new", GrammarRuleLive.Edit, :new
    live "/grammar/:id", GrammarRuleLive.Show, :show
    live "/grammar/:id/edit", GrammarRuleLive.Edit, :edit
    live "/review", FlashcardLive
    live "/review/:group_id", FlashcardLive
    live "/dashboard", DashboardLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", LinguafileWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:linguafile, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: LinguafileWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
