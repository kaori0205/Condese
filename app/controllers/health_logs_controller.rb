class HealthLogsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_health_log, only: [ :show, :edit, :update ]

  def new
    @health_log = HealthLog.new(recorded_date: Date.current)
    @health_log.time_slot = params[:time_slot] if HealthLog.time_slots.key?(params[:time_slot])
  end

  def show
  end

  def create
    @health_log = current_user.health_logs.build(health_log_params)
    if @health_log.save
      redirect_to mypage_path, notice: "コンディションを記録しました"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @health_log.update(health_log_params)
      redirect_to mypage_path, notice: "コンディション記録を更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_health_log
    @health_log = current_user.health_logs.find(params[:id])
  end

  def health_log_params
    params.require(:health_log).permit(:recorded_date, :time_slot, :condition_score, :sleep_hours, :memo)
  end
end
