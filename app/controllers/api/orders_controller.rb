module Api
  class OrdersController < ApplicationController
    before_action :set_order, only: %i[cancel]

    def cancel
      reason = cancel_params[:reason]
      cancelled_by = cancel_params[:cancelled_by]
      @order.cancel!(reason, cancelled_by)

      render_cancel_success
    rescue AASM::InvalidTransition
      render_cancel_error("Order cannot be cancelled in current state")
    rescue ArgumentError => e
      render_cancel_error(e.message)
    end

    private

    def set_order
      @order = Order.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render_order_not_found
    end

    def cancel_params
      params.permit(:reason, :cancelled_by)
    end

    def render_cancel_success
      render json: {
        id: @order.id,
        status: @order.status,
        cancelled_at: @order.cancelled_at,
        cancellation_reason: @order.cancellation_reason,
        cancelled_by: @order.cancelled_by,
        message: "Order cancelled successfully"
      }, status: :ok
    end

    def render_cancel_error(error_message)
      render json: {
        message: "Unable to cancel order",
        errors: [ error_message ]
      }, status: :unprocessable_content
    end

    def render_order_not_found
      render json: {
        message: "Order not found",
        errors: [ "Order with id #{params[:id]} does not exist" ]
      }, status: :not_found
    end
  end
end
