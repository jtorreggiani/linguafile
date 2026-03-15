import Ecto.Query
alias Linguafile.Repo
alias Linguafile.Vocabulary.{LexicalEntry, Translation, Cognate}

italian_dir = Path.expand("../../../italian", __DIR__)

# --- Import top 10000 Italian words ---
italian_words_path = Path.join(italian_dir, "top-10000-italian-words.json")

if File.exists?(italian_words_path) do
  IO.puts("Importing Italian words...")

  italian_words_path
  |> File.read!()
  |> Jason.decode!()
  |> Enum.each(fn %{"word" => word, "rank" => rank} ->
    Repo.insert!(
      %LexicalEntry{text: word, language: "it", frequency_rank: rank},
      on_conflict: {:replace, [:frequency_rank, :updated_at]},
      conflict_target: [:text, :language, :part_of_speech]
    )
  end)

  IO.puts("Italian words imported.")
end

# --- Import top 10000 English words ---
english_words_path = Path.join(italian_dir, "top-10000-english-words.json")

if File.exists?(english_words_path) do
  IO.puts("Importing English words...")

  english_words_path
  |> File.read!()
  |> Jason.decode!()
  |> Enum.each(fn %{"word" => word, "rank" => rank} ->
    Repo.insert!(
      %LexicalEntry{text: word, language: "en", frequency_rank: rank},
      on_conflict: {:replace, [:frequency_rank, :updated_at]},
      conflict_target: [:text, :language, :part_of_speech]
    )
  end)

  IO.puts("English words imported.")
end

# --- Import unique Italian words (no English cognate match) ---
unique_italian_path = Path.join(italian_dir, "unique_italian.json")

if File.exists?(unique_italian_path) do
  IO.puts("Importing unique Italian words...")

  unique_italian_path
  |> File.read!()
  |> Jason.decode!()
  |> Enum.each(fn %{"word" => word, "rank" => rank} ->
    Repo.insert!(
      %LexicalEntry{text: word, language: "it", frequency_rank: rank},
      on_conflict: {:replace, [:frequency_rank, :updated_at]},
      conflict_target: [:text, :language, :part_of_speech]
    )
  end)

  IO.puts("Unique Italian words imported.")
end

# --- Import cognate classifications (creates translations + cognates) ---
cognates_path = Path.join(italian_dir, "cognate_classifications.json")

if File.exists?(cognates_path) do
  IO.puts("Importing cognate classifications...")

  cognates_path
  |> File.read!()
  |> Jason.decode!()
  |> Enum.each(fn item ->
    italian_text = item["word"]
    english_text = item["english_match"]
    translation_text = item["translation"]
    category = item["category"]
    match_type = item["match_type"]
    note = item["note"]
    rank = item["rank"]

    # Find or create Italian entry
    italian_entry =
      case Repo.one(
             from(e in LexicalEntry,
               where: e.text == ^italian_text and e.language == "it" and is_nil(e.part_of_speech)
             )
           ) do
        nil ->
          Repo.insert!(%LexicalEntry{
            text: italian_text,
            language: "it",
            frequency_rank: rank
          })

        existing ->
          existing
      end

    # Find or create English entry
    english_entry =
      case Repo.one(
             from(e in LexicalEntry,
               where: e.text == ^english_text and e.language == "en" and is_nil(e.part_of_speech)
             )
           ) do
        nil ->
          Repo.insert!(%LexicalEntry{text: english_text, language: "en"})

        existing ->
          existing
      end

    # Create translation link (normalize order: smaller id first)
    {a_id, b_id} =
      if italian_entry.id < english_entry.id,
        do: {italian_entry.id, english_entry.id},
        else: {english_entry.id, italian_entry.id}

    Repo.insert!(
      %Translation{entry_a_id: a_id, entry_b_id: b_id, notes: translation_text},
      on_conflict: {:replace, [:notes, :updated_at]},
      conflict_target: [:entry_a_id, :entry_b_id]
    )

    # Create cognate link
    Repo.insert!(
      %Cognate{
        entry_a_id: a_id,
        entry_b_id: b_id,
        cognate_type: category,
        match_type: match_type,
        notes: note
      },
      on_conflict: {:replace, [:cognate_type, :match_type, :notes, :updated_at]},
      conflict_target: [:entry_a_id, :entry_b_id]
    )
  end)

  IO.puts("Cognate classifications imported.")
end

IO.puts("Seeding complete!")
