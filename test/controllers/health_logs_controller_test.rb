require "test_helper"

class HealthLogsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "should get new" do
    sign_in users(:one)

    get new_health_log_url
    assert_response :success
  end

  test "should create health log" do
    sign_in users(:one)

    post health_logs_url, params: {
      health_log: {
        recorded_date: Date.current,
        time_slot: "morning",
        condition_score: 3,
        sleep_hours: 7
      }
    }

    assert_redirected_to mypage_path
  end
end
