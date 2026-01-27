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

  # Bonus: Cannot cancel paid orders
  test "cannot cancel order if payment_status is paid" do
    order = orders(:created_order)
    order.update!(payment_status: "paid")

    assert_raises AASM::InvalidTransition do
      order.cancel!("Customer request")
    end
  end

  test "can cancel order if payment_status is not_paid_yet" do
    order = orders(:created_order)
    assert_equal "not_paid_yet", order.payment_status

    order.cancel!("Customer request")
    assert order.cancelled?
  end

  # Scopes
  test "cancelled scope returns only cancelled orders" do
    order1 = orders(:created_order)
    order2 = orders(:pending_order)
    order1.cancel!("Test reason")

    cancelled_orders = Order.cancelled
    assert_includes cancelled_orders, order1
    assert_not_includes cancelled_orders, order2
  end

  test "not_cancelled scope returns only non-cancelled orders" do
    order1 = orders(:created_order)
    order2 = orders(:pending_order)
    order1.cancel!("Test reason")

    not_cancelled_orders = Order.not_cancelled
    assert_not_includes not_cancelled_orders, order1
    assert_includes not_cancelled_orders, order2
  end

  # Bonus: cancelled_by field
  test "cancelled_by is set when provided" do
    order = orders(:created_order)
    order.cancel!("Customer request", "user@example.com")

    assert_equal "user@example.com", order.cancelled_by
  end

  test "cancelled_by is nil when not provided" do
    order = orders(:created_order)
    order.cancel!("Customer request")

    assert_nil order.cancelled_by
  end

  # Bonus: Additional states (shipped, delivered)
  test "order can be shipped from created state" do
    order = orders(:created_order)
    order.ship!

    assert order.shipped?
  end

  test "order can be shipped from pending state" do
    order = orders(:pending_order)
    order.ship!

    assert order.shipped?
  end

  test "shipped order can be delivered" do
    order = orders(:created_order)
    order.ship!
    order.deliver!

    assert order.delivered?
  end

  test "cannot deliver order that is not shipped" do
    order = orders(:created_order)

    assert_raises AASM::InvalidTransition do
      order.deliver!
    end
  end

  test "cannot cancel order if already shipped" do
    order = orders(:created_order)
    order.ship!

    assert_raises AASM::InvalidTransition do
      order.cancel!("Too late")
    end
  end
end
