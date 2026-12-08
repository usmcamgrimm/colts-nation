require "test_helper"

class SeasonsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @seasons_payload = [
      {
        year: 2026,
        week: "1",
        oppcity: "Houston",
        oppname: "Texans",
        location: "Home",
        result: "W",
        score: "23 - 41"
      },
      {
        year: 2026,
        week: "2",
        oppname: "Jaguars",
        oppcity: "Jacksonville",
        location: "Away",
        result: "L",
        score: "17 - 21"
      },
      {
        year: 2025,
        week: "1",
        oppname: "Titans",
        oppcity: "Tennessee",
        location: "Home",
        result: "W",
        score: "24 - 14"
      }
    ].map(&:stringify_keys)
  end

  test "index renders all seasons sorted newest first with latest year selected" do
    result = ColtsNation::ApiClient::Result.new(seasons: @seasons_payload)

    ColtsNation::ApiClient.stub(:fetch_seasons, result) do
      get seasons_url
      assert_response :success

      assert_select "select#season-year-select option[selected][value='2026']", text: /2026/
      assert_select "div[data-season-filter-target='season'][data-year='2026']:not(.hidden)"
      assert_select "div[data-season-filter-target='season'][data-year='2025'].hidden"

      assert_includes response.body, "2026 Regular Season"
      assert_includes response.body, "2025 Regular Season"
      assert_includes response.body, "Houston"
      assert_includes response.body, "Texans"
      assert_includes response.body, "Jacksonville"
      assert_includes response.body, "Jaguars"
      assert_includes response.body, "Tennessee"
      assert_includes response.body, "Titans"
    end
  end

  test "index deduplicates games sharing the same year and week" do
    duplicate_game = @seasons_payload.first.dup
    result = ColtsNation::ApiClient::Result.new(seasons: @seasons_payload + [ duplicate_game ])

    ColtsNation::ApiClient.stub(:fetch_seasons, result) do
      get seasons_url
      assert_response :success

      assert_equal 1, response.body.scan("Texans").size
    end
  end

  test "index sets upstream error flash alert when API returns an upstream error" do
    error_result = ColtsNation::ApiClient::Result.new(seasons: [], error: :upstream_error)

    ColtsNation::ApiClient.stub(:fetch_seasons, error_result) do
      get seasons_url
      assert_response :success
      assert_equal "Unable to process your request. Please try again.", flash[:alert]
    end
  end

  test "index sets network error flash alert when API connection fails" do
    error_result = ColtsNation::ApiClient::Result.new(seasons: [], error: :network_error)

    ColtsNation::ApiClient.stub(:fetch_seasons, error_result) do
      get seasons_url
      assert_response :success
      assert_equal "Unable to connect to the Colts API.", flash[:alert]
    end
  end
end
