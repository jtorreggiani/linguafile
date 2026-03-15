defmodule LinguafileWeb.PhraseLive.Index do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, :page_title, "Phrases")}
  end

  @impl true
  def handle_params(params, _url, socket) do
    page = String.to_integer(params["page"] || "1")
    language = params["language"]
    language = if language == "", do: nil, else: language

    phrases = Vocabulary.list_phrases(language: language, page: page)
    total = Vocabulary.count_phrases(language: language)
    total_pages = max(ceil(total / 50), 1)

    {:noreply,
     socket
     |> assign(:page, page)
     |> assign(:total_pages, total_pages)
     |> assign(:total, total)
     |> assign(:language, language)
     |> stream(:phrases, phrases, reset: true)}
  end

  @impl true
  def handle_event("filter", %{"language" => language}, socket) do
    params = if language == "", do: %{}, else: %{"language" => language}
    {:noreply, push_patch(socket, to: ~p"/phrases?#{params}")}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    phrase = Vocabulary.get_phrase!(id)
    {:ok, _} = Vocabulary.delete_phrase(phrase)
    {:noreply, stream_delete(socket, :phrases, phrase)}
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
          Phrases
          <:subtitle>{@total} total</:subtitle>
          <:actions>
            <.link navigate={~p"/phrases/new"}>
              <.button>New Phrase</.button>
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

        <.table id="phrases" rows={@streams.phrases}>
          <:col :let={{_id, phrase}} label="Phrase">{phrase.text}</:col>
          <:col :let={{_id, phrase}} label="Language">{phrase.language}</:col>
          <:action :let={{_id, phrase}}>
            <.link navigate={~p"/phrases/#{phrase}"}>View</.link>
          </:action>
          <:action :let={{_id, phrase}}>
            <.link navigate={~p"/phrases/#{phrase}/edit"}>Edit</.link>
          </:action>
          <:action :let={{_id, phrase}}>
            <.link
              phx-click={JS.push("delete", value: %{id: phrase.id})}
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
            patch={~p"/phrases?#{page_params(@page - 1, @language)}"}
            class="text-sm font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
          >
            Previous
          </.link>
          <span :if={@page <= 1} />
          <span class="text-sm text-base-content/60">Page {@page} of {@total_pages}</span>
          <.link
            :if={@page < @total_pages}
            patch={~p"/phrases?#{page_params(@page + 1, @language)}"}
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
