require "test_helper"

class ColtsNation::ApiClientTest < ActiveSupport::TestCase
  setup do
    @original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
  end

  teardown do
    Rails.cache = @original_cache
  end

  test "caches successful responses for 1 hour and skips subsequent HTTP requests" do
    calls = 0
    fake_response = Struct.new(:success?, :parsed_response).new(true, [ { "name" => "Jonathan Taylor" } ])
    fake_get = lambda do |*_args|
      calls += 1
      fake_response
    end

    ColtsNation::ApiClient.stub(:get, fake_get) do
      first = ColtsNation::ApiClient.fetch_players
      second = ColtsNation::ApiClient.fetch_players

      assert first.success?
      assert_equal first.players, second.players
      assert_equal 1, calls

      travel 61.minutes do
        ColtsNation::ApiClient.fetch_players
        assert_equal 2, calls
      end
    end
  end

  test "does not cache upstream errors" do
    fake_error = Struct.new(:success?, :code).new(false, 503)

    ColtsNation::ApiClient.stub(:get, fake_error) do
      result = ColtsNation::ApiClient.fetch_players

      assert_not result.success?
      assert_not Rails.cache.exist?("colts_nation:players")
    end
  end
end
