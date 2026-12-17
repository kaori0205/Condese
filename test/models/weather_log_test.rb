require "test_helper"

class WeatherLogTest < ActiveSupport::TestCase
  test "supports morning and night time slots" do
    assert WeatherLog.new(time_slot: :morning).morning?
    assert WeatherLog.new(time_slot: :night).night?
  end
end
