require "test_helper"

class UserStatisticsServiceTest < ActiveSupport::TestCase
  def setup
    @user = users(:alice)
    @quiz1 = quizzes(:agent_fundamentals)
    @quiz2 = quizzes(:prompt_engineering)
  end

  test "aggregate_statistics returns zero for user with no attempts" do
    bob = users(:bob)
    service = UserStatisticsService.new(bob)
    stats = service.aggregate_statistics

    assert_equal 0, stats[:total_attempts]
    assert_equal 0.0, stats[:average_score]
    assert_equal 0, stats[:quizzes_taken]
  end

  test "aggregate_statistics calculates correct average" do
    # Create completed attempts with different scores
    attempt1 = QuizAttempt.create!(
      user: @user,
      quiz: @quiz1,
      score: 8,
      total_questions: 10,
      percentage: 80.0,
      completed_at: Time.current
    )

    attempt2 = QuizAttempt.create!(
      user: @user,
      quiz: @quiz2,
      score: 6,
      total_questions: 10,
      percentage: 60.0,
      completed_at: Time.current
    )

    service = UserStatisticsService.new(@user)
    stats = service.aggregate_statistics

    assert_equal 2, stats[:total_attempts]
    assert_equal 70.0, stats[:average_score]
  end

  test "aggregate_statistics counts unique quizzes taken" do
    # Create multiple attempts for same quiz
    2.times do
      QuizAttempt.create!(
        user: @user,
        quiz: @quiz1,
        score: 5,
        total_questions: 10,
        percentage: 50.0,
        completed_at: Time.current
      )
    end

    service = UserStatisticsService.new(@user)
    stats = service.aggregate_statistics

    assert_equal 2, stats[:total_attempts]
    assert_equal 1, stats[:quizzes_taken]
  end

  test "aggregate_statistics only includes completed attempts" do
    # Create one completed and one incomplete attempt
    QuizAttempt.create!(
      user: @user,
      quiz: @quiz1,
      score: 8,
      total_questions: 10,
      percentage: 80.0,
      completed_at: Time.current
    )

    QuizAttempt.create!(
      user: @user,
      quiz: @quiz2
      # No completion data
    )

    service = UserStatisticsService.new(@user)
    stats = service.aggregate_statistics

    assert_equal 1, stats[:total_attempts]
  end
end
