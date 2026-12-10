require "test_helper"

class MypagesControllerTest < ActionDispatch::IntegrationTest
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
    assert_select ".mypage-sidebar-column"
    assert_select 'link[rel="stylesheet"][href*="mypages"]'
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
