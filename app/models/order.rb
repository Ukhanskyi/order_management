class Order < ApplicationRecord
  include AASM

  PAYMENT_STATUSES = %w[not_paid_yet paid].freeze

  validates :status, presence: true
  validates :payment_status, presence: true, inclusion: { in: PAYMENT_STATUSES }
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  aasm column: :status do
    state :created, initial: true
    state :pending
    state :cancelled

    event :cancel do
      transitions from: %i[created pending], to: :cancelled, guard: :cancellation_reason_present?
      before do |reason|
        set_cancellation_details(reason)
      end
    end
  end

  private

  def cancellation_reason_present?(reason)
    reason.present?
  end

  def set_cancellation_details(reason)
    self.cancelled_at = Time.current
    self.cancellation_reason = reason
  end
end
