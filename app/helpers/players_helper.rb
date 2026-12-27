module PlayersHelper
  def player_status(status)
    status_headings = {
      "Active" => "Active Roster",
      "PS" => "Practice Squad",
      "IR" => "Reserve / Injured",
      "NFI" => "Active / Non-Football Injury",
      "IRDR" => "Reserve (Designated for Return)",
      "PSI" => "Practice Squad - Injured",
      "RF" => "Reserve / Future",
      "Suspended - Team" => "Suspended By Team",
      "Suspended - Commissioner" => "Suspended By Commissioner",
      "Exempt" => "Exempt",
      "UDP" => "Unsigned Draft Picks"
    }
    status_headings[status] || status
  end

  STAT_CATEGORIES = {
    "" => %w[games],
    "Passing" => %w[pass_att comp comp_pct pass_yards pass_ypg pass_td pass_long sacked int qb_rtng],
    "Rushing" => %w[rush_att rush_yds rush_ypc rush_ypg rush_long rush_td off_fumble],
    "Receiving" => %w[rec_targets rec rec_yds rec_ypc rec_yac rec_long rec_ypg rec_td off_fumble],
    "Defense" => %w[tackles solo_tackles assist tackles_loss def_sacks pass_def def_fumble fumble_rec def_int def_td],
    "Kicking" => %w[fg_att fg_made fg_1to19 fg_20to29 fg_30to39 fg_40to49 fg_50to59 fg_60Plus xp_att xp_made],
    "Punting" => %w[punt punt_yards punt_in20 punt_avg punt_lng blocked],
    "Kick Returns" => %w[kr_ret kr_yds kr_yds_ret kr_lng kr_td],
    "Punt Returns" => %w[pr_ret pr_fc pr_yds pr_yds_ret pr_lng pr_td]
  }.freeze

  def stat_keys_order(position, stat_hash)
    available_keys = stat_hash.except("year", "number", "position", "exp", "status").keys
    grouped = {}

    STAT_CATEGORIES.each do |category_name, keys|
      matching_keys = keys & available_keys
      grouped[category_name] = matching_keys if matching_keys.any?
    end

    grouped
  end

  STAT_KEY_LABELS = {
    # Passing
    "games" => "GAMES",
    "pass_att" => "ATT",
    "comp" => "COMP",
    "comp_pct" => "COMP%",
    "pass_yards" => "YDS",
    "pass_ypg" => "YPG",
    "pass_long" => "LNG",
    "pass_td" => "TD",
    "sacked" => "SACK",
    "int" => "INT",
    "qb_rtng" => "RTNG",

    # Rushing
    "rush_att" => "ATT",
    "rush_yds" => "YDS",
    "rush_ypc" => "YPC",
    "rush_ypg" => "YPG",
    "rush_long" => "LNG",
    "rush_td" => "TD",
    "off_fumble" => "FUM",

    # Receiving
    "rec_targets" => "TGT",
    "rec" => "REC",
    "rec_yds" => "YDS",
    "rec_ypc" => "YPC",
    "rec_yac" => "YAC",
    "rec_long" => "LNG",
    "rec_ypg" => "YPG",
    "rec_td" => "TD",

    # Defense
    "tackles" => "TACKLES",
    "solo_tackles" => "SOLO",
    "assist" => "ASSIST",
    "tackles_loss" => "TFL",
    "def_sacks" => "SACK",
    "pass_def" => "PD",
    "def_fumble" => "FF",
    "fumble_rec" => "FR",
    "def_int" => "INT",
    "def_td" => "TD",

    # Kicking
    "fg_att" => "FGA",
    "fg_made" => "FGM",
    "fg_1to19" => "1-19",
    "fg_20to29" => "20-29",
    "fg_30to39" => "30-39",
    "fg_40to49" => "40-49",
    "fg_50to59" => "50-59",
    "fg_60Plus" => "60+",
    "xp_att" => "XPA",
    "xp_made" => "XPM",

    # Punting
    "punt" => "PUNTS",
    "punt_yards" => "YDS",
    "punt_in20" => "IN20",
    "punt_avg" => "AVG",
    "punt_lng" => "LNG",
    "blocked" => "BLK",

    # Kick Returns
    "kr_ret" => "RET",
    "kr_yds" => "YDS",
    "kr_yds_ret" => "AVG",
    "kr_lng" => "LNG",
    "kr_td" => "TD",

    # Punt Returns
    "pr_ret" => "RET",
    "pr_fc" => "FC",
    "pr_yds" => "YDS",
    "pr_yds_ret" => "AVG",
    "pr_lng" => "LNG",
    "pr_td" => "TD"
  }

  def display_stat_labels(key)
    STAT_KEY_LABELS.fetch(key.to_s) do
      key.to_s.tr("_", " ").titleize
    end
  end

  STAT_TOOLTIPS = {
    [ "GAMES" ] => "Games Played",
    [ "Passing", "ATT" ] => "Pass Attempts",
    [ "Passing", "COMP" ] => "Completions",
    [ "Passing", "COMP%" ] => "Completion Percent",
    [ "Passing", "YDS" ] => "Passing Yards",
    [ "Passing", "YPG" ] => "Passing Yards per Game",
    [ "Passing", "LNG" ] => "Longest Pass",
    [ "Passing", "TD" ] => "Passing Touchdowns",
    [ "Passing", "SACK" ] => "Times Sacked",
    [ "Passing", "INT" ] => "Interceptions Thrown",
    [ "Passing", "RTNG" ] => "QB Rating",
    [ "Rushing", "ATT" ] => "Rushing Attempts",
    [ "Rushing", "YDS" ] => "Rushing Yards",
    [ "Rushing", "YPC" ] => "Rushing Yards per Carry",
    [ "Rushing", "YPG" ] => "Rushing Yards per Game",
    [ "Rushing", "LNG" ] => "Longest Rush",
    [ "Rushing", "TD" ] => "Rushing Touchdowns",
    [ "Rushing", "FUM" ] => "Fumbles",
    [ "Receiving", "TGT" ] => "Receiving Targets",
    [ "Receiving", "REC" ] => "Receptions",
    [ "Receiving", "YDS" ] => "Receiving Yards",
    [ "Receiving", "YPC" ] => "Receiving Yards per Catch",
    [ "Receiving", "YAC" ] => "Receiving Yards After Catch",
    [ "Receiving", "LNG" ] => "Longest Reception",
    [ "Receiving", "YPG" ] => "Receiving Yards per Game",
    [ "Receiving", "TD" ] => "Receiving Touchdowns",
    [ "Defense", "TACKLES" ] => "Combined Tackles",
    [ "Defense", "SOLO" ] => "Solo Tackles",
    [ "Defense", "ASSIST" ] => "Assists",
    [ "Defense", "TFL" ] => "Tackles for Loss",
    [ "Defense", "SACK" ] => "Total Sacks",
    [ "Defense", "PD" ] => "Passes Defended",
    [ "Defense", "FF" ] => "Forced Fumbles",
    [ "Defense", "FR" ] => "Fumbles Recovered",
    [ "Defense", "INT" ] => "Interceptions",
    [ "Defense", "TD" ] => "Defensive Touchdowns",
    [ "Kicking", "FGA" ] => "Field Goal Attempts",
    [ "Kicking", "FGM" ] => "Field Goals Made",
    [ "Kicking", "1-19" ] => "Field Goals 1 - 19 Yards",
    [ "Kicking", "20-29" ] => "Field Goals 20 - 29 Yards",
    [ "Kicking", "30-39" ] => "Field Goals 30 - 39 Yards",
    [ "Kicking", "40-49" ] => "Field Goals 40 - 49 Yards",
    [ "Kicking", "50-59" ] => "Field Goals 50 - 59 Yards",
    [ "Kicking", "60+" ] => "Field Goals Over 60 Yards",
    [ "Kicking", "XPA" ] => "Extra Point Attempts",
    [ "Kicking", "XPM" ] => "Extra Points Made",
    [ "Punting", "PUNTS" ] => "Punts",
    [ "Punting", "YDS" ] => "Punt Yards",
    [ "Punting", "IN20" ] => "Punts Inside the 20",
    [ "Punting", "AVG" ] => "Average Yards per Punt",
    [ "Punting", "LNG" ] => "Longest Punt",
    [ "Punting", "BLK" ] => "Punts Blocked",
    [ "Kick Returns", "RET" ] => "Kick Returns",
    [ "Kick Returns", "YDS" ] => "Kick Return Yards",
    [ "Kick Returns", "AVG" ] => "Average Yards per Return",
    [ "Kick Returns", "LNG" ] => "Longest Return",
    [ "Kick Returns", "TD" ] => "Kick Return Touchdowns",
    [ "Punt Returns", "RET" ] => "Punt Returns",
    [ "Punt Returns", "FC" ] => "Fair Catch",
    [ "Punt Returns", "YDS" ] => "Punt Return Yards",
    [ "Punt Returns", "AVG" ] => "Average Yards per Return",
    [ "Punt Returns", "LNG" ] => "Longest Punt Return",
    [ "Punt Returns", "TD" ] => "Punt Return Touchdowns"
  }.freeze

  def stat_description(stat_key, category_name = nil)
    label = display_stat_labels(stat_key)
    STAT_TOOLTIPS.fetch([ category_name, label ]) do
      STAT_TOOLTIPS.values.find.with_index { |_, i| STAT_TOOLTIPS.keys[i][1] == label } ||
        stat_key.to_s.tr("_", " ").titleize
    end
  end

  def tooltip_label(stat_key, category_name = nil)
    description = stat_description(stat_key, category_name)
    display_text = "#{display_stat_labels(stat_key)}:"

    content_tag(:span, class: "relative inline-block group cursor-default") do
      concat content_tag(
        :abbr,
        display_text,
        "aria-label": description,
        tabindex: 0,
        class: "no-underline focus:outline-none focus:ring-1 focus:ring-[#002C5F]"
      )
      concat content_tag(
        :span,
        description,
        role: "tooltip",
        class: "pointer-events-none absolute top-full left-0 mt-1.5 hidden whitespace-nowrap rounded bg-[#002C5F] px-2.5 py-1 text-sm font-medium normal-case tracking-normal text-white shadow-md z-10 group-hover:block group-focus-within:block"
      )
    end
  end
end
