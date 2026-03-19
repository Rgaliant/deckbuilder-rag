class CreateChatMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :chat_messages do |t|
      t.references :chat_session, null: false, foreign_key: true, type: :uuid
      t.string :role, null: false
      t.text :content, null: false
      t.jsonb :metadata, default: {}  # tokens_used, latency_ms, rag_results
      t.timestamps
    end

    add_index :chat_messages, [:chat_session_id, :created_at]
    add_index :chat_messages, :role
  end
end
