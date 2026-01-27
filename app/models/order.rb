class Order < ApplicationRecord
  include AASM

  # Constants
  PAYMENT_STATUSES = %w[not_paid_yet paid].freeze

  # Validations
  validates :status, presence: true
  validates :payment_status, presence: true, inclusion: { in: PAYMENT_STATUSES }
  validates :total_amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validate :cancelled_order_must_have_reason
  validate :cannot_cancel_paid_order

  # Scopes
  scope :cancelled, -> { where.not(cancelled_at: nil) }
  scope :not_cancelled, -> { where(cancelled_at: nil) }

  # State Machine
  aasm column: :status do
    state :created, initial: true
    state :pending
    state :shipped
    state :delivered
    state :cancelled

    event :cancel do
      transitions from: %i[created pending], to: :cancelled, guard: :can_be_cancelled?
      before do |reason, cancelled_by|
        set_cancellation_details(reason, cancelled_by)
      end
    end

    event :ship do
      transitions from: %i[created pending], to: :shipped
    end

    event :deliver do
      transitions from: :shipped, to: :delivered
    end
  end

  private

  def can_be_cancelled?
    cancellation_reason_present? && !paid_payment_status?
  end

  def cancellation_reason_present?(reason = nil)
    reason ||= cancellation_reason
    reason.present?
  end

  def paid_payment_status?
    payment_status == "paid"
  end

  def set_cancellation_details(reason, cancelled_by = nil)
    self.cancelled_at = Time.current
    self.cancellation_reason = reason
    self.cancelled_by = cancelled_by if cancelled_by.present?
  end

  def cancelled_order_must_have_reason
    if cancelled? && cancellation_reason.blank?
      errors.add(:cancellation_reason, "must be present when order is cancelled")
    end
  end

  def cannot_cancel_paid_order
    if will_save_change_to_status?(to: "cancelled") && paid_payment_status?
      errors.add(:payment_status, "paid orders cannot be cancelled")
    end
  end
end
