require "json"
require "net/http"
require "uri"

module OpenMeteo
  class Client
    FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
    ARCHIVE_URL = "https://archive-api.open-meteo.com/v1/archive"
    HOURLY_VARIABLES = %w[temperature_2m weather_code pressure_msl].join(",")

    def forecast(latitude:, longitude:)
      data = get_json(FORECAST_URL, {
        latitude: latitude,
        longitude: longitude,
        hourly: HOURLY_VARIABLES,
        timezone: "Asia/Tokyo",
        past_days: 7,
        forecast_days: 1
      })

      hourly_rows(data)
    end

    def archive(latitude:, longitude:, start_date:, end_date:)
      data = get_json(ARCHIVE_URL, {
        latitude: latitude,
        longitude: longitude,
        start_date: start_date.iso8601,
        end_date: end_date.iso8601,
        hourly: HOURLY_VARIABLES,
        timezone: "Asia/Tokyo"
      })

      hourly_rows(data)
    end

    private

    def get_json(url, params)
      uri = URI(url)
      uri.query = URI.encode_www_form(params)
      response = Net::HTTP.start(
        uri.host,
        uri.port,
        use_ssl: uri.scheme == "https",
        open_timeout: 3,
        read_timeout: 5
      ) { |http| http.get(uri.request_uri) }

      raise Error, "Open-Meteo returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    rescue JSON::ParserError, TypeError
      raise Error, "Open-Meteo returned invalid JSON"
    rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError => error
      raise Error, "Open-Meteo request failed: #{error.class}"
    end

    def hourly_rows(data)
      hourly = data.fetch("hourly")
      times = hourly.fetch("time")
      temperatures = hourly.fetch("temperature_2m")
      weather_codes = hourly.fetch("weather_code")
      pressures = hourly.fetch("pressure_msl")

      unless [ temperatures, weather_codes, pressures ].all? { |values| values.length == times.length }
        raise Error, "Open-Meteo returned incomplete hourly data"
      end

      times.each_index.map do |index|
        time = times[index]
        DateTime.iso8601(time)
        temperature = temperatures[index]
        weather_code = weather_codes[index]
        pressure = pressures[index]
        {
          time: time,
          temperature: temperature.nil? ? nil : Float(temperature),
          weather_code: weather_code.nil? ? nil : Integer(weather_code),
          pressure: pressure.nil? ? nil : Float(pressure)
        }
      end
    rescue KeyError, NoMethodError, ArgumentError, TypeError
      raise Error, "Open-Meteo returned an unexpected hourly response"
    end
  end
end
