class CreateChatSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :chat_sessions, id: :uuid do |t|
      t.string :status, null: false, default: "active"
      t.jsonb :context, default: {}
      t.datetime :last_activity_at
      t.timestamps
    end

    add_index :chat_sessions, :status
    add_index :chat_sessions, :last_activity_at
  end
end
