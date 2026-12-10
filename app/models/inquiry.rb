class Inquiry < ApplicationRecord
  # 未ログインでも送信できるよう optional: true を指定
  belongs_to :user, optional: true

  # 対応状況の定義（デフォルトは 0: unhandled）
  enum :status, { unhandled: 0, in_progress: 1, completed: 2 }, default: :unhandled

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :subject, presence: true, length: { maximum: 100 }
  validates :body, presence: true, length: { maximum: 2000 }
end
