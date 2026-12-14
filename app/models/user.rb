class User < ApplicationRecord
  # Devise を使う場合は必要なモジュールを有効化（環境に合わせて調整）
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # ユーザー退会時にお問い合わせ履歴は残し、user_id を nil にする
  has_many :inquiries, dependent: :nullify
  has_many :health_logs, dependent: :destroy

  validates :name, presence: true, length: { maximum: 50 }
  validates :location_code, length: { maximum: 20 }, allow_blank: true
end
