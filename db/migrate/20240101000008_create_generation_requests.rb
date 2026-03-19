class CreateGenerationRequests < ActiveRecord::Migration[7.2]
  def change
    create_table :generation_requests do |t|
      t.string :idempotency_key, null: false, limit: 64
      t.references :deck, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.jsonb :request_params, default: {}
      t.jsonb :result, default: {}
      t.text :error_message
      t.string :job_id, limit: 100
      t.datetime :started_at
      t.datetime :completed_at
      t.timestamps
    end

    add_index :generation_requests, :idempotency_key, unique: true
    add_index :generation_requests, :status
    add_index :generation_requests, :created_at
  end
end
