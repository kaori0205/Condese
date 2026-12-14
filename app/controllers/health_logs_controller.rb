class HealthLogsController < ApplicationController
  before_action :authenticate_user!

  def new
    @health_log = HealthLog.new(recorded_date: Date.current)
  end

  def create
    @health_log = current_user.health_logs.build(health_log_params)
    if @health_log.save
      redirect_to mypage_path, notice: "コンディションを記録しました" # ※遷移先はマイページのパスに合わせて変更
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def health_log_params
    params.require(:health_log).permit(:recorded_date, :time_slot, :condition_score, :sleep_hours, :memo)
  end
end
