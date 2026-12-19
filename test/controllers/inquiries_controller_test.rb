require "test_helper"

class InquiriesControllerTest < ActionDispatch::IntegrationTest
  test "shows the inquiry form in the shared form page design" do
    get new_inquiry_path

    assert_response :success
    assert_select ".form-page .form-page-card"
    assert_select "h1", "お問い合わせ"
    assert_select "form.form-page-form[action='#{inquiries_path}']"
    assert_select "textarea[name='inquiry[body]']"
    assert_select "input[type='submit'][value='送信する']"
    assert_select "a[href='#{root_path}']", text: "トップページへ戻る"
    assert_select 'link[rel="stylesheet"][href*="form_pages"]'
    assert_select 'link[rel="stylesheet"][href*="account"]', count: 0
    assert_select 'link[rel="stylesheet"][href*="homes"]', count: 0
    assert_select 'link[rel="stylesheet"][href*="mypages"]', count: 0
  end
end
