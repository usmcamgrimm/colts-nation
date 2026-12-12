module SeasonsHelper
  def season_record(games)
    game_list = Array(games)
    wins = game_list.count { |g| g["result"].to_s.strip.upcase == "W" }
    losses = game_list.count { |g| g["result"].to_s.strip.upcase == "L" }
    ties = game_list.count { |g| g["result"].to_s.strip.upcase == "T" }

    ties.positive? ? "#{wins} - #{losses} - #{ties}" : "#{wins} - #{losses}"
  end
end
