module OpenMeteo
  class WeatherSync
    STALE_AFTER = 6.hours
    RECENT_DAYS = 7
    TIME_SLOTS = { 9 => :morning, 21 => :night }.freeze
    WEATHER_CODES = {
      0 => "晴れ",
      1 => "晴れ",
      2 => "晴れ時々曇り",
      3 => "曇り",
      45 => "霧",
      48 => "霧",
      51 => "霧雨",
      53 => "霧雨",
      55 => "霧雨",
      56 => "着氷性の霧雨",
      57 => "着氷性の霧雨",
      61 => "弱い雨",
      63 => "雨",
      65 => "強い雨",
      66 => "着氷性の雨",
      67 => "着氷性の雨",
      71 => "弱い雪",
      73 => "雪",
      75 => "強い雪",
      77 => "雪あられ",
      80 => "弱いにわか雨",
      81 => "にわか雨",
      82 => "強いにわか雨",
      85 => "にわか雪",
      86 => "強いにわか雪",
      95 => "雷雨",
      96 => "ひょうを伴う雷雨",
      99 => "ひょうを伴う雷雨"
    }.freeze

    def initialize(user, client: Client.new, today: Date.current)
      @user = user
      @client = client
      @today = today
    end

    def call(month:)
      return if @user.location_code.blank?

      unless @user.location_latitude.present? && @user.location_longitude.present?
        raise LocationNotConfigured, "Browser location has not been saved"
      end

      refresh_recent_forecast
      backfill_month(month)
    end

    private

    def refresh_recent_forecast
      date_range = (@today - RECENT_DAYS)..@today
      logs = WeatherLog.where(location_code: @user.location_code, target_date: date_range)
      return if logs.count == date_range.count * TIME_SLOTS.length &&
                logs.minimum(:updated_at)&.>=(STALE_AFTER.ago)

      rows = @client.forecast(
        latitude: @user.location_latitude,
        longitude: @user.location_longitude
      )
      persist_rows(rows, target_dates: date_range.to_a)
    end

    def backfill_month(month)
      month_range = month.beginning_of_month..month.end_of_month
      logged_dates = @user.health_logs.where(recorded_date: month_range).distinct.pluck(:recorded_date)
      archive_dates = dates_missing_weather(logged_dates.select { |date| date < @today - RECENT_DAYS })
      return if archive_dates.empty?

      rows = @client.archive(
        latitude: @user.location_latitude,
        longitude: @user.location_longitude,
        start_date: archive_dates.min,
        end_date: archive_dates.max
      )
      persist_rows(rows, target_dates: archive_dates, only_missing: true)
    end

    def dates_missing_weather(dates)
      return [] if dates.empty?

      slots_by_date = WeatherLog.where(location_code: @user.location_code, target_date: dates)
        .select(:target_date, :time_slot)
        .group_by(&:target_date)
        .transform_values { |logs| logs.map(&:time_slot) }
      expected_slots = TIME_SLOTS.values.map(&:to_s)

      dates.reject { |date| (slots_by_date[date] || []).sort == expected_slots.sort }
    end

    def persist_rows(rows, target_dates:, only_missing: false)
      rows.each do |row|
        time = DateTime.iso8601(row.fetch(:time))
        date = time.to_date
        slot = TIME_SLOTS[time.hour]
        next unless target_dates.include?(date) && slot
        next if [ row[:temperature], row[:pressure], row[:weather_code] ].any?(&:nil?)

        log = WeatherLog.find_or_initialize_by(
          location_code: @user.location_code,
          target_date: date,
          time_slot: slot
        )
        next if only_missing && log.persisted?

        weather_code = Integer(row.fetch(:weather_code))
        log.assign_attributes(
          weather: WEATHER_CODES.fetch(weather_code, "不明"),
          temperature: row.fetch(:temperature),
          pressure: row.fetch(:pressure)
        )
        log.save!
      end
    end
  end
end
