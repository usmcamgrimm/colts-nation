class PlayersController < ApplicationController
  ALLOWED_STATUSES = [
    "Active",
    "PS",
    "IR",
    "IRDR",
    "NFI",
    "PSI RF",
    "Suspended",
    "Suspended - Commissioner",
    "Exempt",
    "UDP"
  ].freeze

  def index
    @result = ColtsNation::ApiClient.fetch_players

    if @result&.success?
      raw_players = @result.players || []

      @current_season = raw_players
        .flat_map { |player| player["season_stats"] || [] }
        .map { |stat| stat["year"].to_i }
        .max

      filtered_players = raw_players.select do |player|
        season_stat = (player["season_stats"] || []).find { |s| s["year"].to_i == @current_season }
        next false unless season_stat

        status = season_stat["status"].presence || player["status"]
        ALLOWED_STATUSES.include?(status)
      end

      @players = filtered_players.group_by do |player|
        season_stat = (player["season_stats"] || []).find { |s| s["year"].to_i == @current_season }
        season_stat["status"].presence || player["status"] || "Unknown"
      end
    else
      @players = {}
      error_type = @result&.error || :network_error

      flash[:alert] = if error_type == :upstream_error
        "Unable to process your request. Please try again."
      else
        "Unable to connect to the Colts API."
      end
    end
  end

  def show
    @result = ColtsNation::ApiClient.fetch_players

    if @result&.success?
      @player = @result.players.find do |player|
        player["name"]&.parameterize == params[:id]
      end
    end

    redirect_to players_path, alert: "Player not found." unless @player
  end
end
