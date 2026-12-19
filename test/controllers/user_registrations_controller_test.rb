require "test_helper"

class UserRegistrationsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "shows the Japanese sign-up form with location setup" do
    get new_user_registration_path

    assert_response :success
    assert_select "h1", "新規登録"
    assert_select "input[name='user[name]']"
    assert_select "input[name='user[location_latitude]']"
    assert_select "input[name='user[location_longitude]']"
    assert_select "button[data-action='location#request']", text: "現在地を取得"
    assert_select "input[type='submit'][value='アカウントを作成']"
    assert_select 'link[rel="stylesheet"][href*="form_pages"]'
    assert_select 'link[rel="stylesheet"][href*="account"]'
  end

  test "creates an account with the submitted weather location" do
    assert_difference("User.count", 1) do
      post user_registration_path, params: {
        user: {
          name: "Location User",
          email: "location@example.com",
          password: "password123",
          password_confirmation: "password123",
          location_latitude: "35.676222",
          location_longitude: "139.650333"
        }
      }
    end

    user = User.find_by!(email: "location@example.com")
    assert_redirected_to mypage_path
    assert_match(/\A[0-9a-f]{20}\z/, user.location_code)
    assert_equal 35.676, user.location_latitude.to_f
    assert_equal 139.650, user.location_longitude.to_f
    assert_equal "現在地", user.location_name
  end

  test "rejects invalid coordinates during sign-up" do
    assert_no_difference("User.count") do
      post user_registration_path, params: {
        user: {
          name: "Invalid Location User",
          email: "invalid-location@example.com",
          password: "password123",
          password_confirmation: "password123",
          location_latitude: "91",
          location_longitude: "139"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_select "#error_explanation", text: /位置情報を取得してから保存してください/
  end

  test "shows the Japanese login form" do
    get new_user_session_path

    assert_response :success
    assert_select "h1", "ログイン"
    assert_select "input[type='submit'][value='ログイン']"
    assert_select 'link[rel="stylesheet"][href*="form_pages"]'
    assert_select 'link[rel="stylesheet"][href*="account"]'
  end

  test "shows the password reset form in Japanese" do
    get new_user_password_path

    assert_response :success
    assert_select "h1", "パスワード再設定"
    assert_select "input[type='submit'][value='再設定メールを送信']"
    assert_select 'link[rel="stylesheet"][href*="form_pages"]'
    assert_select 'link[rel="stylesheet"][href*="account"]', count: 0
  end

  test "uses Japanese translations for Devise and validation errors" do
    assert_equal :ja, I18n.default_locale
    assert_equal "お名前", I18n.t("activerecord.attributes.user.name")
    assert_equal "を入力してください", I18n.t("errors.messages.blank")
    assert_match "またはパスワードが違います。",
      I18n.t("devise.failure.invalid", authentication_keys: "メールアドレス")
  end

  test "redirects unauthenticated visitors away from account editing" do
    get edit_user_registration_path

    assert_redirected_to new_user_session_path
  end

  test "shows the account information form" do
    user = create_user
    sign_in user

    get edit_user_registration_path

    assert_response :success
    assert_select "h1", "アカウント設定"
    assert_select "input[name='user[name]'][value='Test User']"
    assert_select "input[name='user[email]'][value='test@example.com']"
    assert_select "input[type='hidden'][name='user[location_code]']"
    assert_select "button[data-action='location#request']", text: "現在地を取得"
    assert_select 'link[rel="stylesheet"][href*="form_pages"]'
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
        location_code: "35.676,139.650",
        location_latitude: "35.676222",
        location_longitude: "139.650333",
        current_password: "password123"
      }
    }

    assert_redirected_to mypage_path
    assert_equal "Updated User", user.reload.name
    assert_equal "updated@example.com", user.email
    assert_match(/\A[0-9a-f]{20}\z/, user.location_code)
    assert_equal 35.676, user.location_latitude.to_f
    assert_equal 139.650, user.location_longitude.to_f
    assert_equal "現在地", user.location_name
  end

  test "rejects invalid coordinates when setting a weather location" do
    user = create_user
    sign_in user

    put user_registration_path, params: {
      user: {
        name: user.name,
        email: user.email,
        location_code: "999.000,139.000",
        location_latitude: "999",
        location_longitude: "139",
        current_password: "password123"
      }
    }

    assert_response :unprocessable_entity
    assert_nil user.reload.location_code
    assert_select "#error_explanation", text: /位置情報を取得してから保存してください/
  end

  test "clears the saved weather location" do
    user = create_user
    user.update!(
      location_code: "35.676,139.650",
      location_latitude: 35.676,
      location_longitude: 139.650,
      location_name: "現在地"
    )
    sign_in user

    put user_registration_path, params: {
      user: {
        name: user.name,
        email: user.email,
        location_code: "",
        location_latitude: "",
        location_longitude: "",
        current_password: "password123"
      }
    }

    assert_redirected_to mypage_path
    assert_nil user.reload.location_code
    assert_nil user.location_latitude
    assert_nil user.location_longitude
    assert_nil user.location_name
  end

  test "allows account updates for a legacy location without coordinates" do
    user = create_user
    user.update!(location_code: "12345")
    sign_in user

    put user_registration_path, params: {
      user: {
        name: "Updated User",
        email: user.email,
        location_code: "12345",
        location_latitude: "",
        location_longitude: "",
        current_password: "password123"
      }
    }

    assert_redirected_to mypage_path
    assert_equal "12345", user.reload.location_code
    assert_nil user.location_latitude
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
