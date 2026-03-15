defmodule Linguafile.Vocabulary do
  import Ecto.Query
  alias Linguafile.Repo

  alias Linguafile.Vocabulary.{
    LexicalEntry,
    Translation,
    Cognate,
    Phrase,
    PhraseTranslation,
    EntryPhrase,
    GrammarRule,
    EntryGrammarRule
  }

  # --- Lexical Entries ---

  @per_page 50

  def list_entries(opts \\ []) do
    page = opts[:page] || 1
    offset = (page - 1) * @per_page

    LexicalEntry
    |> filter_by_language(opts[:language])
    |> order_by([e], asc: e.frequency_rank, asc: e.text)
    |> limit(^@per_page)
    |> offset(^offset)
    |> Repo.all()
  end

  def count_entries(opts \\ []) do
    LexicalEntry
    |> filter_by_language(opts[:language])
    |> Repo.aggregate(:count)
  end

  def get_entry!(id), do: Repo.get!(LexicalEntry, id)

  def search_entries(query, opts \\ []) do
    search = "%#{query}%"

    LexicalEntry
    |> where([e], ilike(e.text, ^search))
    |> filter_by_language(opts[:language])
    |> order_by([e], asc: e.frequency_rank, asc: e.text)
    |> limit(50)
    |> Repo.all()
  end

  def create_entry(attrs) do
    %LexicalEntry{}
    |> LexicalEntry.changeset(attrs)
    |> Repo.insert()
  end

  def update_entry(%LexicalEntry{} = entry, attrs) do
    entry
    |> LexicalEntry.changeset(attrs)
    |> Repo.update()
  end

  def delete_entry(%LexicalEntry{} = entry) do
    Repo.delete(entry)
  end

  def change_entry(%LexicalEntry{} = entry, attrs \\ %{}) do
    LexicalEntry.changeset(entry, attrs)
  end

  defp filter_by_language(query, nil), do: query
  defp filter_by_language(query, lang), do: where(query, [e], e.language == ^lang)

  # --- Translations ---

  def translations_for(%LexicalEntry{id: id}) do
    from(t in Translation,
      where: t.entry_a_id == ^id or t.entry_b_id == ^id,
      preload: [:entry_a, :entry_b]
    )
    |> Repo.all()
    |> Enum.map(fn t ->
      if t.entry_a_id == id, do: {t.entry_b, t.notes}, else: {t.entry_a, t.notes}
    end)
  end

  def create_translation(entry_a_id, entry_b_id, notes \\ nil) do
    {a, b} =
      if entry_a_id < entry_b_id, do: {entry_a_id, entry_b_id}, else: {entry_b_id, entry_a_id}

    %Translation{}
    |> Translation.changeset(%{entry_a_id: a, entry_b_id: b, notes: notes})
    |> Repo.insert()
  end

  # --- Cognates ---

  def cognates_for(%LexicalEntry{id: id}) do
    from(c in Cognate,
      where: c.entry_a_id == ^id or c.entry_b_id == ^id,
      preload: [:entry_a, :entry_b]
    )
    |> Repo.all()
    |> Enum.map(fn c ->
      other = if c.entry_a_id == id, do: c.entry_b, else: c.entry_a
      %{entry: other, cognate_type: c.cognate_type, match_type: c.match_type, notes: c.notes}
    end)
  end

  def create_cognate(entry_a_id, entry_b_id, attrs) do
    {a, b} =
      if entry_a_id < entry_b_id, do: {entry_a_id, entry_b_id}, else: {entry_b_id, entry_a_id}

    %Cognate{}
    |> Cognate.changeset(Map.merge(attrs, %{entry_a_id: a, entry_b_id: b}))
    |> Repo.insert()
  end

  # --- Phrases ---

  def list_phrases(opts \\ []) do
    page = opts[:page] || 1
    offset = (page - 1) * @per_page

    Phrase
    |> filter_by_language(opts[:language])
    |> order_by([p], asc: p.text)
    |> limit(^@per_page)
    |> offset(^offset)
    |> Repo.all()
  end

  def count_phrases(opts \\ []) do
    Phrase
    |> filter_by_language(opts[:language])
    |> Repo.aggregate(:count)
  end

  def search_phrases(query, opts \\ []) do
    search = "%#{query}%"

    Phrase
    |> where([p], ilike(p.text, ^search))
    |> filter_by_language(opts[:language])
    |> order_by([p], asc: p.text)
    |> limit(20)
    |> Repo.all()
  end

  def get_phrase!(id), do: Repo.get!(Phrase, id) |> Repo.preload(:entries)

  def create_phrase(attrs) do
    %Phrase{}
    |> Phrase.changeset(attrs)
    |> Repo.insert()
  end

  def update_phrase(%Phrase{} = phrase, attrs) do
    phrase
    |> Phrase.changeset(attrs)
    |> Repo.update()
  end

  def delete_phrase(%Phrase{} = phrase) do
    Repo.delete(phrase)
  end

  def change_phrase(%Phrase{} = phrase, attrs \\ %{}) do
    Phrase.changeset(phrase, attrs)
  end

  def add_entry_to_phrase(entry_id, phrase_id) do
    %EntryPhrase{}
    |> EntryPhrase.changeset(%{lexical_entry_id: entry_id, phrase_id: phrase_id})
    |> Repo.insert()
  end

  def remove_entry_from_phrase(entry_id, phrase_id) do
    from(ep in EntryPhrase,
      where: ep.lexical_entry_id == ^entry_id and ep.phrase_id == ^phrase_id
    )
    |> Repo.delete_all()
  end

  # --- Phrase Translations ---

  def phrase_translations_for(%Phrase{id: id}) do
    from(pt in PhraseTranslation,
      where: pt.phrase_a_id == ^id or pt.phrase_b_id == ^id,
      preload: [:phrase_a, :phrase_b]
    )
    |> Repo.all()
    |> Enum.map(fn pt ->
      if pt.phrase_a_id == id, do: {pt.phrase_b, pt.notes}, else: {pt.phrase_a, pt.notes}
    end)
  end

  def create_phrase_translation(phrase_a_id, phrase_b_id, notes \\ nil) do
    {a, b} =
      if phrase_a_id < phrase_b_id,
        do: {phrase_a_id, phrase_b_id},
        else: {phrase_b_id, phrase_a_id}

    %PhraseTranslation{}
    |> PhraseTranslation.changeset(%{phrase_a_id: a, phrase_b_id: b, notes: notes})
    |> Repo.insert()
  end

  def remove_phrase_translation(phrase_a_id, phrase_b_id) do
    {a, b} =
      if phrase_a_id < phrase_b_id,
        do: {phrase_a_id, phrase_b_id},
        else: {phrase_b_id, phrase_a_id}

    from(pt in PhraseTranslation,
      where: pt.phrase_a_id == ^a and pt.phrase_b_id == ^b
    )
    |> Repo.delete_all()
  end

  # --- Grammar Rules ---

  def list_grammar_rules(opts \\ []) do
    GrammarRule
    |> filter_by_language(opts[:language])
    |> order_by([g], asc: g.title)
    |> Repo.all()
  end

  def get_grammar_rule!(id), do: Repo.get!(GrammarRule, id) |> Repo.preload(:entries)

  def create_grammar_rule(attrs) do
    %GrammarRule{}
    |> GrammarRule.changeset(attrs)
    |> Repo.insert()
  end

  def update_grammar_rule(%GrammarRule{} = rule, attrs) do
    rule
    |> GrammarRule.changeset(attrs)
    |> Repo.update()
  end

  def delete_grammar_rule(%GrammarRule{} = rule) do
    Repo.delete(rule)
  end

  def change_grammar_rule(%GrammarRule{} = rule, attrs \\ %{}) do
    GrammarRule.changeset(rule, attrs)
  end

  def add_entry_to_grammar_rule(entry_id, rule_id) do
    %EntryGrammarRule{}
    |> EntryGrammarRule.changeset(%{lexical_entry_id: entry_id, grammar_rule_id: rule_id})
    |> Repo.insert()
  end

  def remove_entry_from_grammar_rule(entry_id, rule_id) do
    from(egr in EntryGrammarRule,
      where: egr.lexical_entry_id == ^entry_id and egr.grammar_rule_id == ^rule_id
    )
    |> Repo.delete_all()
  end
end
