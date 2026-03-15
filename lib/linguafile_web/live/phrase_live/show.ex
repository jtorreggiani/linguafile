defmodule LinguafileWeb.PhraseLive.Show do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    phrase = Vocabulary.get_phrase!(id)
    translations = Vocabulary.phrase_translations_for(phrase)

    {:ok,
     socket
     |> assign(:page_title, phrase.text)
     |> assign(:phrase, phrase)
     |> assign(:translations, translations)
     |> assign(:search_query, "")
     |> assign(:search_results, [])}
  end

  @impl true
  def handle_event("search_phrases", %{"query" => query}, socket) do
    results =
      case String.trim(query) do
        "" ->
          []

        q ->
          Vocabulary.search_phrases(q)
          |> Enum.reject(&(&1.id == socket.assigns.phrase.id))
      end

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:search_results, results)}
  end

  @impl true
  def handle_event("link_translation", %{"id" => other_id}, socket) do
    other_id = String.to_integer(other_id)
    Vocabulary.create_phrase_translation(socket.assigns.phrase.id, other_id)

    translations = Vocabulary.phrase_translations_for(socket.assigns.phrase)

    {:noreply,
     socket
     |> assign(:translations, translations)
     |> assign(:search_query, "")
     |> assign(:search_results, [])}
  end

  @impl true
  def handle_event("unlink_translation", %{"id" => other_id}, socket) do
    other_id = String.to_integer(other_id)
    Vocabulary.remove_phrase_translation(socket.assigns.phrase.id, other_id)

    translations = Vocabulary.phrase_translations_for(socket.assigns.phrase)
    {:noreply, assign(socket, :translations, translations)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@phrase.text}
          <:subtitle>{language_name(@phrase.language)}</:subtitle>
          <:actions>
            <.link navigate={~p"/phrases/#{@phrase}/edit"}>
              <.button>Edit</.button>
            </.link>
            <.link navigate={~p"/phrases"}>
              <.button>Back</.button>
            </.link>
          </:actions>
        </.header>

        <.list>
          <:item title="Notes">{@phrase.notes || "—"}</:item>
        </.list>

        <div class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Translations</h2>

          <ul :if={@translations != []} class="space-y-1.5">
            <li :for={{translated, notes} <- @translations} class="flex items-center gap-2">
              <.link
                navigate={~p"/phrases/#{translated}"}
                class="font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
              >
                {translated.text}
              </.link>
              <span class="text-sm text-base-content/60">({language_name(translated.language)})</span>
              <span :if={notes} class="text-sm text-base-content/50">— {notes}</span>
              <.link
                phx-click={JS.push("unlink_translation", value: %{id: translated.id})}
                class="text-xs text-base-content/50 underline hover:text-base-content"
              >
                Remove
              </.link>
            </li>
          </ul>

          <p :if={@translations == []} class="text-sm text-base-content/50 italic">
            No translations linked yet.
          </p>

          <div class="pt-2">
            <form phx-change="search_phrases">
              <.input
                type="text"
                name="query"
                value={@search_query}
                placeholder="Search for a phrase to link as translation..."
                phx-debounce="300"
              />
            </form>
            <ul
              :if={@search_results != []}
              class="border border-base-300 rounded divide-y divide-base-300 mt-2"
            >
              <li :for={result <- @search_results} class="flex items-center justify-between p-2">
                <span>
                  {result.text}
                  <span class="text-sm text-base-content/60">({language_name(result.language)})</span>
                </span>
                <.button phx-click="link_translation" phx-value-id={result.id} class="text-xs">
                  Link
                </.button>
              </li>
            </ul>
          </div>
        </div>

        <div :if={@phrase.entries != []} class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Associated Words</h2>
          <ul class="space-y-1.5">
            <li :for={entry <- @phrase.entries} class="flex items-center gap-2">
              <.link
                navigate={~p"/entries/#{entry}"}
                class="font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
              >
                {entry.text}
              </.link>
              <span class="text-sm text-base-content/60">({language_name(entry.language)})</span>
            </li>
          </ul>
        </div>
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
