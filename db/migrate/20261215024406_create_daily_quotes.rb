class CreateDailyQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :daily_quotes do |t|
      t.text :content, null: false
      t.string :author

      t.timestamps
    end
  end
end
