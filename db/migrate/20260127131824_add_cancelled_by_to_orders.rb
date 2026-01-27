class AddCancelledByToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :cancelled_by, :string
  end
end
