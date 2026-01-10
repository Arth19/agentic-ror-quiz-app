# Background job for sending quiz result emails asynchronously
class SendQuizResultEmailJob < ApplicationJob
  queue_as :default

  retry_on MockEmailService::EmailDeliveryError, wait: :exponentially_longer, attempts: 3

  def perform(quiz_attempt_id)
    quiz_attempt = QuizAttempt.find(quiz_attempt_id)
    
    # Create or find notification log
    notification_log = quiz_attempt.notification_log || quiz_attempt.build_notification_log
    notification_log.status = 'pending'
    notification_log.save!

    begin
      # Send email via mock service
      MockEmailService.send_quiz_results(
        user: quiz_attempt.user,
        quiz: quiz_attempt.quiz,
        score: quiz_attempt.score,
        total_questions: quiz_attempt.total_questions,
        percentage: quiz_attempt.percentage,
        feedback_message: quiz_attempt.feedback_message,
        completed_at: quiz_attempt.completed_at
      )

      # Update notification log on success
      notification_log.update!(
        status: 'sent',
        sent_at: Time.current,
        error_message: nil
      )

      Rails.logger.info("✅ Email notification sent successfully for QuizAttempt ##{quiz_attempt_id}")
    rescue MockEmailService::EmailDeliveryError => e
      # Increment retry count
      notification_log.increment!(:retry_count)
      notification_log.update!(
        status: 'failed',
        error_message: e.message
      )

      Rails.logger.error("❌ Email notification failed for QuizAttempt ##{quiz_attempt_id}: #{e.message}")
      
      # Re-raise to trigger Active Job retry
      raise
    rescue StandardError => e
      # Handle unexpected errors
      notification_log.update!(
        status: 'failed',
        error_message: e.message
      )

      Rails.logger.error("❌ Unexpected error sending email for QuizAttempt ##{quiz_attempt_id}: #{e.message}")
      raise
    end
  end
end
