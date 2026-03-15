defmodule Linguafile.VocabularyTest do
  use Linguafile.DataCase, async: true

  alias Linguafile.Vocabulary
  import Linguafile.Fixtures

  describe "lexical entries" do
    test "create_entry/1 with valid data" do
      assert {:ok, entry} = Vocabulary.create_entry(%{text: "casa", language: "it"})
      assert entry.text == "casa"
      assert entry.language == "it"
    end

    test "create_entry/1 validates required fields" do
      assert {:error, changeset} = Vocabulary.create_entry(%{})
      assert %{text: ["can't be blank"], language: ["can't be blank"]} = errors_on(changeset)
    end

    test "create_entry/1 enforces unique constraint" do
      entry_fixture(%{text: "casa", language: "it", part_of_speech: "noun"})

      assert {:error, changeset} =
               Vocabulary.create_entry(%{text: "casa", language: "it", part_of_speech: "noun"})

      assert %{text: ["has already been taken"]} = errors_on(changeset)
    end

    test "list_entries/0 returns all entries" do
      entry = entry_fixture()
      assert Vocabulary.list_entries() |> Enum.map(& &1.id) |> Enum.member?(entry.id)
    end

    test "list_entries/1 filters by language" do
      it = entry_fixture(%{text: "casa", language: "it"})
      _en = entry_fixture(%{text: "house", language: "en"})

      results = Vocabulary.list_entries(language: "it")
      assert Enum.all?(results, &(&1.language == "it"))
      assert Enum.any?(results, &(&1.id == it.id))
    end

    test "get_entry!/1 returns the entry" do
      entry = entry_fixture()
      assert Vocabulary.get_entry!(entry.id).id == entry.id
    end

    test "update_entry/2 updates the entry" do
      entry = entry_fixture()
      assert {:ok, updated} = Vocabulary.update_entry(entry, %{notes: "a dwelling"})
      assert updated.notes == "a dwelling"
    end

    test "delete_entry/1 deletes the entry" do
      entry = entry_fixture()
      assert {:ok, _} = Vocabulary.delete_entry(entry)
      assert_raise Ecto.NoResultsError, fn -> Vocabulary.get_entry!(entry.id) end
    end

    test "search_entries/1 finds by text" do
      entry_fixture(%{text: "mangiare", language: "it"})
      results = Vocabulary.search_entries("mangi")
      assert length(results) >= 1
      assert Enum.any?(results, &(&1.text == "mangiare"))
    end

    test "search_entries/2 filters by language" do
      entry_fixture(%{text: "test_word", language: "it"})
      entry_fixture(%{text: "test_word", language: "en"})

      results = Vocabulary.search_entries("test_word", language: "it")
      assert Enum.all?(results, &(&1.language == "it"))
    end
  end

  describe "translations" do
    test "create_translation/3 links two entries" do
      it = entry_fixture(%{text: "casa", language: "it"})
      en = entry_fixture(%{text: "house", language: "en"})

      assert {:ok, _translation} = Vocabulary.create_translation(it.id, en.id, "home/house")
    end

    test "translations_for/1 returns linked entries" do
      it = entry_fixture(%{text: "gatto", language: "it"})
      en = entry_fixture(%{text: "cat", language: "en"})
      Vocabulary.create_translation(it.id, en.id, "cat")

      translations = Vocabulary.translations_for(it)
      assert length(translations) == 1
      assert {translated, _notes} = hd(translations)
      assert translated.text == "cat"
    end

    test "translations_for/1 works from either direction" do
      it = entry_fixture(%{text: "libro", language: "it"})
      en = entry_fixture(%{text: "book", language: "en"})
      Vocabulary.create_translation(it.id, en.id)

      assert length(Vocabulary.translations_for(it)) == 1
      assert length(Vocabulary.translations_for(en)) == 1
    end
  end

  describe "cognates" do
    test "create_cognate/3 links two entries with type" do
      it = entry_fixture(%{text: "parte", language: "it"})
      en = entry_fixture(%{text: "part", language: "en"})

      assert {:ok, _cognate} =
               Vocabulary.create_cognate(it.id, en.id, %{
                 cognate_type: "true_cognate",
                 match_type: "stem_heuristic"
               })
    end

    test "create_cognate/3 validates cognate_type" do
      it = entry_fixture(%{text: "a", language: "it"})
      en = entry_fixture(%{text: "b", language: "en"})

      assert {:error, changeset} =
               Vocabulary.create_cognate(it.id, en.id, %{cognate_type: "invalid"})

      assert %{cognate_type: ["is invalid"]} = errors_on(changeset)
    end

    test "cognates_for/1 returns cognate info" do
      it = entry_fixture(%{text: "parte", language: "it"})
      en = entry_fixture(%{text: "part", language: "en"})
      Vocabulary.create_cognate(it.id, en.id, %{cognate_type: "true_cognate"})

      cognates = Vocabulary.cognates_for(it)
      assert length(cognates) == 1
      assert hd(cognates).cognate_type == "true_cognate"
      assert hd(cognates).entry.text == "part"
    end
  end
end
