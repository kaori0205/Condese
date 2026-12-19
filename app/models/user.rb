class User < ApplicationRecord
  # Devise を使う場合は必要なモジュールを有効化（環境に合わせて調整）
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # ユーザー退会時にお問い合わせ履歴は残し、user_id を nil にする
  has_many :inquiries, dependent: :nullify
  has_many :health_logs, dependent: :destroy

  validates :name, presence: true, length: { maximum: 50 }
  validates :location_code, length: { maximum: 20 }, allow_blank: true
  validates :location_latitude, numericality: { in: -90..90 }, allow_nil: true
  validates :location_longitude, numericality: { in: -180..180 }, allow_nil: true
  validate :location_coordinates_are_valid

  attr_accessor :location_coordinates_invalid

  private

  def location_coordinates_are_valid
    errors.add(:location_code, "位置情報を取得してから保存してください。") if location_coordinates_invalid
  end
end
