require "test_helper"

class MypagesControllerTest < ActionDispatch::IntegrationTest
  test "renders the mypage with its stylesheet classes" do
    get "/mypage"

    assert_response :success
    assert_select ".mypage-container"
    assert_select ".mypage-primary-column"
    assert_select ".mypage-sidebar-column"
    assert_select 'link[rel="stylesheet"][href*="mypages"]'
  end
end
