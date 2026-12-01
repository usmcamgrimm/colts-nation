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

      years = raw_players
        .flat_map { |player| player["season_stats"] || [] }
        .map { |stat| stat["year"].to_i }
        .uniq
        .sort
        .reverse

      @seasons_players = years.each_with_object({}) do |year, hash|
        matching_players = raw_players.select do |player|
          stat = (player["season_stats"] || []).find { |s| s["year"].to_i == year }
          next false unless stat

          status = stat["status"].presence || player["status"]
          ALLOWED_STATUSES.include?(status)
        end

        grouped_by_status = matching_players.group_by do |player|
          stat = (player["season_stats"] || []).find { |s| s["year"].to_i == year }
          stat["status"].presence || player["status"] || "Unknown"
        end

        hash[year] = grouped_by_status if grouped_by_status.any?
      end
    else
      @seasons_players = {}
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
      @player = (@result.players || []).find do |player|
        player["name"]&.parameterize == params[:id]
      end
    end

    if @player
      stats = @player["season_stats"] || []
      @selected_year = params[:year].present? ? params[:year].to_i : stats.map { |s| s["year"].to_i }.max
      @season_stats = stats.select { |s| s["year"].to_i == @selected_year }
      @season_stat = @season_stats.first || {}
    else
      redirect_to players_path, alert: "Player not found."
    end
  end
end
