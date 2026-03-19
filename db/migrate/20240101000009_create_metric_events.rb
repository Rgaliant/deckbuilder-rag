class CreateMetricEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :metric_events do |t|
      t.string :event_type, null: false
      t.string :request_id
      t.uuid :session_id
      t.integer :duration_ms
      t.integer :tokens_input
      t.integer :tokens_output
      t.decimal :cost_usd, precision: 10, scale: 6
      t.boolean :cache_hit, default: false
      t.decimal :rag_score, precision: 5, scale: 4
      t.jsonb :metadata, default: {}
      t.datetime :created_at, null: false
    end

    add_index :metric_events, [:event_type, :created_at]
    add_index :metric_events, :session_id
    add_index :metric_events, :request_id
  end
end
