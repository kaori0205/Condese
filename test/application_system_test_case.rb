require "test_helper"
require "capybara/selenium/driver"

class Capybara::Selenium::Driver
  def reset!
    # Chrome 158 での reset! 時の invalid argument: * を回避する
  end
end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |driver_option|
    driver_option.add_argument("--no-sandbox")
    driver_option.add_argument("--disable-dev-shm-usage")
  end
end
