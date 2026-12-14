require "test_helper"

class HealthLogsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get health_logs_new_url
    assert_response :success
  end

  test "should get create" do
    get health_logs_create_url
    assert_response :success
  end
end
