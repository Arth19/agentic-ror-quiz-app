class Api::V1::QuizzesController < ApplicationController
  before_action :set_quiz, only: [:show]

  # GET /api/v1/quizzes
  # Returns all quizzes with id, title, and description only
  def index
    quizzes = Quiz.select(:id, :title, :description)
    render json: quizzes, status: :ok
  end

  # GET /api/v1/quizzes/:id
  # Returns full quiz details including questions and options (but NOT correct answers)
  def show
    render json: quiz_with_questions(@quiz), status: :ok
  end

  # POST /api/v1/quizzes
  # Creates a new quiz
  def create
    quiz = Quiz.new(quiz_params)

    if quiz.save
      create_questions(quiz, params[:questions]) if params[:questions].present?
      render json: quiz_with_questions(quiz), status: :created
    else
      render json: { errors: quiz.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_quiz
    @quiz = Quiz.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Quiz not found' }, status: :not_found
  end

  def quiz_params
    params.require(:quiz).permit(:title, :description)
  end

  def quiz_with_questions(quiz)
    {
      id: quiz.id,
      title: quiz.title,
      description: quiz.description,
      questions: quiz.questions.includes(:options).map do |question|
        {
          id: question.id,
          content: question.content,
          position: question.position,
          options: question.options.map do |option|
            {
              id: option.id,
              content: option.content
              # Deliberately exclude is_correct
            }
          end
        }
      end
    }
  end

  def create_questions(quiz, questions_data)
    questions_data.each_with_index do |question_data, index|
      question = quiz.questions.create!(
        content: question_data[:content],
        explanation: question_data[:explanation],
        position: index + 1
      )

      question_data[:options].each do |option_data|
        question.options.create!(
          content: option_data[:content],
          is_correct: option_data[:is_correct]
        )
      end
    end
  end
end
