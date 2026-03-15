defmodule LinguafileWeb.EntryLive.Edit do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary
  alias Linguafile.Vocabulary.LexicalEntry

  @impl true
  def mount(params, _session, socket) do
    case params do
      %{"id" => id} ->
        entry = Vocabulary.get_entry!(id)

        {:ok,
         socket
         |> assign(:page_title, "Edit: #{entry.text}")
         |> assign(:entry, entry)
         |> assign(:form, to_form(Vocabulary.change_entry(entry)))}

      _ ->
        {:ok,
         socket
         |> assign(:page_title, "New Entry")
         |> assign(:entry, %LexicalEntry{})
         |> assign(:form, to_form(Vocabulary.change_entry(%LexicalEntry{})))}
    end
  end

  @impl true
  def handle_event("validate", %{"lexical_entry" => params}, socket) do
    changeset = Vocabulary.change_entry(socket.assigns.entry, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"lexical_entry" => params}, socket) do
    save_entry(socket, params)
  end

  defp save_entry(%{assigns: %{entry: %LexicalEntry{id: nil}}} = socket, params) do
    case Vocabulary.create_entry(params) do
      {:ok, entry} ->
        {:noreply,
         socket
         |> put_flash(:info, "Entry created")
         |> push_navigate(to: ~p"/entries/#{entry}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_entry(socket, params) do
    case Vocabulary.update_entry(socket.assigns.entry, params) do
      {:ok, entry} ->
        {:noreply,
         socket
         |> put_flash(:info, "Entry updated")
         |> push_navigate(to: ~p"/entries/#{entry}")}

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
          <.input field={@form[:text]} type="text" label="Word" />
          <.input
            field={@form[:language]}
            type="select"
            label="Language"
            options={[{"Italian", "it"}, {"English", "en"}, {"Spanish", "es"}, {"Mandarin", "zh"}]}
          />
          <.input
            field={@form[:part_of_speech]}
            type="select"
            label="Part of Speech"
            prompt="Select..."
            options={
              ~w(noun verb adjective adverb preposition pronoun conjunction article interjection)
            }
          />
          <.input field={@form[:notes]} type="textarea" label="Notes" />
          <.input field={@form[:frequency_rank]} type="number" label="Frequency Rank" />
          <div>
            <.button phx-disable-with="Saving...">Save</.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  defp cancel_path(%{entry: %LexicalEntry{id: nil}}), do: ~p"/entries"
  defp cancel_path(%{entry: entry}), do: ~p"/entries/#{entry}"
end
