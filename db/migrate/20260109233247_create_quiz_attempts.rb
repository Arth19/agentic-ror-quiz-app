class CreateQuizAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :quiz_attempts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :quiz, null: false, foreign_key: true
      t.integer :score
      t.integer :total_questions
      t.decimal :percentage, precision: 5, scale: 2
      t.text :feedback_message
      t.datetime :completed_at

      t.timestamps
    end
    add_index :quiz_attempts, [:user_id, :quiz_id]
    add_index :quiz_attempts, :completed_at
  end
end
