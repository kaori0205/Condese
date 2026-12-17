class AddColumnsToWeatherLogs < ActiveRecord::Migration[8.1]
  def change
    add_column :weather_logs, :location_code, :string
    add_column :weather_logs, :target_date, :date
    add_column :weather_logs, :time_slot, :integer
    add_column :weather_logs, :weather, :string
    add_column :weather_logs, :pressure, :float
    add_column :weather_logs, :temperature, :float
    
    add_index :weather_logs, [:location_code, :target_date, :time_slot], unique: true, name: "index_weather_logs_on_loc_date_slot"
  end
end
