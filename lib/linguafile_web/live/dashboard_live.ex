defmodule LinguafileWeb.DashboardLive do
  use LinguafileWeb, :live_view

  alias Linguafile.Study

  @impl true
  def mount(_params, _session, socket) do
    stats = Study.dashboard_stats()
    groups = Study.list_review_groups()

    groups_with_counts =
      Enum.map(groups, fn g ->
        Map.put(g, :entry_count, Study.entry_count_for_group(g.id))
      end)

    activity = Study.recent_activity()

    {:ok,
     socket
     |> assign(:page_title, "Dashboard")
     |> assign(:stats, stats)
     |> assign(:groups, groups_with_counts)
     |> assign(:activity, activity)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          Dashboard
          <:actions>
            <.link navigate={~p"/review"}>
              <.button>Start Review</.button>
            </.link>
          </:actions>
        </.header>

        <div class="grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-5">
          <div class="border border-base-300 rounded-lg p-4 text-center bg-base-200/50">
            <p class="text-2xl font-bold text-base-content">{@stats.total_entries}</p>
            <p class="text-sm text-base-content/60">Total Words</p>
          </div>
          <div class="border border-base-300 rounded-lg p-4 text-center bg-base-200/50">
            <p class="text-2xl font-bold text-base-content">{@stats.entries_reviewed}</p>
            <p class="text-sm text-base-content/60">Words Reviewed</p>
          </div>
          <div class="border border-base-300 rounded-lg p-4 text-center bg-base-200/50">
            <p class="text-2xl font-bold text-base-content">{@stats.due_today}</p>
            <p class="text-sm text-base-content/60">Due Today</p>
          </div>
          <div class="border border-base-300 rounded-lg p-4 text-center bg-base-200/50">
            <p class="text-2xl font-bold text-base-content">{@stats.total_reviews}</p>
            <p class="text-sm text-base-content/60">Total Reviews</p>
          </div>
          <div class="border border-base-300 rounded-lg p-4 text-center bg-base-200/50">
            <p class="text-2xl font-bold text-base-content">{@stats.reviews_today}</p>
            <p class="text-sm text-base-content/60">Reviews Today</p>
          </div>
        </div>

        <div :if={@groups != []} class="space-y-3">
          <h2 class="text-lg font-semibold text-base-content">Review Groups</h2>
          <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div
              :for={group <- @groups}
              class="border border-base-300 rounded-lg p-4 flex items-center justify-between bg-base-200/50"
            >
              <div>
                <.link
                  navigate={~p"/groups/#{group}"}
                  class="font-medium underline underline-offset-2 text-base-content hover:text-base-content/80"
                >
                  {group.name}
                </.link>
                <p class="text-sm text-base-content/60">{group.entry_count} words</p>
              </div>
              <.link navigate={~p"/review/#{group}"}>
                <.button>Review</.button>
              </.link>
            </div>
          </div>
        </div>

        <div :if={@activity != []} class="space-y-3">
          <h2 class="text-lg font-semibold text-base-content">Recent Activity</h2>
          <.table id="activity" rows={Enum.with_index(@activity)}>
            <:col :let={{item, _idx}} label="Word">
              <.link
                navigate={~p"/entries/#{item.entry_id}"}
                class="underline underline-offset-2 text-base-content hover:text-base-content/80"
              >
                {item.entry_text}
              </.link>
            </:col>
            <:col :let={{item, _idx}} label="Direction">{item.direction}</:col>
            <:col :let={{item, _idx}} label="Result">
              <span class={
                if item.correct, do: "font-medium", else: "font-medium text-base-content/60"
              }>
                {if item.correct, do: "Correct", else: "Wrong"}
              </span>
            </:col>
            <:col :let={{item, _idx}} label="When">
              {Calendar.strftime(item.reviewed_at, "%Y-%m-%d %H:%M")}
            </:col>
          </.table>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
