#!/bin/bash

echo "🧪 Testing AI Development Quiz App API"
echo "======================================"
echo ""

BASE_URL="http://localhost:3000/api/v1"

echo "1. GET all quizzes"
echo "   curl $BASE_URL/quizzes"
curl -s $BASE_URL/quizzes | python3 -m json.tool | head -10
echo ""

echo "2. GET quiz details (Quiz ID: 1)"
echo "   curl $BASE_URL/quizzes/1"  
curl -s $BASE_URL/quizzes/1 | python3 -m json.tool | head -15
echo ""

echo "3. POST start quiz attempt (User ID: 1, Quiz ID: 1)"
echo "   curl -X POST $BASE_URL/users/1/quiz_attempts"
ATTEMPT_RESPONSE=$(curl -s -X POST $BASE_URL/users/1/quiz_attempts \
  -H "Content-Type: application/json" \
  -d '{"quiz_id": 1}')
ATTEMPT_ID=$(echo $ATTEMPT_RESPONSE | python3 -c "import sys, json; print(json.load(sys.stdin)['attempt_id'])" 2>/dev/null)
echo "   Created attempt ID: $ATTEMPT_ID"
echo ""

echo "4. POST submit quiz answers"
echo "   curl -X POST $BASE_URL/quiz_attempts/$ATTEMPT_ID/submit"
curl -s -X POST "$BASE_URL/quiz_attempts/$ATTEMPT_ID/submit" \
  -H "Content-Type: application/json" \
  -d '{
    "answers": [
      {"question_id": 1, "option_id": 2},
      {"question_id": 2, "option_id": 6},
      {"question_id": 3, "option_id": 10},
      {"question_id": 4, "option_id": 14},
      {"question_id": 5, "option_id": 18},
      {"question_id": 6, "option_id": 21}
    ]
  }' | python3 -m json.tool | head -20
echo ""

echo "5. GET user statistics"
echo "   curl $BASE_URL/users/1/statistics"
curl -s "$BASE_URL/users/1/statistics" | python3 -m json.tool
echo ""

echo "6. GET user quiz attempts"  
echo "   curl $BASE_URL/users/1/quiz_attempts"
curl -s "$BASE_URL/users/1/quiz_attempts" | python3 -m json.tool | head -15
echo ""

echo "✅ API tests complete!"
