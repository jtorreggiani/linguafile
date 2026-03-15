defmodule Linguafile.StudyTest do
  use Linguafile.DataCase, async: true

  alias Linguafile.Study
  import Linguafile.Fixtures

  describe "review groups" do
    test "create and list groups" do
      {:ok, group} = Study.create_review_group(%{name: "Test Group"})
      assert group.name == "Test Group"
      assert Enum.any?(Study.list_review_groups(), &(&1.id == group.id))
    end

    test "add and remove entries from group" do
      {:ok, group} = Study.create_review_group(%{name: "My Group"})
      entry = entry_fixture(%{text: "prova", language: "it"})

      {:ok, _} = Study.add_entry_to_group(entry.id, group.id)
      assert Study.entry_count_for_group(group.id) == 1

      group = Study.get_review_group!(group.id)
      assert length(group.entries) == 1

      Study.remove_entry_from_group(entry.id, group.id)
      assert Study.entry_count_for_group(group.id) == 0
    end

    test "enforces unique group name" do
      {:ok, _} = Study.create_review_group(%{name: "Unique Name"})
      assert {:error, changeset} = Study.create_review_group(%{name: "Unique Name"})
      assert %{name: ["has already been taken"]} = errors_on(changeset)
    end
  end

  describe "reviews and progress" do
    test "record_review creates review and progress" do
      entry = entry_fixture(%{text: "studiare", language: "it"})

      progress = Study.record_review(entry.id, "it→en", true)
      assert progress.repetitions == 1
      assert progress.interval == 1
      assert progress.next_review_date != nil
    end

    test "record_review_with_quality uses SM2 grades" do
      entry = entry_fixture(%{text: "leggere", language: "it"})

      progress = Study.record_review_with_quality(entry.id, "it→en", true, 5)
      assert progress.repetitions == 1
      assert progress.ease_factor > 2.5
    end

    test "incorrect review resets progress" do
      entry = entry_fixture(%{text: "scrivere", language: "it"})

      Study.record_review(entry.id, "it→en", true)
      progress = Study.record_review(entry.id, "it→en", false)
      assert progress.repetitions == 0
    end

    test "review_stats_for_entry returns stats" do
      entry = entry_fixture(%{text: "contare", language: "it"})
      Study.record_review(entry.id, "it→en", true)
      Study.record_review(entry.id, "it→en", false)

      stats = Study.review_stats_for_entry(entry.id)
      assert stats.total_reviews == 2
      assert stats.correct_reviews == 1
      assert stats.accuracy == 50
      assert stats.last_reviewed != nil
    end
  end

  describe "entries due for review" do
    test "new entries are due for review" do
      entry = entry_fixture(%{text: "nuovo", language: "it"})
      due = Study.entries_due_for_review()
      assert Enum.any?(due, &(&1.id == entry.id))
    end

    test "scoped to group" do
      {:ok, group} = Study.create_review_group(%{name: "Scoped"})
      entry = entry_fixture(%{text: "gruppo", language: "it"})
      other = entry_fixture(%{text: "altro", language: "it"})

      Study.add_entry_to_group(entry.id, group.id)

      due = Study.entries_due_for_review(group_id: group.id)
      assert Enum.any?(due, &(&1.id == entry.id))
      refute Enum.any?(due, &(&1.id == other.id))
    end
  end

  describe "dashboard_stats" do
    test "returns stats" do
      stats = Study.dashboard_stats()
      assert is_integer(stats.total_entries)
      assert is_integer(stats.entries_reviewed)
      assert is_integer(stats.total_reviews)
    end
  end
end
