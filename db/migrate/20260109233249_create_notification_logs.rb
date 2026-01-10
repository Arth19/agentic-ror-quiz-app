class CreateNotificationLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :notification_logs do |t|
      t.references :quiz_attempt, null: false, foreign_key: true, index: { unique: true }
      t.string :status, null: false, default: 'pending'
      t.integer :retry_count, null: false, default: 0
      t.datetime :sent_at
      t.text :error_message

      t.timestamps
    end
    add_index :notification_logs, :status
  end
end
