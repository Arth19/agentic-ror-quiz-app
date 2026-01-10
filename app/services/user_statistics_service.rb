# Service for calculating user quiz statistics
class UserStatisticsService
  attr_reader :user

  def initialize(user)
    @user = user
  end

  def aggregate_statistics
    completed_attempts = user.quiz_attempts.completed

    {
      user_id: user.id,
      total_attempts: completed_attempts.count,
      average_score: calculate_average_score(completed_attempts),
      quizzes_taken: completed_attempts.distinct.count(:quiz_id)
    }
  end

  private

  def calculate_average_score(attempts)
    return 0.0 if attempts.empty?

    total_percentage = attempts.sum(:percentage)
    (total_percentage / attempts.count).round(2)
  end
end
