# app/models/weather_log.rb
class WeatherLog < ApplicationRecord
  enum :time_slot, { morning: 0, night: 1 }

  # 1件だけ探す（HealthLog 側から呼ぶ用）
  def self.find_for(location_code:, target_date:, time_slot:)
    return nil if location_code.blank?

    find_by(
      location_code: location_code,
      target_date: target_date,
      time_slot: time_slot
    )
  end

  # 1日分の朝・夜をまとめて探す（当日のマイページ用・N+1対策）
  def self.for_day(location_code:, target_date:)
    return {} if location_code.blank?

    where(
      location_code: location_code,
      target_date: target_date
    ).index_by(&:time_slot) # ← ここで { "morning" => WeatherLog, "night" => WeatherLog } の形に変換している
  end

  # 指定した月（1日〜末日）の天気ログをまとめて取得
  # 戻り値の例: { [2026-12-01, "morning"] => WeatherLog, [2026-12-01, "night"] => WeatherLog, ... }
  def self.for_month(location_code:, month_date:)
    return {} if location_code.blank?

    range = month_date.beginning_of_month..month_date.end_of_month

    where(location_code: location_code, target_date: range)
      .index_by { |log| [ log.target_date, log.time_slot ] }
  end
end
