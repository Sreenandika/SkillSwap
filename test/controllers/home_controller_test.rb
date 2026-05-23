require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get landing page index" do
    get root_url
    assert_response :success
    assert_select "h1", /Exchange Skills/
  end
end
