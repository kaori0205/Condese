class HealthLog < ApplicationRecord
  belongs_to :user
  belongs_to :daily_quote, optional: true
  belongs_to :refresh_tip, optional: true

  enum :time_slot, { morning: 0, night: 1 }

  validates :recorded_date, presence: true
  validates :time_slot, presence: true
  validates :condition_score, presence: true
  validates :sleep_hours, presence: true
end
