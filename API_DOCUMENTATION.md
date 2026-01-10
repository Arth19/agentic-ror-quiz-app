# AI Development Quiz App - API Documentation

## Base URL
```
http://localhost:3000/api/v1
```

## Test Users (from seed data)
- Alice Johnson: `alice@example.com` (User ID: 1)
- Bob Smith: `bob@example.com` (User ID: 2)

## Quizzes (from seed data)
- Quiz 1: Agent Fundamentals (6 questions)
- Quiz 2: Prompt Engineering Best Practices (7 questions)

---

## API Endpoints

### 1. Get All Quizzes
Retrieves all available quizzes (id, title, description only)

**Request:**
```bash
curl http://localhost:3000/api/v1/quizzes
```

**Response:** `200 OK`
```json
[
  {
    "id": 1,
    "title": "Agent Fundamentals",
    "description": "<h2>Test Your Knowledge of AI Agent Concepts</h2>..."
  },
  {
    "id": 2,
    "title": "Prompt Engineering Best Practices",
    "description": "<h2>Master the Art of AI Prompt Design</h2>..."
  }
]
```

---

### 2. Get Quiz Details
Returns full quiz details including questions and options (but NOT correct answers)

**Request:**
```bash
curl http://localhost:3000/api/v1/quizzes/1
```

**Response:** `200 OK`
```json
{
  "id": 1,
  "title": "Agent Fundamentals",
  "description": "<h2>Test Your Knowledge of AI Agent Concepts</h2>...",
  "questions": [
    {
      "id": 1,
      "content": "<p><strong>What is the primary characteristic...</strong></p>",
      "position": 1,
      "options": [
        { "id": 1, "content": "It runs faster" },
        { "id": 2, "content": "It can perceive and act independently..." },
        { "id": 3, "content": "It uses more memory" },
        { "id": 4, "content": "It requires human intervention..." }
      ]
    }
  ]
}
```

---

### 3. Create New Quiz
Creates a new quiz with questions and options

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/quizzes \
  -H "Content-Type: application/json" \
  -d '{
    "quiz": {
      "title": "Docker Fundamentals",
      "description": "<h2>Container Technology Basics</h2>"
    },
    "questions": [
      {
        "content": "<p>What is Docker?</p>",
        "explanation": "<p>Docker is a containerization platform</p>",
        "options": [
          { "content": "A virtualization tool", "is_correct": false },
          { "content": "A containerization platform", "is_correct": true }
        ]
      }
    ]
  }'
```

**Response:** `201 Created`

---

### 4. Start Quiz Attempt
Starts a new quiz attempt for a user

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/users/1/quiz_attempts \
  -H "Content-Type: application/json" \
  -d '{
    "quiz_id": 1
  }'
```

**Response:** `201 Created`
```json
{
  "attempt_id": 1,
  "user_id": 1,
  "quiz": {
    "id": 1,
    "title": "Agent Fundamentals",
    "description": "..."
  },
  "questions": [...],
  "started_at": "2026-01-09T20:30:00.000Z"
}
```

---

### 5. Submit Quiz Answers
Submits answers and receives results with scoring and feedback

**Request:**
```bash
curl -X POST http://localhost:3000/api/v1/quiz_attempts/1/submit \
  -H "Content-Type: application/json" \
  -d '{
    "answers": [
      { "question_id": 1, "option_id": 2 },
      { "question_id": 2, "option_id": 6 },
      { "question_id": 3, "option_id": 10 },
      { "question_id": 4, "option_id": 14 },
      { "question_id": 5, "option_id": 18 },
      { "question_id": 6, "option_id": 21 }
    ]
  }'
```

**Response:** `200 OK`
```json
{
  "attempt_id": 1,
  "score": 5,
  "total_questions": 6,
  "percentage": 83.33,
  "feedback_message": "Excellent work! You've mastered these concepts! 🎉",
  "completed_at": "2026-01-09T20:35:00.000Z",
  "questions": [
    {
      "question_id": 1,
      "question_content": "<p><strong>What is the primary...</strong></p>",
      "your_answer": "It can perceive and act independently...",
      "correct_answer": "It can perceive and act independently...",
      "is_correct": true,
      "explanation": "<p>Autonomous agents can perceive...</p>"
    }
  ]
}
```

**Note:** This automatically triggers an async background job to send email notification!

---

### 6. Get Quiz Attempt Details
Retrieves detailed results of a completed attempt

**Request:**
```bash
curl http://localhost:3000/api/v1/quiz_attempts/1
```

**Response:** `200 OK`
```json
{
  "attempt_id": 1,
  "user_id": 1,
  "quiz_id": 1,
  "quiz_title": "Agent Fundamentals",
  "timestamp": "2026-01-09T20:35:00.000Z",
  "overall_score": "5/6",
  "percentage": 83.33,
  "feedback_message": "Excellent work! You've mastered these concepts! 🎉",
  "questions": [...]
}
```

---

### 7. Get User Quiz Attempts
Retrieves all quiz attempts for a specific user

**Request:**
```bash
curl http://localhost:3000/api/v1/users/1/quiz_attempts
```

**Response:** `200 OK`
```json
[
  {
    "attempt_id": 2,
    "quiz_id": 1,
    "quiz_title": "Agent Fundamentals",
    "score": 5,
    "total_questions": 6,
    "percentage": 83.33,
    "feedback_message": "Excellent work! You've mastered these concepts! 🎉",
    "completed_at": "2026-01-09T21:00:00.000Z"
  },
  {
    "attempt_id": 1,
    "quiz_id": 2,
    "quiz_title": "Prompt Engineering Best Practices",
    "score": 4,
    "total_questions": 7,
    "percentage": 57.14,
    "feedback_message": "Keep learning! Review the explanations and try again. 📚",
    "completed_at": "2026-01-09T20:35:00.000Z"
  }
]
```

---

### 8. Get User Statistics
Retrieves aggregate statistics for a user

**Request:**
```bash
curl http://localhost:3000/api/v1/users/1/statistics
```

**Response:** `200 OK`
```json
{
  "user_id": 1,
  "total_attempts": 5,
  "average_score": 73.44,
  "quizzes_taken": 2
}
```

---

## Asynchronous Email Notifications

When a quiz is submitted, the system automatically triggers `SendQuizResultEmailJob` which:

1. Runs asynchronously via Solid Queue (Rails 8 default)
2. Calls the `MockEmailService` to simulate sending an email
3. Creates/updates a `NotificationLog` record with status tracking
4. Implements retry logic with exponential backoff (up to 3 attempts)
5. Logs detailed email content to Rails logs

**Check logs for email notifications:**
```bash
tail -f log/development.log
```

**Enable failure simulation for testing retries:**
```bash
MOCK_EMAIL_FAILURE=true bin/rails server
```

---

## Feedback Tiers

- **80-100%**: "Excellent work! You've mastered these concepts! 🎉"
- **60-79%**: "Good job! You're getting there. Keep practicing! 💪"
- **0-59%**: "Keep learning! Review the explanations and try again. 📚"

---

## Error Responses

All endpoints return appropriate HTTP status codes and error messages:

**404 Not Found:**
```json
{
  "error": "Quiz not found"
}
```

**422 Unprocessable Entity:**
```json
{
  "errors": ["All questions must be answered"]
}
```

---

## Production-Ready Features Implemented

✅ **Architecture**: Service layer for business logic separation  
✅ **Data Modeling**: Proper indexes, foreign keys, validations  
✅ **Async Communication**: Background jobs with retry logic  
✅ **Error Handling**: Graceful failures, validation, rollback  
✅ **Scalability**: Stateless API, indexed queries  
✅ **Testing**: Unit tests for core business logic  
✅ **Logging**: Detailed logs for debugging  
✅ **RESTful Design**: Proper HTTP verbs and status codes  

---

## Running the Application

1. **Setup:**
   ```bash
   bin/rails db:setup
   ```

2. **Start server:**
   ```bash
   bin/rails server
   ```

3. **Run tests:**
   ```bash
   bin/rails test
   ```

4. **Check background jobs:**
   ```bash
   bin/jobs
   ```
