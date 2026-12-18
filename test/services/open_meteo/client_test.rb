require "test_helper"

class OpenMeteo::ClientTest < ActiveSupport::TestCase
  test "requests hourly forecast data in Japan time with the required variables" do
    client = OpenMeteo::Client.new
    request = nil
    client.define_singleton_method(:get_json) do |url, params|
      request = [ url, params ]
      {
        "hourly" => {
          "time" => [ "2026-12-19T09:00" ],
          "temperature_2m" => [ 12.5 ],
          "weather_code" => [ 61 ],
          "pressure_msl" => [ 1012.4 ]
        }
      }
    end

    rows = client.forecast(latitude: 35.0, longitude: 139.0)

    assert_equal OpenMeteo::Client::FORECAST_URL, request.first
    assert_equal "Asia/Tokyo", request.last[:timezone]
    assert_equal "temperature_2m,weather_code,pressure_msl", request.last[:hourly]
    assert_equal [ 9 ], rows.map { |row| DateTime.iso8601(row[:time]).hour }
    assert_equal 1012.4, rows.first[:pressure]
  end

  test "requests archive data for the selected date range" do
    client = OpenMeteo::Client.new
    request = nil
    client.define_singleton_method(:get_json) do |url, params|
      request = [ url, params ]
      {
        "hourly" => {
          "time" => [],
          "temperature_2m" => [],
          "weather_code" => [],
          "pressure_msl" => []
        }
      }
    end

    client.archive(
      latitude: 35.0,
      longitude: 139.0,
      start_date: Date.new(2026, 11, 1),
      end_date: Date.new(2026, 11, 30)
    )

    assert_equal OpenMeteo::Client::ARCHIVE_URL, request.first
    assert_equal "2026-11-01", request.last[:start_date]
    assert_equal "2026-11-30", request.last[:end_date]
  end
end
