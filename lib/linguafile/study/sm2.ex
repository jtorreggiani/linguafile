defmodule Linguafile.Study.SM2 do
  @moduledoc """
  SM-2 spaced repetition algorithm.

  Quality grades:
    0 - Complete blackout
    1 - Wrong, but recognized on reveal
    2 - Wrong, but felt close
    3 - Correct with difficulty
    4 - Correct with hesitation
    5 - Perfect recall
  """

  @min_ease_factor 1.3

  @doc """
  Calculates the next review state given current state and quality grade.

  Returns `{new_ease_factor, new_interval, new_repetitions, next_review_date}`.
  """
  def review(ease_factor, interval, repetitions, quality) when quality in 0..5 do
    new_ef = next_ease_factor(ease_factor, quality)

    cond do
      quality < 3 ->
        {new_ef, 1, 0, Date.add(Date.utc_today(), 1)}

      repetitions == 0 ->
        {new_ef, 1, 1, Date.add(Date.utc_today(), 1)}

      repetitions == 1 ->
        {new_ef, 6, 2, Date.add(Date.utc_today(), 6)}

      true ->
        new_interval = round(interval * new_ef)
        {new_ef, new_interval, repetitions + 1, Date.add(Date.utc_today(), new_interval)}
    end
  end

  defp next_ease_factor(ef, quality) do
    new_ef = ef + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02))
    max(new_ef, @min_ease_factor)
  end
end
