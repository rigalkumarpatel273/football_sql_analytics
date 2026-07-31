# ⚽ Football Analytics & Financial ROI Pipeline (End-to-End SQL & Power BI)

An end-to-end data engineering and business intelligence project analyzing club performance, player metrics, disciplinary risks, and financial ROI across a full football season. 

This repository covers the complete analytical pipeline: from synthetic data generation and database schema design to 20 production-grade SQL queries and an interactive 3-page Power BI executive dashboard.

---

## 🏗️ Architecture & Data Pipeline

1. **Database Setup (`schema.sql` & `seed.sql`):** Designed relational schemas for teams, players, matches, match events, and transfers.
2. **Heavy Lifting in SQL (`analytics.sql`):** Leveraged advanced CTEs, window functions (`LAG`, `ROW_NUMBER`, frame boundaries), and conditional aggregations to handle complex business logic directly on the database.
3. **Data Export & BI Modeling:** Exported pre-aggregated analytical query outputs to CSV files to feed Power BI directly, minimizing report processing overhead.

---

## 📊 Executive Dashboard Preview

The interactive dashboard is structured into three executive views designed for different stakeholders (Board of Directors, Technical Directors, and Finance Committee).

### Page 1: Executive League Standing & Form
*Goal: Provide high-level stakeholders with an instant snapshot of league outcomes, team momentum, and home/away performance.*

<!-- 📸 INSERT SCREENSHOT 1 HERE -->
![Executive League Standing](screenshots/page1_league_standing.png)

**Key Features:**
* Dynamic League Table sorted by Points, Goal Difference, and Goals For with conditional Data Bars.
* Executive KPI Summary Cards tracking total goals, matches played, average goals per match, and top-scoring team.
* Visual zone separation highlighting title contenders and relegation risks.

---

### Page 2: Player Efficiency & Squad Analytics
*Goal: Provide coaches and technical directors with player-level impact, late-game clutch scoring, and squad goal dependency.*

<!-- 📸 INSERT SCREENSHOT 2 HERE -->
![Player Impact & Squad Analytics](screenshots/page2_player_impact.png)

**Key Features:**
* **Momentum Line Chart:** Interactive rolling trend tracking team performance over time.
* **Top Goal Scorers & Efficiency:** Table comparing total goals against `Minutes per Goal`.
* **Late-Game "Clutch" Impact:** Bar visual isolating critical goals scored in the 80th+ minute.
* **Goal Dispersion Risk:** Measure of squad dependency on individual star players vs. distributed scoring.

---

### Page 3: Discipline Risk & Financial ROI Matrix
*Goal: Assist the finance committee and sporting directors in evaluating transfer market spending against pitch results.*

<!-- 📸 INSERT SCREENSHOT 3 HERE -->
![Discipline and Transfer ROI](screenshots/page3_discipline_roi.png)

**Key Features:**
* **Discipline & Fair Play Risk Matrix:** Stacked bar chart tracking Yellow vs. Red Card accumulation per team.
* **Transfer Efficiency ROI Leaderboard:** Evaluates team spending efficiency by measuring `Goals per €1M Spent`.

---

## 🛠️ Technical Highlights & SQL Capabilities

Across the **20 SQL Challenges** in `analytics.sql`, the following advanced PostgreSQL techniques were implemented:

* **Window Functions:** `LAG()` for consecutive match performance, `ROWS BETWEEN 2 PRECEDING` for rolling averages, and `ROW_NUMBER()` for ranking.
* **Multi-Stage CTE Pipelines:** Decoupled multi-level aggregations (`match_events`, `transfers`, `matches`) into isolated CTEs to eliminate **Cartesian fan-out bugs**.
* **Defensive Data Engineering:** Handled division-by-zero risks (`CASE WHEN net_spend > 0`), preserved full entity sets using safe `LEFT JOIN` and `COALESCE()`, and reconciled event-level vs. match-level data discrepancies.
* **Financial Modeling:** Derived net spend (`Spent - Earned`) and calculated efficiency metrics (`Goals / Net Spend`).

---