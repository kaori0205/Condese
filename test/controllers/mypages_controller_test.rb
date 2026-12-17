require "test_helper"

class MypagesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "redirects unauthenticated visitors to sign in" do
    get "/mypage"

    assert_redirected_to new_user_session_path
  end

  test "signing in redirects to the current user's mypage" do
    user = create_user

    post user_session_path, params: {
      user: { email: user.email, password: "password123" }
    }

    assert_redirected_to mypage_path
    follow_redirect!

    assert_response :success
    assert_select ".mypage-container"
    assert_select ".mypage-primary-column"
    assert_select ".mypage-sidebar-column"
    assert_select ".header-nav a[href='#{edit_user_registration_path}']", text: "アカウント情報編集"
    assert_select 'link[rel="stylesheet"][href*="mypages"]'
  end

  test "shows the quote and tip linked to today's morning and night logs" do
    user = create_user
    quote = daily_quotes(:one)
    tip = refresh_tips(:one)
    user.health_logs.create!(
      recorded_date: Date.current,
      time_slot: :morning,
      condition_score: 3,
      sleep_hours: 7,
      daily_quote: quote
    )
    user.health_logs.create!(
      recorded_date: Date.current,
      time_slot: :night,
      condition_score: 3,
      sleep_hours: 7,
      refresh_tip: tip
    )
    sign_in user

    get mypage_path

    assert_response :success
    assert_select ".mypage-daily-quote-card", text: /#{Regexp.escape(quote.content)}/
    assert_select ".mypage-tips-card", text: /#{Regexp.escape(tip.title)}/
    assert_select ".mypage-tips-card", text: /#{Regexp.escape(tip.description)}/
  end

  test "signing out redirects to the top page and ends the session" do
    user = create_user
    post user_session_path, params: {
      user: { email: user.email, password: "password123" }
    }

    delete destroy_user_session_path

    assert_redirected_to root_path
    get mypage_path
    assert_redirected_to new_user_session_path
  end

  private

  def create_user
    User.create!(
      name: "Test User",
      email: "test@example.com",
      password: "password123"
    )
  end
end
