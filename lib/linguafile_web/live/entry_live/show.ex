defmodule LinguafileWeb.EntryLive.Show do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    entry = Vocabulary.get_entry!(id)
    translations = Vocabulary.translations_for(entry)
    cognates = Vocabulary.cognates_for(entry)

    {:ok,
     socket
     |> assign(:page_title, entry.text)
     |> assign(:entry, entry)
     |> assign(:translations, translations)
     |> assign(:cognates, cognates)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@entry.text}
          <:subtitle>{language_name(@entry.language)}</:subtitle>
          <:actions>
            <.link navigate={~p"/entries"}>
              <.button>Back</.button>
            </.link>
          </:actions>
        </.header>

        <.list>
          <:item title="Part of Speech">{@entry.part_of_speech || "—"}</:item>
          <:item title="Frequency Rank">{@entry.frequency_rank || "—"}</:item>
          <:item title="Notes">{@entry.notes || "—"}</:item>
        </.list>

        <div :if={@translations != []} class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Translations</h2>
          <ul class="space-y-1.5">
            <li :for={{translated_entry, notes} <- @translations} class="flex items-center gap-2">
              <.link
                navigate={~p"/entries/#{translated_entry}"}
                class="font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
              >
                {translated_entry.text}
              </.link>
              <span class="text-sm text-base-content/60">
                ({language_name(translated_entry.language)})
              </span>
              <span :if={notes} class="text-sm text-base-content/50">— {notes}</span>
            </li>
          </ul>
        </div>

        <div :if={@cognates != []} class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Cognates</h2>
          <ul class="space-y-1.5">
            <li :for={cognate <- @cognates} class="flex items-center gap-2 flex-wrap">
              <.link
                navigate={~p"/entries/#{cognate.entry}"}
                class="font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
              >
                {cognate.entry.text}
              </.link>
              <span class="text-sm text-base-content/60">
                ({language_name(cognate.entry.language)})
              </span>
              <span class="text-xs font-medium px-2 py-0.5 rounded border border-base-300 bg-base-200 text-base-content/80">
                {humanize_cognate_type(cognate.cognate_type)}
              </span>
              <span :if={cognate.notes} class="text-sm text-base-content/50">— {cognate.notes}</span>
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

  defp humanize_cognate_type("true_cognate"), do: "True Cognate"
  defp humanize_cognate_type("false_friend"), do: "False Friend"
  defp humanize_cognate_type("false_match"), do: "False Match"
  defp humanize_cognate_type("partial_cognate"), do: "Partial Cognate"
  defp humanize_cognate_type(type), do: type
end
