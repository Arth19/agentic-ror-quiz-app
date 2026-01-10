class QuizAttempt < ApplicationRecord
  belongs_to :user
  belongs_to :quiz
  has_many :answers, dependent: :destroy
  has_one :notification_log, dependent: :destroy

  validates :score, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :total_questions, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :percentage, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

  scope :completed, -> { where.not(completed_at: nil) }
  scope :for_user, ->(user_id) { where(user_id: user_id) }
end
