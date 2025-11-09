require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get players_create_url
    assert_response :success
  end

  test "should get update" do
    get players_update_url
    assert_response :success
  end

  test "should get select_team" do
    get players_select_team_url
    assert_response :success
  end
end
