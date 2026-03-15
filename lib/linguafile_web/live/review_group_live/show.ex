defmodule LinguafileWeb.ReviewGroupLive.Show do
  use LinguafileWeb, :live_view

  alias Linguafile.Study
  alias Linguafile.Vocabulary

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    group = Study.get_review_group!(id)

    {:ok,
     socket
     |> assign(:page_title, group.name)
     |> assign(:group, group)
     |> assign(:search_query, "")
     |> assign(:search_results, [])
     |> stream(:entries, group.entries)}
  end

  @impl true
  def handle_event("search_entries", %{"query" => query}, socket) do
    results =
      case String.trim(query) do
        "" -> []
        q -> Vocabulary.search_entries(q)
      end

    {:noreply,
     socket
     |> assign(:search_query, query)
     |> assign(:search_results, results)}
  end

  @impl true
  def handle_event("add_entry", %{"id" => entry_id}, socket) do
    entry_id = String.to_integer(entry_id)
    Study.add_entry_to_group(entry_id, socket.assigns.group.id)
    entry = Vocabulary.get_entry!(entry_id)

    {:noreply,
     socket
     |> stream_insert(:entries, entry)
     |> assign(:search_query, "")
     |> assign(:search_results, [])}
  end

  @impl true
  def handle_event("remove_entry", %{"id" => entry_id}, socket) do
    entry_id = String.to_integer(entry_id)
    Study.remove_entry_from_group(entry_id, socket.assigns.group.id)
    entry = Vocabulary.get_entry!(entry_id)

    {:noreply, stream_delete(socket, :entries, entry)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@group.name}
          <:subtitle>{@group.description}</:subtitle>
          <:actions>
            <.link navigate={~p"/review/#{@group}"}>
              <.button>Review</.button>
            </.link>
            <.link navigate={~p"/groups/#{@group}/edit"}>
              <.button>Edit</.button>
            </.link>
            <.link navigate={~p"/groups"}>
              <.button>Back</.button>
            </.link>
          </:actions>
        </.header>

        <div class="space-y-2">
          <h2 class="text-lg font-semibold text-base-content">Add Words</h2>
          <form phx-change="search_entries">
            <.input
              type="text"
              name="query"
              value={@search_query}
              placeholder="Search for a word to add..."
              phx-debounce="300"
            />
          </form>
          <ul
            :if={@search_results != []}
            class="border border-base-300 rounded divide-y divide-base-300"
          >
            <li :for={entry <- @search_results} class="flex items-center justify-between p-2">
              <span>
                {entry.text} <span class="text-sm text-base-content/60">({entry.language})</span>
              </span>
              <.button phx-click="add_entry" phx-value-id={entry.id} class="text-xs">
                Add
              </.button>
            </li>
          </ul>
        </div>

        <h2 class="text-lg font-semibold text-base-content">Words in Group</h2>

        <.table id="entries" rows={@streams.entries}>
          <:col :let={{_id, entry}} label="Word">{entry.text}</:col>
          <:col :let={{_id, entry}} label="Language">{entry.language}</:col>
          <:col :let={{_id, entry}} label="Rank">{entry.frequency_rank || "—"}</:col>
          <:action :let={{_id, entry}}>
            <.link navigate={~p"/entries/#{entry}"}>View</.link>
          </:action>
          <:action :let={{_id, entry}}>
            <.link
              phx-click={JS.push("remove_entry", value: %{id: entry.id})}
              data-confirm="Remove from group?"
            >
              Remove
            </.link>
          </:action>
        </.table>
      </div>
    </Layouts.app>
    """
  end
end
