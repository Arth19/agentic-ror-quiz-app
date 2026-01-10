class Quiz < ApplicationRecord
  has_many :questions, -> { order(position: :asc) }, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy

  validates :title, presence: true
  validates :description, presence: true
end
