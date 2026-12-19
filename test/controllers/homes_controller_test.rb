require "test_helper"

class HomesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "shows sign-up and login links on the home page" do
    get root_path

    assert_response :success
    assert_select "a[href='#{new_user_registration_path}']", text: "新規登録"
    assert_select "a[href='#{new_user_session_path}']", text: "ログイン"
    assert_select 'link[rel="stylesheet"][href*="homes"]'
    assert_select 'link[rel="stylesheet"][href*="mypages"]', count: 0
    assert_select 'link[rel="stylesheet"][href*="account"]', count: 0
  end

  test "shows a mypage link for signed-in users" do
    sign_in User.create!(
      name: "Test User",
      email: "signed-in@example.com",
      password: "password123"
    )

    get root_path

    assert_response :success
    assert_select "a[href='#{mypage_path}']", text: "マイページ"
    assert_select "a[href='#{new_user_registration_path}']", count: 0
    assert_select "a[href='#{new_user_session_path}']", count: 0
  end
end
