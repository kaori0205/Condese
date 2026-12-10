class InquiriesController < ApplicationController
  # 未ログインでもアクセスできるよう、authenticate_user! が全体にかかっている場合はスキップ
  # skip_before_action :authenticate_user!, only: [:new, :create]

  def new
    @inquiry = Inquiry.new
    # ログイン中の場合は、登録済みのメールアドレスを初期値として入れておく
    @inquiry.email = current_user.email if user_signed_in?
  end

  def create
    @inquiry = Inquiry.new(inquiry_params)
    # ログイン中の場合は user_id を紐付ける（未ログインなら nil のまま）
    @inquiry.user_id = current_user.id if user_signed_in?

    if @inquiry.save
      redirect_to root_path, notice: "お問い合わせを受け付けました。"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def inquiry_params
    params.require(:inquiry).permit(:email, :subject, :body)
  end
end
