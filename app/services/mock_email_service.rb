# Mock email service for sending quiz result notifications
class MockEmailService
  class EmailDeliveryError < StandardError; end

  def self.send_quiz_results(user:, quiz:, score:, total_questions:, percentage:, feedback_message:, completed_at:)
    # Simulate API call to email service
    Rails.logger.info("=" * 80)
    Rails.logger.info("📧 MOCK EMAIL SERVICE - Quiz Results Email")
    Rails.logger.info("=" * 80)
    Rails.logger.info("To: #{user.email}")
    Rails.logger.info("Subject: Your Quiz Results - #{quiz.title}")
    Rails.logger.info("")
    Rails.logger.info("Hi #{user.name},")
    Rails.logger.info("")
    Rails.logger.info("You have completed the quiz: #{quiz.title}")
    Rails.logger.info("")
    Rails.logger.info("Your Results:")
    Rails.logger.info("  Score: #{score}/#{total_questions}")
    Rails.logger.info("  Percentage: #{percentage}%")
    Rails.logger.info("  Performance: #{feedback_message}")
    Rails.logger.info("")
    Rails.logger.info("Completed at: #{completed_at}")
    Rails.logger.info("")
    Rails.logger.info("Keep up the great work!")
    Rails.logger.info("=" * 80)

    # Simulate random failures (10% chance) for testing retry logic
    if ENV['MOCK_EMAIL_FAILURE'] == 'true' && rand < 0.1
      raise EmailDeliveryError, "Simulated email service failure"
    end

    true
  end
end
