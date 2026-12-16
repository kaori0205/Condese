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
    assert HealthLog.last.daily_quote.present?
    assert_nil HealthLog.last.refresh_tip
  end

  test "should assign a refresh tip to a new night log" do
    sign_in users(:one)

    post health_logs_url, params: {
      health_log: {
        recorded_date: Date.current,
        time_slot: "night",
        condition_score: 3,
        sleep_hours: 7
      }
    }

    assert_redirected_to mypage_path
    assert HealthLog.last.refresh_tip.present?
    assert_nil HealthLog.last.daily_quote
  end

  test "updating a health log does not reassign its daily content" do
    sign_in users(:one)
    log = users(:one).health_logs.create!(
      recorded_date: Date.current,
      time_slot: :morning,
      condition_score: 3,
      sleep_hours: 7
    )
    quote_id = log.daily_quote_id

    patch health_log_url(log), params: {
      health_log: { condition_score: 4 }
    }

    assert_redirected_to mypage_path
    assert_equal quote_id, log.reload.daily_quote_id
  end
end
