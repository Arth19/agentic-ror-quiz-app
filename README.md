# AI Development Quiz App

A production-ready RESTful API for managing AI development quizzes, built with Ruby on Rails 8 using modern best practices.

## 🎯 Project Overview

This application helps users test their knowledge of AI software development concepts through interactive quizzes. It demonstrates:

- **Service Layer Architecture** for business logic separation
- **Asynchronous Job Processing** with Solid Queue (Rails 8 default)
- **RESTful API Design** with proper HTTP semantics
- **Production-Ready Patterns** including error handling, validations, and database optimizations

## 🏗️ Architecture

### Technology Stack
- **Framework**: Ruby on Rails 8.0.4 (API-only mode)
- **Database**: PostgreSQL 14.20
- **Background Jobs**: Solid Queue (built into Rails 8)
- **Testing**: Minitest (Rails default)
- **Ruby**: 3.2.2

### Data Model

```
Users ←→ QuizAttempts ←→ Quizzes
         ↓                   ↓
      Answers          Questions
         ↓                   ↓
      Options ←──────────────┘
         
QuizAttempts ←→ NotificationLogs
```

**Key Design Decisions:**
- Denormalized scoring (score, percentage) in quiz_attempts for performance
- Composite indexes on (user_id, quiz_id) for efficient user history queries
- Unique constraint on notification_logs.quiz_attempt_id (one-to-one relationship)
- Rich text stored as HTML strings in text columns (MVP approach)

## 🚀 Getting Started

### Prerequisites
- Ruby 3.2.2
- PostgreSQL 14+
- Bundler

### Installation

1. Clone and setup:
   bin/setup

2. Database setup:
   bin/rails db:create db:migrate db:seed

3. Start the application:
   bin/rails server

### Seed Data
The application includes 2 comprehensive quizzes with 13 total questions.

## 📚 API Documentation

See API_DOCUMENTATION.md for complete API reference.

Base URL: http://localhost:3000/api/v1

## 🧪 Testing

Run tests:
   bin/rails test

## 🔧 Production-Ready Features

✅ Service layer architecture
✅ Async background jobs with retry logic
✅ Proper database indexing
✅ RESTful API design
✅ Comprehensive error handling
✅ Transaction management

---

**Built with AI assistance using GitHub Copilot** 🤖
