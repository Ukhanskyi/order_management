# Order Management API

This is a technical test implementation for an Order Management System with a specific focus on the Order Cancellation feature using AASM state machines.

## 🛠 Tech Stack

- **Ruby:** 4.0.0
- **Framework:** Ruby on Rails 8.1.2 (API mode)
- **Database:** PostgreSQL
- **State Machine:** AASM gem

## 🚀 Setup

1. **Clone the repository:**

   ```bash
   git clone git@github.com:Ukhanskyi/order_management.git
   cd order_management
   ```

2. **Install dependencies:**

   ```bash
   bundle install
   ```

3. **Setup the database:**

   ```bash
   bin/rails db:setup
   ```

## ✅ Running Tests

The application uses Minitest. To run the full test suite (Models and Controllers):

```bash
bin/rails test
```

## 🔌 API Verification (Manual)

You can verify the functionality using `curl` or Postman.

### 1. Start the server

```bash
bin/rails s
```

### 2. Create a specific "Order" (via Rails Console in a separate terminal)

Since there is no public `create` endpoint involved in this specific task scope, we use the console to seed data:

```bash
bin/rails c
```

```ruby
# Inside console
order = Order.create!(total_amount: 100.00, status: 'created', payment_status: 'not_paid_yet')
puts order.id
# => 1
```

### 3. Cancel the Order

Test the cancellation endpoint:

```bash
curl -i -X POST http://localhost:3000/api/orders/1/cancel \
  -H "Content-Type: application/json" \
  -d '{"reason": "Customer changed mind", "cancelled_by": "admin_user"}'
```

**Success Response (200 OK):**

```json
{
  "id": 1,
  "status": "cancelled",
  "cancelled_at": "2026-01-27T12:00:00.000Z",
  "cancellation_reason": "Customer changed mind",
  "cancelled_by": "admin_user",
  "message": "Order cancelled successfully"
}
```

### 4. Try to cancel again (Error Handling)

Try to cancel the same order again to verify state protection:

```bash
curl -i -X POST http://localhost:3000/api/orders/1/cancel \
  -H "Content-Type: application/json" \
  -d '{"reason": "Double cancel"}'
```

**Error Response (422 Unprocessable Entity):**

```json
{
  "message": "Unable to cancel order",
  "errors": [
    "Order cannot be cancelled in current state"
  ]
}
```
