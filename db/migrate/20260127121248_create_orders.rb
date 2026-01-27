class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.string :status, null: false, default: "created"
      t.string :payment_status, null: false, default: "not_paid_yet"
      t.decimal :total_amount, precision: 10, scale: 2, null: false
      t.datetime :cancelled_at
      t.string :cancellation_reason

      t.timestamps
    end
  end
end
