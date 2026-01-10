# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Clean up existing data
NotificationLog.destroy_all
Answer.destroy_all
QuizAttempt.destroy_all
Option.destroy_all
Question.destroy_all
Quiz.destroy_all
User.destroy_all

# Create test users
puts "Creating users..."
alice = User.create!(
  name: "Alice Johnson",
  email: "alice@example.com"
)

bob = User.create!(
  name: "Bob Smith",
  email: "bob@example.com"
)

puts "Created #{User.count} users"

# Quiz 1: Agent Fundamentals
puts "\nCreating Quiz 1: Agent Fundamentals..."
agent_quiz = Quiz.create!(
  title: "Agent Fundamentals",
  description: "<h2>Test Your Knowledge of AI Agent Concepts</h2><p>This quiz covers the core principles of autonomous agents, including their architecture, decision-making processes, and practical applications in modern software development.</p>"
)

q1 = agent_quiz.questions.create!(
  content: "<p><strong>What is the primary characteristic that distinguishes an autonomous agent from a traditional script?</strong></p>",
  explanation: "<p>Autonomous agents can perceive their environment, make decisions based on that perception, and take actions independently. Traditional scripts follow predetermined sequences without adapting to environmental changes.</p>",
  position: 1
)
q1.options.create!([
  { content: "It runs faster", is_correct: false },
  { content: "It can perceive and act independently based on environmental changes", is_correct: true },
  { content: "It uses more memory", is_correct: false },
  { content: "It requires human intervention for every decision", is_correct: false }
])

q2 = agent_quiz.questions.create!(
  content: "<p><strong>In the context of AI agents, what does the term 'goal-oriented behavior' refer to?</strong></p>",
  explanation: "<p>Goal-oriented behavior means the agent works toward achieving specific objectives by planning and executing actions. It's not about following rules blindly, but rather adapting strategies to reach defined goals.</p>",
  position: 2
)
q2.options.create!([
  { content: "Following a strict sequence of commands", is_correct: false },
  { content: "Random action selection", is_correct: false },
  { content: "Working toward achieving specific objectives through planned actions", is_correct: true },
  { content: "Waiting for user instructions", is_correct: false }
])

q3 = agent_quiz.questions.create!(
  content: "<p><strong>Which component is essential in a basic agent architecture?</strong></p>",
  explanation: "<p>All effective agents need sensors (to perceive), actuators (to act), and a control system (to decide). These three components form the foundation of agent architecture.</p>",
  position: 3
)
q3.options.create!([
  { content: "Only sensors", is_correct: false },
  { content: "Sensors, actuators, and a control system", is_correct: true },
  { content: "Just a database", is_correct: false },
  { content: "Only actuators", is_correct: false }
])

q4 = agent_quiz.questions.create!(
  content: "<p><strong>What is a key advantage of using multi-agent systems over single-agent systems?</strong></p>",
  explanation: "<p>Multi-agent systems can distribute complex tasks among specialized agents, enabling parallel processing, fault tolerance, and more scalable solutions compared to monolithic single-agent approaches.</p>",
  position: 4
)
q4.options.create!([
  { content: "They always use less computational resources", is_correct: false },
  { content: "They can distribute tasks and handle complexity through specialization", is_correct: true },
  { content: "They never communicate with each other", is_correct: false },
  { content: "They are simpler to implement", is_correct: false }
])

q5 = agent_quiz.questions.create!(
  content: "<p><strong>In reinforcement learning agents, what is the 'reward signal'?</strong></p>",
  explanation: "<p>The reward signal provides feedback to the agent about the quality of its actions, helping it learn which behaviors lead to desirable outcomes and which should be avoided.</p>",
  position: 5
)
q5.options.create!([
  { content: "A monetary payment to the developer", is_correct: false },
  { content: "Feedback indicating the desirability of the agent's action", is_correct: true },
  { content: "A warning message", is_correct: false },
  { content: "The agent's error log", is_correct: false }
])

q6 = agent_quiz.questions.create!(
  content: "<p><strong>What does 'agent rationality' mean in AI?</strong></p>",
  explanation: "<p>A rational agent chooses actions that maximize its expected performance measure based on available information. It's about making optimal decisions given what the agent knows, not about having perfect information.</p>",
  position: 6
)
q6.options.create!([
  { content: "Making optimal decisions based on available information", is_correct: true },
  { content: "Always making random choices", is_correct: false },
  { content: "Following human emotions", is_correct: false },
  { content: "Never making mistakes", is_correct: false }
])

puts "Created Quiz 1 with #{agent_quiz.questions.count} questions"

# Quiz 2: Prompt Engineering Best Practices
puts "\nCreating Quiz 2: Prompt Engineering Best Practices..."
prompt_quiz = Quiz.create!(
  title: "Prompt Engineering Best Practices",
  description: "<h2>Master the Art of AI Prompt Design</h2><p>Learn the techniques and strategies for crafting effective prompts that guide AI models to produce accurate, relevant, and useful outputs. This quiz covers prompt structure, context management, and advanced prompting techniques.</p>"
)

q1 = prompt_quiz.questions.create!(
  content: "<p><strong>What is the primary purpose of providing context in a prompt?</strong></p>",
  explanation: "<p>Context helps the AI model understand the specific situation, domain, or constraints of your request, leading to more relevant and accurate responses tailored to your needs.</p>",
  position: 1
)
q1.options.create!([
  { content: "To make the prompt longer", is_correct: false },
  { content: "To help the model understand the situation and provide more relevant responses", is_correct: true },
  { content: "To confuse the model", is_correct: false },
  { content: "To reduce token usage", is_correct: false }
])

q2 = prompt_quiz.questions.create!(
  content: "<p><strong>Which technique involves breaking down complex tasks into smaller steps in your prompt?</strong></p>",
  explanation: "<p>Chain-of-thought prompting guides the model through a reasoning process step-by-step, improving accuracy on complex problems by making the thought process explicit.</p>",
  position: 2
)
q2.options.create!([
  { content: "Zero-shot prompting", is_correct: false },
  { content: "Chain-of-thought prompting", is_correct: true },
  { content: "Random prompting", is_correct: false },
  { content: "Compression prompting", is_correct: false }
])

q3 = prompt_quiz.questions.create!(
  content: "<p><strong>What is 'few-shot learning' in the context of prompt engineering?</strong></p>",
  explanation: "<p>Few-shot learning provides the model with a few examples of the desired input-output pattern, helping it understand the task format and expected response style without fine-tuning.</p>",
  position: 3
)
q3.options.create!([
  { content: "Using very short prompts", is_correct: false },
  { content: "Providing examples in the prompt to guide the model's behavior", is_correct: true },
  { content: "Training the model with minimal data", is_correct: false },
  { content: "Asking multiple questions at once", is_correct: false }
])

q4 = prompt_quiz.questions.create!(
  content: "<p><strong>Why is it important to be specific about the desired output format?</strong></p>",
  explanation: "<p>Specifying the output format (JSON, table, list, etc.) ensures the response is structured in a way that's immediately usable for your application or workflow, reducing post-processing needs.</p>",
  position: 4
)
q4.options.create!([
  { content: "It makes the prompt look professional", is_correct: false },
  { content: "It ensures the response is structured and easily parsable", is_correct: true },
  { content: "It reduces the model's creativity", is_correct: false },
  { content: "It's not important at all", is_correct: false }
])

q5 = prompt_quiz.questions.create!(
  content: "<p><strong>What is 'prompt injection' and why should you be aware of it?</strong></p>",
  explanation: "<p>Prompt injection is a security vulnerability where malicious inputs manipulate the AI's behavior by overriding instructions. Understanding this helps you design more robust, secure AI applications.</p>",
  position: 5
)
q5.options.create!([
  { content: "A way to make prompts more efficient", is_correct: false },
  { content: "A security concern where malicious input overrides intended instructions", is_correct: true },
  { content: "A technique for faster model responses", is_correct: false },
  { content: "A method to inject code into the model", is_correct: false }
])

q6 = prompt_quiz.questions.create!(
  content: "<p><strong>What role does temperature play in model responses?</strong></p>",
  explanation: "<p>Temperature controls randomness in the model's output. Lower values produce more focused and deterministic responses, while higher values increase creativity and variation.</p>",
  position: 6
)
q6.options.create!([
  { content: "It measures the model's processing speed", is_correct: false },
  { content: "It controls the randomness and creativity of the output", is_correct: true },
  { content: "It determines the model's accuracy", is_correct: false },
  { content: "It has no effect on responses", is_correct: false }
])

q7 = prompt_quiz.questions.create!(
  content: "<p><strong>What is the benefit of using system messages in chat-based models?</strong></p>",
  explanation: "<p>System messages set the overall behavior, role, and constraints for the AI assistant throughout the conversation, providing persistent instructions that guide all subsequent responses.</p>",
  position: 7
)
q7.options.create!([
  { content: "They make the conversation longer", is_correct: false },
  { content: "They set persistent behavior and context for the entire conversation", is_correct: true },
  { content: "They are ignored by the model", is_correct: false },
  { content: "They only work with specific models", is_correct: false }
])

puts "Created Quiz 2 with #{prompt_quiz.questions.count} questions"

puts "\n✅ Seeding complete!"
puts "📊 Summary:"
puts "  - Users: #{User.count}"
puts "  - Quizzes: #{Quiz.count}"
puts "  - Questions: #{Question.count}"
puts "  - Options: #{Option.count}"
puts "\n🎯 Test users:"
puts "  - #{alice.name} (#{alice.email})"
puts "  - #{bob.name} (#{bob.email})"
