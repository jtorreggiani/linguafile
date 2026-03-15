defmodule LinguafileWeb.FlashcardLive do
  use LinguafileWeb, :live_view

  alias Linguafile.Study
  alias Linguafile.Vocabulary

  @impl true
  def mount(params, _session, socket) do
    group_id = params["group_id"]

    group =
      case group_id do
        nil -> nil
        id -> Study.get_review_group!(id)
      end

    entries = Study.entries_due_for_review(group_id: group_id, limit: 50)

    entries_with_translations =
      Enum.map(entries, fn entry ->
        translations = Vocabulary.translations_for(entry)
        {entry, translations}
      end)

    {:ok,
     socket
     |> assign(:page_title, if(group, do: "Review: #{group.name}", else: "Review"))
     |> assign(:group, group)
     |> assign(:queue, entries_with_translations)
     |> assign(:total, length(entries_with_translations))
     |> assign(:completed, 0)
     |> assign(:correct_count, 0)
     |> assign(:revealed, false)
     |> assign_current()}
  end

  defp assign_current(socket) do
    case socket.assigns.queue do
      [{entry, translations} | _rest] ->
        socket
        |> assign(:current_entry, entry)
        |> assign(:current_translations, translations)
        |> assign(:finished, false)

      [] ->
        socket
        |> assign(:current_entry, nil)
        |> assign(:current_translations, [])
        |> assign(:finished, true)
    end
  end

  @impl true
  def handle_event("reveal", _params, socket) do
    {:noreply, assign(socket, :revealed, true)}
  end

  @impl true
  def handle_event("grade", %{"quality" => quality_str}, socket) do
    quality = String.to_integer(quality_str)
    entry = socket.assigns.current_entry
    correct = quality >= 3
    direction = "#{entry.language}→en"

    Study.record_review_with_quality(entry.id, direction, correct, quality)

    [_current | rest] = socket.assigns.queue

    {:noreply,
     socket
     |> assign(:queue, rest)
     |> assign(:completed, socket.assigns.completed + 1)
     |> assign(:correct_count, socket.assigns.correct_count + if(correct, do: 1, else: 0))
     |> assign(:revealed, false)
     |> assign_current()}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@page_title}
          <:subtitle :if={!@finished}>
            {@completed + 1} of {@total}
          </:subtitle>
          <:actions>
            <.link :if={@group} navigate={~p"/groups/#{@group}"}>
              <.button>Back to Group</.button>
            </.link>
            <.link :if={!@group} navigate={~p"/dashboard"}>
              <.button>Dashboard</.button>
            </.link>
          </:actions>
        </.header>

        <div :if={@finished} class="text-center py-12 space-y-4">
          <h2 class="text-2xl font-bold text-base-content">Session Complete</h2>
          <p :if={@total > 0} class="text-lg text-base-content/70">
            {@correct_count} / {@total} correct ({round(@correct_count / @total * 100)}%)
          </p>
          <p :if={@total == 0} class="text-lg text-base-content/70">
            No words due for review right now.
          </p>
          <div class="flex justify-center gap-4 pt-4">
            <.link :if={@group} navigate={~p"/groups/#{@group}"}>
              <.button>Back to Group</.button>
            </.link>
            <.link navigate={~p"/dashboard"}>
              <.button>Dashboard</.button>
            </.link>
          </div>
        </div>

        <div :if={!@finished} class="max-w-md mx-auto">
          <div class="border border-base-300 rounded-lg p-8 text-center space-y-6 min-h-[250px] flex flex-col items-center justify-center bg-base-200/50">
            <p class="text-xs font-medium uppercase tracking-widest text-base-content/50">
              {language_name(@current_entry.language)}
            </p>
            <p class="text-3xl font-bold text-base-content">{@current_entry.text}</p>

            <div :if={!@revealed}>
              <.button phx-click="reveal" variant="primary">Show Answer</.button>
            </div>

            <div :if={@revealed} class="space-y-4 w-full">
              <div class="text-lg text-base-content/80">
                <span :for={{translated, notes} <- @current_translations} class="block">
                  {translated.text}
                  <span :if={notes} class="text-sm text-base-content/50">({notes})</span>
                </span>
                <span :if={@current_translations == []} class="text-base-content/50 italic">
                  No translations yet
                </span>
              </div>

              <p class="text-sm text-base-content/60">How well did you know it?</p>
              <div
                class="flex gap-2 justify-center flex-wrap"
                role="group"
                aria-label="Rate your recall"
              >
                <button
                  phx-click="grade"
                  phx-value-quality="1"
                  class="btn btn-sm btn-outline border-base-content/30 text-base-content hover:bg-base-content hover:text-base-100"
                >
                  1 &middot; Wrong
                </button>
                <button
                  phx-click="grade"
                  phx-value-quality="2"
                  class="btn btn-sm btn-outline border-base-content/30 text-base-content hover:bg-base-content hover:text-base-100"
                >
                  2 &middot; Hard
                </button>
                <button
                  phx-click="grade"
                  phx-value-quality="4"
                  class="btn btn-sm btn-outline border-base-content/30 text-base-content hover:bg-base-content hover:text-base-100"
                >
                  4 &middot; Good
                </button>
                <button phx-click="grade" phx-value-quality="5" class="btn btn-sm btn-primary">
                  5 &middot; Easy
                </button>
              </div>
            </div>
          </div>

          <div
            class="mt-4 w-full bg-base-300 rounded-full h-1.5"
            role="progressbar"
            aria-valuenow={@completed}
            aria-valuemin="0"
            aria-valuemax={@total}
          >
            <div
              class="bg-base-content h-1.5 rounded-full transition-all"
              style={"width: #{if @total > 0, do: round(@completed / @total * 100), else: 0}%"}
            />
          </div>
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
