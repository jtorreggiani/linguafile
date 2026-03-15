defmodule Linguafile.Fixtures do
  alias Linguafile.Repo
  alias Linguafile.Vocabulary.{LexicalEntry, Translation, Cognate, Phrase}
  alias Linguafile.Study.ReviewGroup

  def entry_fixture(attrs \\ %{}) do
    {:ok, entry} =
      %LexicalEntry{}
      |> LexicalEntry.changeset(
        Map.merge(
          %{
            text: "casa#{System.unique_integer([:positive])}",
            language: "it",
            part_of_speech: "noun"
          },
          attrs
        )
      )
      |> Repo.insert()

    entry
  end

  def translation_fixture(entry_a, entry_b, notes \\ nil) do
    {a_id, b_id} =
      if entry_a.id < entry_b.id,
        do: {entry_a.id, entry_b.id},
        else: {entry_b.id, entry_a.id}

    Repo.insert!(%Translation{entry_a_id: a_id, entry_b_id: b_id, notes: notes})
  end

  def cognate_fixture(entry_a, entry_b, attrs \\ %{}) do
    {a_id, b_id} =
      if entry_a.id < entry_b.id,
        do: {entry_a.id, entry_b.id},
        else: {entry_b.id, entry_a.id}

    Repo.insert!(%Cognate{
      entry_a_id: a_id,
      entry_b_id: b_id,
      cognate_type: Map.get(attrs, :cognate_type, "true_cognate"),
      match_type: Map.get(attrs, :match_type, "exact"),
      notes: Map.get(attrs, :notes)
    })
  end

  def phrase_fixture(attrs \\ %{}) do
    {:ok, phrase} =
      %Phrase{}
      |> Phrase.changeset(
        Map.merge(
          %{
            text: "frase#{System.unique_integer([:positive])}",
            language: "it"
          },
          attrs
        )
      )
      |> Repo.insert()

    phrase
  end

  def review_group_fixture(attrs \\ %{}) do
    {:ok, group} =
      %ReviewGroup{}
      |> ReviewGroup.changeset(
        Map.merge(
          %{name: "group#{System.unique_integer([:positive])}"},
          attrs
        )
      )
      |> Repo.insert()

    group
  end
end
