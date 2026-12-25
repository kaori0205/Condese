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
    assert_select ".mypage-sidebar-column", count: 0
    assert_select ".mypage-primary-column .mypage-tips-card"
    assert_select ".header-nav a[href='#{edit_user_registration_path}']", text: "アカウント設定"
    assert_select ".header-nav form.button_to button.nav-link", text: "ログアウト"
    assert_select 'link[rel="stylesheet"][href*="mypages"]'
    assert_select 'link[rel="stylesheet"][href*="homes"]', count: 0
    assert_select 'link[rel="stylesheet"][href*="account"]', count: 0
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
    assert_select ".mypage-highlight-card", count: 2
    assert_select ".mypage-daily-quote-card.mypage-highlight-card--morning .mypage-period-label", text: "朝"
    assert_select ".mypage-tips-card.mypage-highlight-card--night .mypage-period-label", text: "夜"
    assert_select ".mypage-daily-quote-card", text: /#{Regexp.escape(quote.content)}/
    assert_select ".mypage-tips-card", text: /#{Regexp.escape(tip.title)}/
    assert_select ".mypage-tips-card", text: /#{Regexp.escape(tip.description)}/
  end

  test "connects sleep chart points across night logs without sleep hours" do
    user = create_user
    date = Date.current - 1.day
    user.health_logs.create!(
      recorded_date: date,
      time_slot: :morning,
      condition_score: 3,
      sleep_hours: 7
    )
    user.health_logs.create!(
      recorded_date: date,
      time_slot: :night,
      condition_score: 3
    )
    user.health_logs.create!(
      recorded_date: date + 1.day,
      time_slot: :morning,
      condition_score: 4,
      sleep_hours: 6
    )
    sign_in user

    get mypage_path

    assert_response :success
    canvas = Nokogiri::HTML(response.body).at_css("#healthLogChart")
    assert canvas
    chart_items = JSON.parse(canvas["data-items"])
    assert_equal [ 7.0, nil, 6.0 ], chart_items.map { |item| item["sleep_hours"] }
    assert_includes response.body, "spanGaps: true"
  end

  test "POST weather refresh reports missing location coordinates" do
    user = create_user
    user.update!(location_code: "12345")
    sign_in user

    post refresh_mypage_weather_path(month: "2026-11")

    assert_redirected_to mypage_path(month: "2026-11")
    follow_redirect!
    assert_select ".weather-error", text: /位置情報が未設定/
  end

  test "orders the mypage as one daily flow" do
    sign_in create_user

    get mypage_path

    assert_response :success
    document = Nokogiri::HTML(response.body)
    child_classes = document.css(".mypage-primary-column > *").map do |element|
      element["class"].to_s.split
    end
    section_order = %w[
      mypage-weather-card
      mypage-daily-quote-card
      mypage-morning-action
      mypage-tips-card
      mypage-night-action
      mypage-chart-section
      mypage-history
    ]
    positions = section_order.map do |class_name|
      child_classes.index { |classes| classes.include?(class_name) }
    end

    assert positions.all?
    assert_equal positions.sort, positions
    assert_select ".mypage-sidebar-column", count: 0
  end

  test "shows direct morning and night recording actions and visual weather summaries" do
    user = create_user
    user.update!(location_code: "12345")
    WeatherLog.create!(
      location_code: user.location_code,
      target_date: Date.current,
      time_slot: :morning,
      weather: "晴れ",
      temperature: 20,
      pressure: 1013
    )
    sign_in user

    get mypage_path

    assert_response :success
    assert_select "a[href='#{new_health_log_path(time_slot: :morning)}']", text: "朝の記録をつける"
    assert_select "a[href='#{new_health_log_path(time_slot: :night)}']", text: "夜の記録をつける"
    assert_select ".mypage-morning-action .mypage-record-btn--morning"
    assert_select ".mypage-night-action .mypage-record-btn--night"
    assert_select ".mypage-daily-quote-card h3", text: "今日の一言"
    assert_select ".mypage-daily-quote-card .mypage-pending-message",
      text: "朝の記録後に、今日の一言が表示されます。"
    assert_select ".mypage-tips-card h3", text: "気分転換のヒント"
    assert_select ".mypage-tips-card .mypage-pending-message",
      text: "夜の記録後に、気分転換のヒントが表示されます。"
    assert_select ".weather-icon", text: "☀️"
    assert_select ".weather-condition", text: "晴れ"
    assert_select ".weather-context", text: /参考情報/
  end

  test "calendar offers separate links to view and edit each saved health log" do
    user = create_user
    log = user.health_logs.create!(
      recorded_date: Date.current,
      time_slot: :morning,
      condition_score: 3,
      sleep_hours: 7
    )
    sign_in user

    get mypage_path

    assert_response :success
    assert_select "turbo-frame#calendar[data-turbo-action='advance']"
    assert_select ".calendar-log-actions a[href='#{health_log_path(log)}'][data-turbo-frame='_top']",
      text: "記録を見る"
    assert_select ".calendar-log-actions a[href='#{edit_health_log_path(log)}'][data-turbo-frame='_top']",
      text: "編集する"
  end

  test "attributes displayed weather data to Open-Meteo" do
    user = create_user
    user.update!(location_code: "12345")
    user.update!(
      location_latitude: 35.6762,
      location_longitude: 139.6503,
      location_name: "東京都 千代田区"
    )
    (Date.current - 7.days..Date.current).each do |date|
      [ :morning, :night ].each do |time_slot|
        WeatherLog.create!(
          location_code: user.location_code,
          target_date: date,
          time_slot: time_slot,
          weather: "晴れ",
          temperature: 20,
          pressure: 1013
        )
      end
    end
    sign_in user

    get mypage_path

    assert_response :success
    assert_select ".weather-attribution", count: 2
    assert_select ".weather-attribution a[href='https://open-meteo.com/']", text: "Open-Meteo"
    assert_select ".weather-attribution a[href='https://creativecommons.org/licenses/by/4.0/']", text: "CC BY 4.0"
    assert_select ".weather-attribution", text: /天気コードを日本語化し、午前9時・午後9時の値を朝・夜の代表値として表示しています。/
  end

  test "explains when a saved location has no browser coordinates" do
    user = create_user
    user.update!(location_code: "unresolved")
    sign_in user

    get mypage_path

    assert_response :success
    assert_select ".weather-error[role='alert']", text: /位置情報が未設定です/
    assert_select ".weather-attribution", count: 0
  end

  test "keeps today's weather visible while browsing another calendar month" do
    user = create_user
    user.update!(
      location_code: "35.676,139.650",
      location_latitude: 35.676,
      location_longitude: 139.650,
      location_name: "現在地"
    )
    (Date.current - 7.days..Date.current).each do |date|
      [ :morning, :night ].each do |time_slot|
        WeatherLog.create!(
          location_code: user.location_code,
          target_date: date,
          time_slot: time_slot,
          weather: "晴れ",
          temperature: 20,
          pressure: 1013
        )
      end
    end
    sign_in user

    get mypage_path(month: (Date.current - 2.months).strftime("%Y-%m"))

    assert_response :success
    assert_select ".weather-slot", text: /朝.*晴れ/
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
