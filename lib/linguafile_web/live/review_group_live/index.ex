defmodule LinguafileWeb.ReviewGroupLive.Index do
  use LinguafileWeb, :live_view

  alias Linguafile.Study

  @impl true
  def mount(_params, _session, socket) do
    groups = Study.list_review_groups()

    groups_with_counts =
      Enum.map(groups, fn g ->
        Map.put(g, :entry_count, Study.entry_count_for_group(g.id))
      end)

    {:ok,
     socket
     |> assign(:page_title, "Review Groups")
     |> stream(:groups, groups_with_counts)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    group = Study.get_review_group!(id)
    {:ok, _} = Study.delete_review_group(group)
    {:noreply, stream_delete(socket, :groups, group)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          Review Groups
          <:actions>
            <.link navigate={~p"/groups/new"}>
              <.button>New Group</.button>
            </.link>
          </:actions>
        </.header>

        <.table id="groups" rows={@streams.groups}>
          <:col :let={{_id, group}} label="Name">{group.name}</:col>
          <:col :let={{_id, group}} label="Description">{group.description || "—"}</:col>
          <:col :let={{_id, group}} label="Words">{group.entry_count}</:col>
          <:action :let={{_id, group}}>
            <.link navigate={~p"/groups/#{group}"}>View</.link>
          </:action>
          <:action :let={{_id, group}}>
            <.link navigate={~p"/groups/#{group}/edit"}>Edit</.link>
          </:action>
          <:action :let={{_id, group}}>
            <.link navigate={~p"/review/#{group}"}>Review</.link>
          </:action>
          <:action :let={{_id, group}}>
            <.link
              phx-click={JS.push("delete", value: %{id: group.id})}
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
