class Api::V1::QuizAttemptsController < ApplicationController
  before_action :set_user, only: [:create, :index]
  before_action :set_quiz, only: [:create]
  before_action :set_quiz_attempt, only: [:show, :submit]

  # POST /api/v1/quiz_attempts
  # Start a new quiz attempt for a user
  def create
    service = QuizAttemptService.start_attempt(user: @user, quiz: @quiz)
    quiz_attempt = service.quiz_attempt

    if quiz_attempt.persisted?
      render json: {
        attempt_id: quiz_attempt.id,
        user_id: quiz_attempt.user_id,
        quiz: {
          id: @quiz.id,
          title: @quiz.title,
          description: @quiz.description
        },
        questions: @quiz.questions.includes(:options).map do |question|
          {
            id: question.id,
            content: question.content,
            position: question.position,
            options: question.options.map do |option|
              {
                id: option.id,
                content: option.content
              }
            end
          }
        end,
        started_at: quiz_attempt.created_at
      }, status: :created
    else
      render json: { errors: quiz_attempt.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /api/v1/quiz_attempts/:id/submit
  # Submit answers and get results with scoring and feedback
  def submit
    service = QuizAttemptService.new(@quiz_attempt)
    result = service.submit_answers(answer_params)

    if result.success?
      quiz_attempt = result.data
      render json: {
        attempt_id: quiz_attempt.id,
        score: quiz_attempt.score,
        total_questions: quiz_attempt.total_questions,
        percentage: quiz_attempt.percentage,
        feedback_message: quiz_attempt.feedback_message,
        completed_at: quiz_attempt.completed_at,
        questions: service.detailed_results[:questions]
      }, status: :ok
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # GET /api/v1/quiz_attempts/:id
  # Get detailed results of a particular attempt
  def show
    unless @quiz_attempt.completed_at
      return render json: { error: 'Quiz attempt not yet completed' }, status: :unprocessable_entity
    end

    service = QuizAttemptService.new(@quiz_attempt)
    render json: service.detailed_results, status: :ok
  end

  # GET /api/v1/users/:user_id/quiz_attempts
  # Get all quiz attempts for a specific user
  def index
    quiz_attempts = @user.quiz_attempts.completed.includes(:quiz).order(completed_at: :desc)

    render json: quiz_attempts.map { |attempt|
      {
        attempt_id: attempt.id,
        quiz_id: attempt.quiz_id,
        quiz_title: attempt.quiz.title,
        score: attempt.score,
        total_questions: attempt.total_questions,
        percentage: attempt.percentage,
        feedback_message: attempt.feedback_message,
        completed_at: attempt.completed_at
      }
    }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'User not found' }, status: :not_found
  end

  def set_quiz
    @quiz = Quiz.find(params[:quiz_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Quiz not found' }, status: :not_found
  end

  def set_quiz_attempt
    @quiz_attempt = QuizAttempt.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Quiz attempt not found' }, status: :not_found
  end

  def answer_params
    params.require(:answers).map do |answer|
      answer.permit(:question_id, :option_id)
    end
  end
end
