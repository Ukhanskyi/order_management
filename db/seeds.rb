# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Clearing existing orders..."
Order.destroy_all

puts "Creating sample orders..."

# Created orders - ready to be cancelled
5.times do |i|
  Order.create!(
    status: "created",
    payment_status: "not_paid_yet",
    total_amount: Faker::Commerce.price(range: 10.0..500.0)
  )
end

# Pending orders - also can be cancelled
3.times do |i|
  Order.create!(
    status: "pending",
    payment_status: "not_paid_yet",
    total_amount: Faker::Commerce.price(range: 10.0..500.0)
  )
end

# Cancelled orders - for testing error cases
2.times do |i|
  order = Order.create!(
    status: "created",
    payment_status: "not_paid_yet",
    total_amount: Faker::Commerce.price(range: 10.0..500.0)
  )
  order.cancel!(Faker::Lorem.sentence(word_count: 3))
end

puts "Created #{Order.count} orders:"
puts "  - #{Order.where(status: 'created').count} in 'created' status"
puts "  - #{Order.where(status: 'pending').count} in 'pending' status"
puts "  - #{Order.where(status: 'cancelled').count} in 'cancelled' status"
