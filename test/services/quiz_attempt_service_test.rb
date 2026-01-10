require "test_helper"

class QuizAttemptServiceTest < ActiveSupport::TestCase
  def setup
    @user = users(:alice)
    @quiz = quizzes(:agent_fundamentals)
    @question1 = questions(:agent_q1)
    @question2 = questions(:agent_q2)
    @correct_option1 = options(:agent_q1_correct)
    @wrong_option1 = options(:agent_q1_wrong)
    @correct_option2 = options(:agent_q2_correct)
  end

  test "start_attempt creates a new quiz attempt" do
    assert_difference 'QuizAttempt.count', 1 do
      result = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
      assert result.success?
      assert_equal @user.id, result.data.user_id
      assert_equal @quiz.id, result.data.quiz_id
    end
  end

  test "submit_answers calculates score correctly with all correct answers" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: @correct_option2.id }
    ]

    result = QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    
    assert result.success?
    assert_equal 2, quiz_attempt.reload.score
    assert_equal 2, quiz_attempt.total_questions
    assert_equal 100.0, quiz_attempt.percentage
    assert_not_nil quiz_attempt.completed_at
  end

  test "submit_answers calculates score correctly with mixed answers" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: options(:agent_q2_wrong).id }
    ]

    result = QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    
    assert result.success?
    assert_equal 1, quiz_attempt.reload.score
    assert_equal 50.0, quiz_attempt.percentage
  end

  test "submit_answers creates answer records" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: @correct_option2.id }
    ]

    assert_difference 'Answer.count', 2 do
      QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    end
  end

  test "submit_answers fails when not all questions are answered" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id }
      # Missing question2
    ]

    result = QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    
    assert_not result.success?
    assert_includes result.errors.first, "All questions must be answered"
  end

  test "submit_answers triggers background job for email notification" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: @correct_option2.id }
    ]

    assert_enqueued_with(job: SendQuizResultEmailJob) do
      QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    end
  end

  test "generate_feedback returns appropriate message for high score" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: @correct_option2.id }
    ]

    result = QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    
    assert result.success?
    assert_includes quiz_attempt.reload.feedback_message.downcase, "excellent"
  end

  test "detailed_results returns complete breakdown" do
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.data

    answers = [
      { question_id: @question1.id, option_id: @correct_option1.id },
      { question_id: @question2.id, option_id: @correct_option2.id }
    ]

    QuizAttemptService.new(quiz_attempt).submit_answers(answers)
    results = QuizAttemptService.new(quiz_attempt).detailed_results

    assert_equal quiz_attempt.id, results[:attempt_id]
    assert_equal 2, results[:questions].size
    assert results[:questions].first.key?(:is_correct)
    assert results[:questions].first.key?(:explanation)
  end
end
