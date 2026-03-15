defmodule LinguafileWeb.SearchLive do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:query, "")
     |> assign(:language, nil)
     |> stream(:results, [])}
  end

  @impl true
  def handle_event("search", %{"query" => query, "language" => language}, socket) do
    language = if language == "", do: nil, else: language

    results =
      case String.trim(query) do
        "" -> []
        q -> Vocabulary.search_entries(q, language: language)
      end

    {:noreply,
     socket
     |> assign(:query, query)
     |> assign(:language, language)
     |> stream(:results, results, reset: true)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          Linguafile
          <:subtitle>Search across all languages</:subtitle>
        </.header>

        <form phx-change="search" class="space-y-4">
          <div class="flex gap-4">
            <div class="flex-1">
              <.input
                type="text"
                name="query"
                value={@query}
                placeholder="Search for a word..."
                phx-debounce="300"
                autofocus
              />
            </div>
            <div class="w-32">
              <.input
                type="select"
                name="language"
                value={@language}
                options={[
                  {"All", ""},
                  {"Italian", "it"},
                  {"English", "en"},
                  {"Spanish", "es"},
                  {"Mandarin", "zh"}
                ]}
              />
            </div>
          </div>
        </form>

        <.table id="results" rows={@streams.results}>
          <:col :let={{_id, entry}} label="Word">{entry.text}</:col>
          <:col :let={{_id, entry}} label="Language">{language_name(entry.language)}</:col>
          <:col :let={{_id, entry}} label="Part of Speech">{entry.part_of_speech || "—"}</:col>
          <:col :let={{_id, entry}} label="Rank">{entry.frequency_rank || "—"}</:col>
          <:action :let={{_id, entry}}>
            <.link navigate={~p"/entries/#{entry}"} class="font-semibold">
              View
            </.link>
          </:action>
        </.table>
      </div>
    </Layouts.app>
    """
  end

  defp language_name("it"), do: "Italian"
  defp language_name("en"), do: "English"
  defp language_name("es"), do: "Spanish"
  defp language_name("zh"), do: "Mandarin"
  defp language_name(code), do: code
end
