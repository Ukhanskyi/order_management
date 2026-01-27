require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "can cancel order from created state" do
    order = orders(:created_order)
    order.cancel!("Customer request")

    assert order.cancelled?
  end

  test "can cancel order from pending state" do
    order = orders(:pending_order)
    order.cancel!("Customer request")

    assert order.cancelled?
  end

  test "cannot cancel order from cancelled state" do
    order = orders(:created_order)
    order.cancel!("Customer request")

    assert_raises AASM::InvalidTransition do
      order.cancel!("Another reason")
    end
  end

  test "cancelled_at is set when cancelled" do
    travel_to Time.utc(2026, 1, 27, 12, 0, 0) do
      order = orders(:created_order)
      order.cancel!("Customer request")

      assert_equal Time.utc(2026, 1, 27, 12, 0, 0), order.cancelled_at
    end
  end

  test "cancellation_reason is saved" do
    order = orders(:created_order)
    order.cancel!("Customer request")

    assert_equal "Customer request", order.cancellation_reason
  end
end
