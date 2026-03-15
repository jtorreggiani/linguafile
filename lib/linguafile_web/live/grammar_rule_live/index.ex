defmodule LinguafileWeb.GrammarRuleLive.Index do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Grammar Rules")
     |> assign(:language, nil)
     |> stream(:rules, Vocabulary.list_grammar_rules())}
  end

  @impl true
  def handle_event("filter", %{"language" => language}, socket) do
    language = if language == "", do: nil, else: language

    {:noreply,
     socket
     |> assign(:language, language)
     |> stream(:rules, Vocabulary.list_grammar_rules(language: language), reset: true)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    rule = Vocabulary.get_grammar_rule!(id)
    {:ok, _} = Vocabulary.delete_grammar_rule(rule)
    {:noreply, stream_delete(socket, :rules, rule)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          Grammar Rules
          <:actions>
            <.link navigate={~p"/grammar/new"}>
              <.button>New Rule</.button>
            </.link>
          </:actions>
        </.header>

        <form phx-change="filter">
          <.input
            type="select"
            name="language"
            value={@language}
            options={[
              {"All Languages", ""},
              {"Italian", "it"},
              {"English", "en"},
              {"Spanish", "es"},
              {"Mandarin", "zh"}
            ]}
          />
        </form>

        <.table id="rules" rows={@streams.rules}>
          <:col :let={{_id, rule}} label="Title">{rule.title}</:col>
          <:col :let={{_id, rule}} label="Language">{rule.language}</:col>
          <:action :let={{_id, rule}}>
            <.link navigate={~p"/grammar/#{rule}"}>View</.link>
          </:action>
          <:action :let={{_id, rule}}>
            <.link navigate={~p"/grammar/#{rule}/edit"}>Edit</.link>
          </:action>
          <:action :let={{_id, rule}}>
            <.link
              phx-click={JS.push("delete", value: %{id: rule.id})}
              data-confirm="Are you sure?"
            >
              Delete
            </.link>
          </:action>
        </.table>
      </div>
    </Layouts.app>
    """
  end
end
