class CreateProcessingRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :processing_requests do |t|
      t.string :idempotency_key, null: false
      t.string :status, default: "pending"
      t.jsonb :payload
      t.integer :retry_count, default: 0
      t.datetime :cancelled_at
      t.timestamps
    end

    add_index :processing_requests, :idempotency_key, unique: true
    add_index :processing_requests, :status
  end
end
