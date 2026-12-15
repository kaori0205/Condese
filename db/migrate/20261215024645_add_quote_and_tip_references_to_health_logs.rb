class AddQuoteAndTipReferencesToHealthLogs < ActiveRecord::Migration[8.1]
  def change
    add_reference :health_logs, :daily_quote, null: true, foreign_key: true
    add_reference :health_logs, :refresh_tip, null: true, foreign_key: true
  end
end
