class Answer < ApplicationRecord
  belongs_to :quiz_attempt
  belongs_to :question
  belongs_to :option

  validates :is_correct, inclusion: { in: [true, false] }
  validates :question_id, uniqueness: { scope: :quiz_attempt_id, message: 'has already been answered in this attempt' }
end
