class NotificationLog < ApplicationRecord
  belongs_to :quiz_attempt

  STATUSES = %w[pending sent failed].freeze

  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :retry_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :pending, -> { where(status: 'pending') }
  scope :failed, -> { where(status: 'failed') }
end
