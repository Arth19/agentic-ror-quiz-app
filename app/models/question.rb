class Question < ApplicationRecord
  belongs_to :quiz
  has_many :options, dependent: :destroy
  has_many :answers, dependent: :destroy

  validates :content, presence: true
  validates :explanation, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validate :must_have_one_correct_option

  private

  def must_have_one_correct_option
    return if options.empty? || options.select(&:is_correct).size == 1
    errors.add(:base, 'must have exactly one correct option')
  end
end
