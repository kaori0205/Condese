require "application_system_test_case"

class TopPageTest < ApplicationSystemTestCase
  test "visiting the top page" do
    visit root_path
    assert_response :success
  end
end
