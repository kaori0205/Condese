require "application_system_test_case"

class TopPageTest < ApplicationSystemTestCase
  test "visiting the top page" do
    visit "/"
    assert_current_path("/")
  end
end
