defmodule LinguafileWeb.GrammarRuleLive.Show do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    rule = Vocabulary.get_grammar_rule!(id)

    {:ok,
     socket
     |> assign(:page_title, rule.title)
     |> assign(:rule, rule)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@rule.title}
          <:subtitle>{language_name(@rule.language)}</:subtitle>
          <:actions>
            <.link navigate={~p"/grammar/#{@rule}/edit"}>
              <.button>Edit</.button>
            </.link>
            <.link navigate={~p"/grammar"}>
              <.button>Back</.button>
            </.link>
          </:actions>
        </.header>

        <.list>
          <:item title="Explanation">{@rule.explanation || "—"}</:item>
          <:item title="Examples">{@rule.examples || "—"}</:item>
        </.list>

        <div :if={@rule.entries != []} class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Associated Words</h2>
          <ul class="space-y-1.5">
            <li :for={entry <- @rule.entries} class="flex items-center gap-2">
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
