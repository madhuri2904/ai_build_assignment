# AI-Assisted Build Assignment – Async Processing Service

## 📌 Overview

This project is a backend service built using Ruby on Rails that simulates a real-world asynchronous processing system (e.g., payment processing or order handling).

The system is designed to handle:

* Duplicate requests safely using idempotency
* Background job processing
* Retry mechanisms for failures
* Concurrency and race conditions
* Request cancellation
* Reliable state transitions

---

## 🚀 Features

* REST API to submit processing requests
* Idempotency support using unique keys
* Background job processing using Sidekiq
* Retry mechanism with exponential backoff
* Cancellation support for in-progress requests
* Concurrency handling using database locking
* JSON-based payload storage
* Logging for observability
* Database-level constraints for safety

---

## 🏗️ Architecture

Client → API → Database (status: pending)
↓
Background Job (Sidekiq)
↓
Simulated External Service
↓
Status Update (completed / failed)

---

## 🔄 Request Lifecycle

* `pending` → Request created
* `processing` → Job started
* `completed` → Successfully processed
* `failed` → Failed after retries
* `cancelled` → Cancelled before completion

---

## 🧠 Key Design Decisions

### 1. Idempotency

* Each request is identified using an `Idempotency-Key` header
* A unique database constraint prevents duplicate processing
* If the same key is received again, the existing record is returned

### 2. Background Processing

* Sidekiq is used to process requests asynchronously
* Improves API response time and scalability

### 3. Retry Mechanism

* Jobs retry automatically on failure (up to 3 attempts)
* Retry count is tracked in the database
* Ensures resilience against transient failures

### 4. Concurrency Handling

* `with_lock` is used to prevent race conditions
* Ensures a request is processed only once

### 5. Cancellation Handling

* Requests can be cancelled before completion
* Jobs check cancellation state before processing
* Prevents unwanted side effects

---

## ⚠️ Edge Cases Handled

* Duplicate requests (idempotency)
* Job retries without duplicate side effects
* Downstream failures simulation
* Cancellation during processing
* Concurrent job execution safety

---

## 🛠️ Tech Stack

* Ruby on Rails
* PostgreSQL
* Sidekiq
* Redis

---

## ▶️ Setup Instructions

### 1. Clone the repository

```bash
git clone "https://github.com/madhuri2904/ai_build_assignment.git"
cd ai_build_assignment
```

### 2. Install dependencies

```bash
bundle install
```

### 3. Setup database

```bash
rails db:create db:migrate
```

### 4. Start Redis

```bash
redis-server
```

### 5. Start Sidekiq

```bash
bundle exec sidekiq
```

### 6. Start Rails server

```bash
rails s
```

---

## 📡 API Endpoints

### Create Request

```http
POST /api/v1/processing_requests
```

Headers:

```
Idempotency-Key: <unique_key>
```

Body:

```json
{
  "payload": {
    "amount": 1000
  }
}
```

---

### Get Request Status

```http
GET /api/v1/processing_requests/:id
```

---

### Cancel Request

```http
PATCH /api/v1/processing_requests/:id/cancel
```

---

## 🧪 Testing Scenarios

* Send duplicate requests with same idempotency key
* Trigger failures to test retry logic
* Cancel request before job execution
* Verify status transitions

---

## 📈 Performance Considerations

* Indexed idempotency key for fast lookups
* Background jobs reduce API latency
* Retry strategy ensures reliability
* Designed for horizontal scaling with Sidekiq

---

## 🔮 Future Improvements

* Circuit breaker pattern for external services
* Dead letter queue for failed jobs
* Webhook callbacks for async completion
* Distributed locking using Redis
* Monitoring with Prometheus / Grafana

---

## 💡 Notes

* A small delay is introduced in job execution to simulate real-world async behavior and allow cancellation testing.
* The system ensures **at-least-once processing** while maintaining **idempotency** to avoid duplicate side effects.

---

## 👩‍💻 Author

Madhuri Banoriya
Ruby on Rails Developer
