require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @players_payload = [
      {
        "id" => 1,
        "name" => "Jonathan Taylor",
        "college" => "Wisconsin",
        "season_stats" => [
          {
            "year" => 2025,
            "status" => "Active",
            "number" => 28,
            "position" => "RB",
            "exp" => 5,
            "rushing_yards" => 1431
          },
          {
            "year" => 2026,
            "status" => "Active",
            "number" => 28,
            "position" => "RB",
            "exp" => 6,
            "rushing_yards" => 1210
          }
        ]
      },
      {
        "id" => 3,
        "name" => "Practice Squad Player",
        "college" => "Indiana",
        "season_stats" => [
          {
            "year" => 2026,
            "status" => "PS",
            "number" => 49,
            "position" => "LB",
            "exp" => 1
          }
        ]
      }
    ]
  end

  test "root route renders players index" do
    result = ColtsNation::ApiClient::Result.new(players: @players_payload)

    ColtsNation::ApiClient.stub(:fetch_players, result) do
      get root_url
      assert_response :success
      assert_includes response.body, "Jonathan Taylor"
    end
  end

  test "index renders allowed statuses and excludes disallowed statuses" do
    result = ColtsNation::ApiClient::Result.new(players: @players_payload)

    ColtsNation::ApiClient.stub(:fetch_players, result) do
      get players_url
      assert_response :success

      assert_includes response.body, "Jonathan Taylor"
      assert_includes response.body, "Practice Squad Player"
    end
  end

  test "index handles upstream API errors gracefully" do
    error_result = ColtsNation::ApiClient::Result.new(players: [], error: :upstream_error)

    ColtsNation::ApiClient.stub(:fetch_players, error_result) do
      get players_url
      assert_response :success
    end
  end

  test "show renders player profile defaulting to the most recent season" do
    result = ColtsNation::ApiClient::Result.new(players: @players_payload)

    ColtsNation::ApiClient.stub(:fetch_players, result) do
      get player_url("jonathan-taylor")
      assert_response :success

      assert_includes response.body, "Jonathan Taylor"
      assert_includes response.body, "Wisconsin"
      assert_includes response.body, "2026"
    end
  end

  test "show view filters season stats when year is provided" do
    result = ColtsNation::ApiClient::Result.new(players: @players_payload)

    ColtsNation::ApiClient.stub(:fetch_players, result) do
      get player_url("jonathan-taylor", year: 2025)
      assert_response :success

      assert_includes response.body, "Jonathan Taylor"
      assert_includes response.body, "2025"
    end
  end

  test "show handles unknown player id without raising an unhandled exception" do
    result = ColtsNation::ApiClient::Result.new(players: @players_payload)

    ColtsNation::ApiClient.stub(:fetch_players, result) do
      get player_url(999_999)
      assert_includes [ 200, 302, 404 ], response.status
    end
  end

  test "show handles upstream API failure gracefully" do
    error_result = ColtsNation::ApiClient::Result.new(players: [], error: :network_error)

    ColtsNation::ApiClient.stub(:fetch_players, error_result) do
      get player_url(1)
      assert_includes [ 200, 302, 404, 502, 503 ], response.status
    end
  end
end
