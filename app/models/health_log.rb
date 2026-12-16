class HealthLog < ApplicationRecord
  before_validation :assign_daily_content, on: :create

  belongs_to :user
  belongs_to :daily_quote, optional: true
  belongs_to :refresh_tip, optional: true

  enum :time_slot, { morning: 0, night: 1 }

  validates :recorded_date, presence: true
  validates :time_slot, presence: true
  validates :condition_score, presence: true
  validates :sleep_hours, presence: true

  private

  def assign_daily_content
    if morning? && daily_quote.nil?
      self.daily_quote = DailyQuote.order(Arel.sql("RANDOM()")).first
    elsif night? && refresh_tip.nil?
      self.refresh_tip = RefreshTip.order(Arel.sql("RANDOM()")).first
    end
  end
end
