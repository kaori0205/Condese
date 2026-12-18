require "test_helper"

class OpenMeteo::WeatherSyncTest < ActiveSupport::TestCase
  test "persists fixed morning and evening forecast slots and backfills logged dates" do
    today = Date.current
    historical_date = today - 20.days
    user = User.create!(
      name: "Weather User",
      email: "weather@example.com",
      password: "password123",
      location_code: "東京",
      location_latitude: 35.6762,
      location_longitude: 139.6503,
      location_name: "東京都 千代田区"
    )
    user.health_logs.create!(
      recorded_date: historical_date,
      time_slot: :morning,
      condition_score: 4,
      sleep_hours: 7
    )
    client = FakeClient.new(today)
    sync = OpenMeteo::WeatherSync.new(user, client: client, today: today)

    sync.call(month: historical_date)
    sync.call(month: historical_date)

    today_morning = WeatherLog.find_by!(
      location_code: user.location_code,
      target_date: today,
      time_slot: :morning
    )
    historical_night = WeatherLog.find_by!(
      location_code: user.location_code,
      target_date: historical_date,
      time_slot: :night
    )

    assert_equal "弱い雨", today_morning.weather
    assert_equal 12.5, today_morning.temperature
    assert_equal 1012.4, today_morning.pressure
    assert_equal "弱い雨", historical_night.weather
    assert_equal 1, client.forecast_calls
    assert_equal 1, client.archive_calls
  end

  private

  class FakeClient
    attr_reader :forecast_calls, :archive_calls

    def initialize(today)
      @today = today
      @forecast_calls = 0
      @archive_calls = 0
    end

    def forecast(latitude:, longitude:)
      @forecast_calls += 1
      rows_for((@today - 7.days)..@today)
    end

    def archive(latitude:, longitude:, start_date:, end_date:)
      @archive_calls += 1
      rows_for(start_date..end_date)
    end

    private

    def rows_for(date_range)
      date_range.flat_map do |date|
        [ 9, 21 ].map do |hour|
          {
            time: "#{date.iso8601}T#{hour.to_s.rjust(2, '0')}:00",
            temperature: 12.5,
            weather_code: 61,
            pressure: 1012.4
          }
        end
      end
    end
  end
end
