defmodule Linguafile.Study.SM2Test do
  use ExUnit.Case, async: true

  alias Linguafile.Study.SM2

  test "first correct review gives interval of 1" do
    {_ef, interval, reps, _date} = SM2.review(2.5, 0, 0, 4)
    assert interval == 1
    assert reps == 1
  end

  test "second correct review gives interval of 6" do
    {_ef, interval, reps, _date} = SM2.review(2.5, 1, 1, 4)
    assert interval == 6
    assert reps == 2
  end

  test "third correct review multiplies by ease factor" do
    {_ef, interval, reps, _date} = SM2.review(2.5, 6, 2, 4)
    assert interval == 15
    assert reps == 3
  end

  test "incorrect answer resets repetitions" do
    {_ef, interval, reps, _date} = SM2.review(2.5, 15, 3, 1)
    assert interval == 1
    assert reps == 0
  end

  test "ease factor doesn't go below 1.3" do
    {ef, _interval, _reps, _date} = SM2.review(1.3, 1, 1, 0)
    assert ef >= 1.3
  end

  test "perfect answer increases ease factor" do
    {ef, _interval, _reps, _date} = SM2.review(2.5, 1, 1, 5)
    assert ef > 2.5
  end

  test "next review date is in the future" do
    {_ef, _interval, _reps, date} = SM2.review(2.5, 0, 0, 4)
    assert Date.compare(date, Date.utc_today()) in [:gt, :eq]
  end
end
