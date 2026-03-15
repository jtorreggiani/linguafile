defmodule LinguafileWeb.PhraseLive.Edit do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary
  alias Linguafile.Vocabulary.Phrase

  @impl true
  def mount(params, _session, socket) do
    case params do
      %{"id" => id} ->
        phrase = Vocabulary.get_phrase!(id)

        {:ok,
         socket
         |> assign(:page_title, "Edit: #{phrase.text}")
         |> assign(:phrase, phrase)
         |> assign(:form, to_form(Vocabulary.change_phrase(phrase)))}

      _ ->
        {:ok,
         socket
         |> assign(:page_title, "New Phrase")
         |> assign(:phrase, %Phrase{})
         |> assign(:form, to_form(Vocabulary.change_phrase(%Phrase{})))}
    end
  end

  @impl true
  def handle_event("validate", %{"phrase" => params}, socket) do
    changeset = Vocabulary.change_phrase(socket.assigns.phrase, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"phrase" => params}, socket) do
    save_phrase(socket, params)
  end

  defp save_phrase(%{assigns: %{phrase: %Phrase{id: nil}}} = socket, params) do
    case Vocabulary.create_phrase(params) do
      {:ok, phrase} ->
        {:noreply,
         socket
         |> put_flash(:info, "Phrase created")
         |> push_navigate(to: ~p"/phrases/#{phrase}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_phrase(socket, params) do
    case Vocabulary.update_phrase(socket.assigns.phrase, params) do
      {:ok, phrase} ->
        {:noreply,
         socket
         |> put_flash(:info, "Phrase updated")
         |> push_navigate(to: ~p"/phrases/#{phrase}")}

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
          <.input field={@form[:text]} type="text" label="Phrase" />
          <.input
            field={@form[:language]}
            type="select"
            label="Language"
            options={[{"Italian", "it"}, {"English", "en"}, {"Spanish", "es"}, {"Mandarin", "zh"}]}
          />
          <.input field={@form[:notes]} type="textarea" label="Notes" />
          <div>
            <.button phx-disable-with="Saving...">Save</.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  defp cancel_path(%{phrase: %Phrase{id: nil}}), do: ~p"/phrases"
  defp cancel_path(%{phrase: phrase}), do: ~p"/phrases/#{phrase}"
end
