require "test_helper"

class UserRegistrationsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "redirects unauthenticated visitors away from account editing" do
    get edit_user_registration_path

    assert_redirected_to new_user_session_path
  end

  test "shows the account information form" do
    user = create_user
    sign_in user

    get edit_user_registration_path

    assert_response :success
    assert_select "h1", "アカウント情報編集"
    assert_select "input[name='user[name]'][value='Test User']"
    assert_select "input[name='user[email]'][value='test@example.com']"
    assert_select "input[name='user[location_code]']"
    assert_select 'link[rel="stylesheet"][href*="account"]'
    assert_select "h2#account-delete-heading", "アカウントの削除"
    assert_select "form[action='#{user_registration_path}'] button.account-delete-button[data-turbo-confirm]"
  end

  test "updates account details with the current password" do
    user = create_user
    sign_in user

    put user_registration_path, params: {
      user: {
        name: "Updated User",
        email: "updated@example.com",
        location_code: "12345",
        current_password: "password123"
      }
    }

    assert_redirected_to mypage_path
    assert_equal "Updated User", user.reload.name
    assert_equal "updated@example.com", user.email
    assert_equal "12345", user.location_code
  end

  test "does not update account details with an incorrect current password" do
    user = create_user
    sign_in user

    put user_registration_path, params: {
      user: {
        name: "Updated User",
        email: user.email,
        current_password: "incorrect"
      }
    }

    assert_response :unprocessable_entity
    assert_equal "Test User", user.reload.name
    assert_select "#error_explanation"
  end

  test "deletes the account and its health logs" do
    user = create_user
    health_log = user.health_logs.create!(
      recorded_date: Date.current,
      time_slot: :morning,
      condition_score: 3,
      sleep_hours: 7
    )
    sign_in user

    delete user_registration_path

    assert_redirected_to root_path
    assert_nil User.find_by(id: user.id)
    assert_nil HealthLog.find_by(id: health_log.id)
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
