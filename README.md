# ColtsNation

A Ruby on Rails application for browsing Indianapolis Colts player rosters, multi-year season statistics, and season schedules.

**Link:** [https://colts-nation.onrender.com](https://colts-nation.onrender.com)

---

## Features

- **Rosters:** Players organized by season and roster status.
- **Players:** Displays individual player details and season-by-season stats.
- **Season Schedules:** Displays season schedules with year filtering.

---

## Tools & Technologies

- **Framework:** Ruby on Rails 8.1
- **Styling:** Tailwind CSS v4
- **API Integration:** HTTParty (consuming the external `colts-api`, also created by me)
- **Caching:** `ActiveSupport::Cache::MemoryStore`
- **Testing:** Minitest,  WebMock
- **Deployment & Hosting:** Render