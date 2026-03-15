defmodule LinguafileWeb.EntryLive.Index do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "Entries")}
  end

  @impl true
  def handle_params(params, _url, socket) do
    page = String.to_integer(params["page"] || "1")
    language = params["language"]
    language = if language == "", do: nil, else: language

    entries = Vocabulary.list_entries(language: language, page: page)
    total = Vocabulary.count_entries(language: language)
    total_pages = max(ceil(total / 50), 1)

    {:noreply,
     socket
     |> assign(:page, page)
     |> assign(:total_pages, total_pages)
     |> assign(:total, total)
     |> assign(:language, language)
     |> stream(:entries, entries, reset: true)}
  end

  @impl true
  def handle_event("filter", %{"language" => language}, socket) do
    params = if language == "", do: %{}, else: %{"language" => language}
    {:noreply, push_patch(socket, to: ~p"/entries?#{params}")}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    entry = Vocabulary.get_entry!(id)
    {:ok, _} = Vocabulary.delete_entry(entry)

    {:noreply, stream_delete(socket, :entries, entry)}
  end

  defp page_params(page, language) do
    params = %{"page" => page}
    if language, do: Map.put(params, "language", language), else: params
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          Lexical Entries
          <:subtitle>{@total} total</:subtitle>
          <:actions>
            <.link navigate={~p"/entries/new"}>
              <.button>New Entry</.button>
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

        <.table id="entries" rows={@streams.entries}>
          <:col :let={{_id, entry}} label="Word">{entry.text}</:col>
          <:col :let={{_id, entry}} label="Language">{entry.language}</:col>
          <:col :let={{_id, entry}} label="Part of Speech">{entry.part_of_speech || "—"}</:col>
          <:col :let={{_id, entry}} label="Rank">{entry.frequency_rank || "—"}</:col>
          <:action :let={{_id, entry}}>
            <.link navigate={~p"/entries/#{entry}"}>View</.link>
          </:action>
          <:action :let={{_id, entry}}>
            <.link navigate={~p"/entries/#{entry}/edit"}>Edit</.link>
          </:action>
          <:action :let={{_id, entry}}>
            <.link
              phx-click={JS.push("delete", value: %{id: entry.id})}
              data-confirm="Are you sure?"
            >
              Delete
            </.link>
          </:action>
        </.table>

        <nav
          :if={@total_pages > 1}
          aria-label="Pagination"
          class="flex items-center justify-between pt-4"
        >
          <.link
            :if={@page > 1}
            patch={~p"/entries?#{page_params(@page - 1, @language)}"}
            class="text-sm font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
          >
            Previous
          </.link>
          <span :if={@page <= 1} />
          <span class="text-sm text-base-content/60">
            Page {@page} of {@total_pages}
          </span>
          <.link
            :if={@page < @total_pages}
            patch={~p"/entries?#{page_params(@page + 1, @language)}"}
            class="text-sm font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
          >
            Next
          </.link>
          <span :if={@page >= @total_pages} />
        </nav>
      </div>
    </Layouts.app>
    """
  end
end
