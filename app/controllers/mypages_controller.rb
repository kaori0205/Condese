class MypagesController < ApplicationController
  before_action :authenticate_user!

  def show
    @today_morning_log = current_user.health_logs.morning.includes(:daily_quote)
      .find_by(recorded_date: Date.current)
    @today_night_log = current_user.health_logs.night.includes(:refresh_tip)
      .find_by(recorded_date: Date.current)

    # 表示する月（例: params[:month] = "2026-12"、未指定なら当月）
    @current_month = parse_month(params[:month])
    month_range = @current_month.beginning_of_month..@current_month.end_of_month
    @prev_month = @current_month.prev_month
    @next_month = @current_month.next_month

    @weather_error = flash[:weather_error]
    @weather_notice = flash[:weather_notice]
    if @weather_error.blank? && current_user.location_code.present? &&
       (current_user.location_latitude.blank? || current_user.location_longitude.blank?)
      @weather_error = "位置情報が未設定です。アカウント設定で現在地を取得してください。"
    end

    # 月毎カレンダー表示用：指定月のログをまとめて取得し、[日付, 時間帯] をキーにする
    @calendar_health_logs = current_user.health_logs
                                        .includes(:daily_quote, :refresh_tip)
                                        .where(recorded_date: month_range)
                                        .index_by { |log| [ log.recorded_date, log.time_slot ] }

    # 月毎カレンダー表示用：指定月の天気ログをまとめて取得（N+1対策）
    @calendar_weather_logs = WeatherLog.for_month(
      location_code: current_user.location_code,
      month_date: @current_month
    )
    @today_weather_logs = WeatherLog.for_day(
      location_code: current_user.location_code,
      target_date: Date.current
    )

    # グラフ表示用（古い順＝左から右へ時系列で並ぶようにする）
    logs_for_chart = current_user.health_logs.order(recorded_date: :asc, time_slot: :asc)

    @chart_items = logs_for_chart.map do |log|
      {
        id: log.id,
        label: "#{log.recorded_date.strftime('%m/%d')} (#{log.morning? ? '朝' : '夜'})",
        condition_score: log.condition_score,
        sleep_hours: log.sleep_hours,
        edit_url: edit_health_log_path(log)
      }
    end
  end

  def refresh_weather
    if current_user.location_code.blank?
      redirect_to mypage_path(month: parse_month(params[:month]).strftime("%Y-%m")),
        flash: { weather_error: "地域が未設定のため、天気情報を更新できません。" }
      return
    end

    ::OpenMeteo::WeatherSync.new(current_user).call(month: parse_month(params[:month]))
    redirect_to mypage_path(month: parse_month(params[:month]).strftime("%Y-%m")),
      flash: { weather_notice: "天気情報を更新しました。" }
  rescue ::OpenMeteo::LocationNotConfigured
    redirect_to mypage_path(month: parse_month(params[:month]).strftime("%Y-%m")),
      flash: { weather_error: "位置情報が未設定です。アカウント設定で現在地を取得してください。" }
  rescue ::OpenMeteo::Error => error
    Rails.logger.warn("Open-Meteo sync failed for user_id=#{current_user.id}: #{error.class}")
    redirect_to mypage_path(month: parse_month(params[:month]).strftime("%Y-%m")),
      flash: { weather_error: "天気情報を更新できませんでした。保存済みデータがあれば表示しています。" }
  end

  private

  # "2026-12" のような文字列を月の初日（Date）に変換。不正値や空文字なら当月初日
  def parse_month(month_param)
    return Date.current.beginning_of_month if month_param.blank?

    Date.strptime("#{month_param}-01", "%Y-%m-%d").beginning_of_month
  rescue ArgumentError
    Date.current.beginning_of_month
  end
end
