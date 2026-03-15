defmodule Linguafile.Study do
  import Ecto.Query
  alias Linguafile.Repo
  alias Linguafile.Study.{ReviewGroup, EntryReviewGroup, EntryProgress, Review, SM2}
  alias Linguafile.Vocabulary.LexicalEntry

  # --- Review Groups ---

  def list_review_groups do
    ReviewGroup
    |> order_by([g], asc: g.name)
    |> Repo.all()
  end

  def get_review_group!(id), do: Repo.get!(ReviewGroup, id) |> Repo.preload(:entries)

  def create_review_group(attrs) do
    %ReviewGroup{}
    |> ReviewGroup.changeset(attrs)
    |> Repo.insert()
  end

  def update_review_group(%ReviewGroup{} = group, attrs) do
    group
    |> ReviewGroup.changeset(attrs)
    |> Repo.update()
  end

  def delete_review_group(%ReviewGroup{} = group) do
    Repo.delete(group)
  end

  def change_review_group(%ReviewGroup{} = group, attrs \\ %{}) do
    ReviewGroup.changeset(group, attrs)
  end

  def add_entry_to_group(entry_id, group_id) do
    %EntryReviewGroup{}
    |> EntryReviewGroup.changeset(%{lexical_entry_id: entry_id, review_group_id: group_id})
    |> Repo.insert()
  end

  def remove_entry_from_group(entry_id, group_id) do
    from(erg in EntryReviewGroup,
      where: erg.lexical_entry_id == ^entry_id and erg.review_group_id == ^group_id
    )
    |> Repo.delete_all()
  end

  def entry_count_for_group(group_id) do
    from(erg in EntryReviewGroup, where: erg.review_group_id == ^group_id)
    |> Repo.aggregate(:count)
  end

  # --- Entry Progress & Reviews ---

  def get_or_create_progress(entry_id) do
    case Repo.get_by(EntryProgress, lexical_entry_id: entry_id) do
      nil ->
        %EntryProgress{}
        |> EntryProgress.changeset(%{lexical_entry_id: entry_id})
        |> Repo.insert!()

      progress ->
        progress
    end
  end

  def record_review(entry_id, direction, correct) do
    quality = if correct, do: 4, else: 1
    record_review_with_quality(entry_id, direction, correct, quality)
  end

  def record_review_with_quality(entry_id, direction, correct, quality) do
    # Log the review
    %Review{}
    |> Review.changeset(%{
      lexical_entry_id: entry_id,
      direction: direction,
      correct: correct,
      reviewed_at: DateTime.utc_now()
    })
    |> Repo.insert!()

    # Update spaced repetition state
    progress = get_or_create_progress(entry_id)

    {new_ef, new_interval, new_reps, next_date} =
      SM2.review(progress.ease_factor, progress.interval, progress.repetitions, quality)

    progress
    |> EntryProgress.changeset(%{
      ease_factor: new_ef,
      interval: new_interval,
      repetitions: new_reps,
      next_review_date: next_date
    })
    |> Repo.update!()
  end

  def entries_due_for_review(opts \\ []) do
    today = Date.utc_today()

    query =
      from(e in LexicalEntry,
        left_join: p in EntryProgress,
        on: p.lexical_entry_id == e.id,
        where: is_nil(p.id) or p.next_review_date <= ^today,
        order_by: [asc: e.frequency_rank, asc: e.text],
        select: e
      )

    query =
      case opts[:group_id] do
        nil ->
          query

        group_id ->
          from(e in query,
            join: erg in EntryReviewGroup,
            on: erg.lexical_entry_id == e.id and erg.review_group_id == ^group_id
          )
      end

    query
    |> limit(^(opts[:limit] || 20))
    |> Repo.all()
  end

  def review_stats_for_entry(entry_id) do
    total = Repo.aggregate(from(r in Review, where: r.lexical_entry_id == ^entry_id), :count)

    correct =
      Repo.aggregate(
        from(r in Review, where: r.lexical_entry_id == ^entry_id and r.correct == true),
        :count
      )

    last_reviewed =
      Repo.one(
        from(r in Review,
          where: r.lexical_entry_id == ^entry_id,
          order_by: [desc: r.reviewed_at],
          limit: 1,
          select: r.reviewed_at
        )
      )

    progress = Repo.get_by(EntryProgress, lexical_entry_id: entry_id)

    %{
      total_reviews: total,
      correct_reviews: correct,
      accuracy: if(total > 0, do: round(correct / total * 100), else: 0),
      last_reviewed: last_reviewed,
      progress: progress
    }
  end

  # --- Dashboard Stats ---

  def dashboard_stats(opts \\ []) do
    entry_query =
      case opts[:language] do
        nil -> LexicalEntry
        lang -> from(e in LexicalEntry, where: e.language == ^lang)
      end

    total_entries = Repo.aggregate(entry_query, :count)

    reviewed_entry_ids =
      from(r in Review, select: r.lexical_entry_id, distinct: true)

    entries_reviewed =
      from(e in entry_query, where: e.id in subquery(reviewed_entry_ids))
      |> Repo.aggregate(:count)

    today = Date.utc_today()

    due_today =
      from(e in entry_query,
        left_join: p in EntryProgress,
        on: p.lexical_entry_id == e.id,
        where: is_nil(p.id) or p.next_review_date <= ^today
      )
      |> Repo.aggregate(:count)

    total_reviews = Repo.aggregate(Review, :count)

    reviews_today =
      from(r in Review, where: fragment("?::date", r.reviewed_at) == ^today)
      |> Repo.aggregate(:count)

    %{
      total_entries: total_entries,
      entries_reviewed: entries_reviewed,
      due_today: due_today,
      total_reviews: total_reviews,
      reviews_today: reviews_today
    }
  end

  def recent_activity(limit \\ 10) do
    from(r in Review,
      join: e in LexicalEntry,
      on: e.id == r.lexical_entry_id,
      order_by: [desc: r.reviewed_at],
      limit: ^limit,
      select: %{
        entry_text: e.text,
        entry_language: e.language,
        entry_id: e.id,
        direction: r.direction,
        correct: r.correct,
        reviewed_at: r.reviewed_at
      }
    )
    |> Repo.all()
  end
end
