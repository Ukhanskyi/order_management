require "test_helper"

module Api
  class OrdersControllerTest < ActionDispatch::IntegrationTest
    test "successfully cancel an order from created state" do
      order = orders(:created_order)

      post cancel_api_order_url(order), params: { reason: "Customer request" }, as: :json

      assert_response :success

      json_response = JSON.parse(response.body)
      assert_equal order.id, json_response["id"]
      assert_equal "cancelled", json_response["status"]
      assert_equal "Customer request", json_response["cancellation_reason"]
      assert_not_nil json_response["cancelled_at"]
      assert_equal "Order cancelled successfully", json_response["message"]
    end

    test "successfully cancel an order from pending state" do
      order = orders(:pending_order)

      post cancel_api_order_url(order), params: { reason: "Out of stock" }, as: :json

      assert_response :success

      json_response = JSON.parse(response.body)
      assert_equal "cancelled", json_response["status"]
      assert_equal "Out of stock", json_response["cancellation_reason"]
    end

    test "cannot cancel already cancelled order" do
      order = orders(:created_order)
      order.cancel!("First cancellation")

      post cancel_api_order_url(order), params: { reason: "Second cancellation" }, as: :json

      assert_response :unprocessable_content

      json_response = JSON.parse(response.body)
      assert_equal "Unable to cancel order", json_response["message"]
      assert_includes json_response["errors"], "Order cannot be cancelled in current state"
    end

    test "cannot cancel order without reason" do
      order = orders(:created_order)

      post cancel_api_order_url(order), params: { reason: "" }, as: :json

      assert_response :unprocessable_content

      json_response = JSON.parse(response.body)
      assert_equal "Unable to cancel order", json_response["message"]
    end

    test "order not found returns 404" do
      post cancel_api_order_url(id: 99999), params: { reason: "Customer request" }, as: :json

      assert_response :not_found

      json_response = JSON.parse(response.body)
      assert_equal "Order not found", json_response["message"]
      assert_includes json_response["errors"].first, "does not exist"
    end

    test "successfully cancel an order with cancelled_by field" do
      order = orders(:created_order)
      post cancel_api_order_url(order),
        params: { reason: "Customer request", cancelled_by: "admin@example.com" },
        as: :json

      assert_response :success

      json_response = JSON.parse(response.body)
      assert_equal "admin@example.com", json_response["cancelled_by"]
    end
  end
end
