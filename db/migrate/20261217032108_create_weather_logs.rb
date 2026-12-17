class CreateWeatherLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :weather_logs do |t|
      t.timestamps
    end
  end
end
