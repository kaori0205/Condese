require "test_helper"

class HealthLogTest < ActiveSupport::TestCase
  test "morning logs require sleep hours" do
    log = users(:one).health_logs.build(
      recorded_date: Date.current,
      time_slot: :morning,
      condition_score: 3
    )

    assert_not log.valid?
    assert_includes log.errors.attribute_names, :sleep_hours
  end
end
