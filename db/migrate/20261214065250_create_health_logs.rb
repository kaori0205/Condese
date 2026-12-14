class CreateHealthLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :health_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.date :recorded_date, null: false
      t.integer :time_slot, null: false
      t.integer :condition_score, null: false
      t.float :sleep_hours, null: false
      t.text :memo

      t.timestamps
    end
    # 同じ日・同じ時間帯に重複登録を防ぎたい場合は以下も追加
    add_index :health_logs, [ :user_id, :recorded_date, :time_slot ], unique: true
  end
end
