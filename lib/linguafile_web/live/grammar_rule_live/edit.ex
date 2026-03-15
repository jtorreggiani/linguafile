defmodule LinguafileWeb.GrammarRuleLive.Edit do
  use LinguafileWeb, :live_view

  alias Linguafile.Vocabulary
  alias Linguafile.Vocabulary.GrammarRule

  @impl true
  def mount(params, _session, socket) do
    case params do
      %{"id" => id} ->
        rule = Vocabulary.get_grammar_rule!(id)

        {:ok,
         socket
         |> assign(:page_title, "Edit: #{rule.title}")
         |> assign(:rule, rule)
         |> assign(:form, to_form(Vocabulary.change_grammar_rule(rule)))}

      _ ->
        {:ok,
         socket
         |> assign(:page_title, "New Grammar Rule")
         |> assign(:rule, %GrammarRule{})
         |> assign(:form, to_form(Vocabulary.change_grammar_rule(%GrammarRule{})))}
    end
  end

  @impl true
  def handle_event("validate", %{"grammar_rule" => params}, socket) do
    changeset = Vocabulary.change_grammar_rule(socket.assigns.rule, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"grammar_rule" => params}, socket) do
    save_rule(socket, params)
  end

  defp save_rule(%{assigns: %{rule: %GrammarRule{id: nil}}} = socket, params) do
    case Vocabulary.create_grammar_rule(params) do
      {:ok, rule} ->
        {:noreply,
         socket
         |> put_flash(:info, "Grammar rule created")
         |> push_navigate(to: ~p"/grammar/#{rule}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_rule(socket, params) do
    case Vocabulary.update_grammar_rule(socket.assigns.rule, params) do
      {:ok, rule} ->
        {:noreply,
         socket
         |> put_flash(:info, "Grammar rule updated")
         |> push_navigate(to: ~p"/grammar/#{rule}")}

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
          <.input field={@form[:title]} type="text" label="Title" />
          <.input
            field={@form[:language]}
            type="select"
            label="Language"
            options={[{"Italian", "it"}, {"English", "en"}, {"Spanish", "es"}, {"Mandarin", "zh"}]}
          />
          <.input field={@form[:explanation]} type="textarea" label="Explanation" />
          <.input field={@form[:examples]} type="textarea" label="Examples" />
          <div>
            <.button phx-disable-with="Saving...">Save</.button>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  defp cancel_path(%{rule: %GrammarRule{id: nil}}), do: ~p"/grammar"
  defp cancel_path(%{rule: rule}), do: ~p"/grammar/#{rule}"
end
