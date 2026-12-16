class MypagesController < ApplicationController
  before_action :authenticate_user!

  def show
    @today_morning_log = current_user.health_logs.morning.includes(:daily_quote)
      .find_by(recorded_date: Date.current)
    @today_night_log = current_user.health_logs.night.includes(:refresh_tip)
      .find_by(recorded_date: Date.current)

    # 一覧表示用（新しい順）
    @health_logs = current_user.health_logs.order(recorded_date: :desc, time_slot: :desc)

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
end
