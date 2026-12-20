class HealthLog < ApplicationRecord
  before_validation :assign_daily_content, on: :create

  belongs_to :user
  belongs_to :daily_quote, optional: true
  belongs_to :refresh_tip, optional: true

  enum :time_slot, { morning: 0, night: 1 }

  validates :recorded_date, presence: true
  validates :time_slot, presence: true
  validates :condition_score, presence: true
  validates :sleep_hours, presence: true, if: :morning?

  # この健康ログに対応する天気ログを1件取得
  def weather_log
    WeatherLog.find_for(
      location_code: user&.location_code,
      target_date: recorded_date,
      time_slot: time_slot
    )
  end

  private

  def assign_daily_content
    if morning? && daily_quote.nil?
      self.daily_quote = DailyQuote.order(Arel.sql("RANDOM()")).first
    elsif night? && refresh_tip.nil?
      self.refresh_tip = RefreshTip.order(Arel.sql("RANDOM()")).first
    end
  end
end
