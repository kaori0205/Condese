class AllowMissingSleepHoursOnHealthLogs < ActiveRecord::Migration[8.1]
  def change
    change_column_null :health_logs, :sleep_hours, true
  end
end
