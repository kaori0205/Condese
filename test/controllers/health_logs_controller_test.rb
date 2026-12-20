require "test_helper"

class HealthLogsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "should get new" do
    sign_in users(:one)

    get new_health_log_url
    assert_response :success
  end

  test "new form preselects the requested time slot and offers optional journaling prompts" do
    sign_in users(:one)

    get new_health_log_url(time_slot: "night")

    assert_response :success
    assert_select "select[name='health_log[time_slot]'] option[selected][value='night']"
    assert_select "details.journal-prompts summary", text: "今日を振り返るヒント（任意）"
    assert_select "textarea[name='health_log[memo]'][placeholder*='ひと言だけでも大丈夫']"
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

  test "shows a health log and its memo for its owner" do
    sign_in users(:one)
    log = users(:one).health_logs.create!(
      recorded_date: Date.current,
      time_slot: :night,
      condition_score: 4,
      sleep_hours: 7.5,
      memo: "今日は少しほっとできた。"
    )

    get health_log_url(log)

    assert_response :success
    assert_select ".health-log-show", text: /今日は少しほっとできた。/
    assert_select "a[href='#{edit_health_log_path(log)}']", text: "この記録を編集"
  end

  test "does not show another user's health log" do
    sign_in users(:one)
    log = users(:two).health_logs.create!(
      recorded_date: Date.current,
      time_slot: :night,
      condition_score: 4,
      sleep_hours: 7
    )

    get health_log_url(log)

    assert_response :not_found
  end
end
