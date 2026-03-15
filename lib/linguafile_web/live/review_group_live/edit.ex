defmodule LinguafileWeb.ReviewGroupLive.Edit do
  use LinguafileWeb, :live_view

  alias Linguafile.Study
  alias Linguafile.Study.ReviewGroup

  @impl true
  def mount(params, _session, socket) do
    case params do
      %{"id" => id} ->
        group = Study.get_review_group!(id)

        {:ok,
         socket
         |> assign(:page_title, "Edit: #{group.name}")
         |> assign(:group, group)
         |> assign(:form, to_form(Study.change_review_group(group)))}

      _ ->
        {:ok,
         socket
         |> assign(:page_title, "New Group")
         |> assign(:group, %ReviewGroup{})
         |> assign(:form, to_form(Study.change_review_group(%ReviewGroup{})))}
    end
  end

  @impl true
  def handle_event("validate", %{"review_group" => params}, socket) do
    changeset = Study.change_review_group(socket.assigns.group, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"review_group" => params}, socket) do
    save_group(socket, params)
  end

  defp save_group(%{assigns: %{group: %ReviewGroup{id: nil}}} = socket, params) do
    case Study.create_review_group(params) do
      {:ok, group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Group created")
         |> push_navigate(to: ~p"/groups/#{group}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_group(socket, params) do
    case Study.update_review_group(socket.assigns.group, params) do
      {:ok, group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Group updated")
         |> push_navigate(to: ~p"/groups/#{group}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="space-y-6">
        <.header>
          {@page_title}
          <:actions>
            <.link navigate={cancel_path(assigns)}>
              <.button>Cancel</.button>
            </.link>
          </:actions>
        </.header>

        <.form for={@form} phx-change="validate" phx-submit="save" class="space-y-4">
          <.input field={@form[:name]} type="text" label="Name" />
          <.input field={@form[:description]} type="textarea" label="Description" />
          <div>
            <.button phx-disable-with="Saving...">Save</.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  defp cancel_path(%{group: %ReviewGroup{id: nil}}), do: ~p"/groups"
  defp cancel_path(%{group: group}), do: ~p"/groups/#{group}"
end
