import psycopg2
from faker import Faker
import random
from datetime import datetime, timedelta

# Initialize Faker
fake = Faker()

# 1. Connect to your local PostgreSQL database
try:
    conn = psycopg2.connect(
        host="localhost",
        database="football_analytics",
        user="postgres",
        password="Regal@273",  # <-- Update this with your password!
        port="5432"
    )
    cursor = conn.cursor()
    print("🚀 Connected to football_analytics database successfully!")
except Exception as e:
    print(f"❌ Connection failed: {e}")
    exit()

# 2. Generate 20 Additional Teams
print("⏳ Generating teams...")
team_ids = list(range(1, 6)) # Includes our seed teams
for _ in range(20):
    # Slice the team name and stadium to a max of 50 characters
    team_name = f"{fake.city()} FC"[:50]
    stadium = f"{fake.name().split()[1]} Park"[:50]
    founded_year = random.randint(1880, 2020)
    
    cursor.execute(
        "INSERT INTO teams (team_name, stadium, founded_year) VALUES (%s, %s, %s) RETURNING team_id;",
        (team_name, stadium, founded_year)
    )
    team_ids.append(cursor.fetchone()[0])

# 3. Generate 500 Additional Players
print("⏳ Generating 500 players...")
player_ids = list(range(1, 10))
positions = ['Goalkeeper', 'Defender', 'Midfielder', 'Forward']
for _ in range(500):
    # Slice strings to a max of 50 characters to prevent truncation errors
    player_name = fake.name()[:50]
    position = random.choice(positions)[:50]
    nationality = fake.country()[:50]
    market_value = round(random.uniform(500000, 120000000), 2)
    assigned_team = random.choice(team_ids)
    
    cursor.execute(
        "INSERT INTO players (player_name, position, nationality, market_value_euros, team_id) VALUES (%s, %s, %s, %s, %s) RETURNING player_id;",
        (player_name, position, nationality, market_value, assigned_team)
    )
    player_ids.append(cursor.fetchone()[0])

# 4. Generate 300 Matches
print("⏳ Generating 300 matches...")
match_ids = list(range(1, 6))
seasons = ['2024/2025', '2025/2026']
start_date = datetime.strptime('2024-08-01', '%Y-%m-%d')

for i in range(300):
    home_team = random.choice(team_ids)
    away_team = random.choice([t for t in team_ids if t != home_team])
    match_date = start_date + timedelta(days=random.randint(0, 600))
    home_score = random.randint(0, 5)
    away_score = random.randint(0, 5)
    season = random.choice(seasons)
    
    cursor.execute(
        "INSERT INTO matches (home_team_id, away_team_id, match_date, home_score, away_score, season) VALUES (%s, %s, %s, %s, %s, %s) RETURNING match_id;",
        (home_team, away_team, match_date.date(), home_score, away_score, season)
    )
    match_ids.append(cursor.fetchone()[0])

# 5. Generate 1,500 Match Events (Goals/Assists)
print("⏳ Generating 1,500 match events...")
event_types = ['Goal', 'Assist', 'Yellow Card', 'Red Card']
for _ in range(1, 1500):
    m_id = random.choice(match_ids)
    p_id = random.choice(player_ids)
    minute = random.randint(1, 95)
    e_type = random.choice(event_types)
    
    cursor.execute(
        "INSERT INTO match_events (match_id, player_id, minute, event_type) VALUES (%s, %s, %s, %s);",
        (m_id, p_id, minute, e_type)
    )

# 6. Generate 150 Transfers
print("⏳ Generating 150 transfers...")
for _ in range(150):
    p_id = random.choice(player_ids)
    from_t = random.choice(team_ids)
    to_t = random.choice([t for t in team_ids if t != from_t])
    fee = round(random.uniform(1000000, 85000000), 2)
    t_date = start_date + timedelta(days=random.randint(0, 500))
    
    cursor.execute(
        "INSERT INTO transfers (player_id, from_team_id, to_team_id, transfer_fee_euros, transfer_date) VALUES (%s, %s, %s, %s, %s);",
        (p_id, from_t, to_t, fee, t_date.date())
    )

# Commit changes and close everything cleanly
conn.commit()
cursor.close()
conn.close()
print("🏆 Database successfully upscaled to 1,000+ records!")