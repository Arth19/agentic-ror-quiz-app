# Service object for managing quiz attempts and scoring
class QuizAttemptService
  attr_reader :quiz_attempt, :errors

  def initialize(quiz_attempt)
    @quiz_attempt = quiz_attempt
    @errors = []
  end

  # Start a new quiz attempt for a user
  def self.start_attempt(user:, quiz:)
    quiz_attempt = QuizAttempt.create(user: user, quiz: quiz)
    new(quiz_attempt)
  end

  # Submit answers and calculate score
  def submit_answers(answer_params)
    return failure('Quiz attempt not found') unless quiz_attempt

    ActiveRecord::Base.transaction do
      # Validate all questions are answered
      question_ids = quiz_attempt.quiz.questions.pluck(:id).sort
      submitted_ids = answer_params.map { |a| a[:question_id] }.sort
      
      unless question_ids == submitted_ids
        return failure('All questions must be answered')
      end

      # Create answer records and calculate score
      correct_count = 0
      total_questions = question_ids.size

      answer_params.each do |answer_param|
        question = Question.find(answer_param[:question_id])
        option = Option.find(answer_param[:option_id])
        
        # Validate option belongs to question
        unless option.question_id == question.id
          raise ActiveRecord::Rollback, 'Invalid option for question'
        end

        is_correct = option.is_correct
        correct_count += 1 if is_correct

        Answer.create!(
          quiz_attempt: quiz_attempt,
          question: question,
          option: option,
          is_correct: is_correct
        )
      end

      # Update quiz attempt with results
      percentage = (correct_count.to_f / total_questions * 100).round(2)
      feedback_message = generate_feedback(percentage)

      quiz_attempt.update!(
        score: correct_count,
        total_questions: total_questions,
        percentage: percentage,
        feedback_message: feedback_message,
        completed_at: Time.current
      )

      # Trigger async email notification
      SendQuizResultEmailJob.perform_later(quiz_attempt.id)

      success(quiz_attempt)
    end
  rescue ActiveRecord::RecordInvalid => e
    failure(e.message)
  rescue ActiveRecord::Rollback => e
    failure(e.message)
  end

  # Get detailed results for an attempt
  def detailed_results
    return nil unless quiz_attempt&.completed_at

    {
      attempt_id: quiz_attempt.id,
      user_id: quiz_attempt.user_id,
      quiz_id: quiz_attempt.quiz_id,
      quiz_title: quiz_attempt.quiz.title,
      timestamp: quiz_attempt.completed_at,
      overall_score: "#{quiz_attempt.score}/#{quiz_attempt.total_questions}",
      percentage: quiz_attempt.percentage,
      feedback_message: quiz_attempt.feedback_message,
      questions: question_breakdown
    }
  end

  private

  def generate_feedback(percentage)
    case percentage
    when 80..100
      "Excellent work! You've mastered these concepts! 🎉"
    when 60...80
      "Good job! You're getting there. Keep practicing! 💪"
    else
      "Keep learning! Review the explanations and try again. 📚"
    end
  end

  def question_breakdown
    quiz_attempt.answers.includes(:question, :option).map do |answer|
      correct_option = answer.question.options.find_by(is_correct: true)
      {
        question_id: answer.question_id,
        question_content: answer.question.content,
        your_answer: answer.option.content,
        correct_answer: correct_option.content,
        is_correct: answer.is_correct,
        explanation: answer.question.explanation
      }
    end
  end

  def success(data)
    OpenStruct.new(success?: true, data: data, errors: [])
  end

  def failure(error)
    @errors << error
    OpenStruct.new(success?: false, data: nil, errors: @errors)
  end
end
