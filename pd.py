import pandas as pd
import numpy as np

# Constants
num_sols = 669  # Number of sols in a Martian year
day_hours = 12
night_hours = 12
hours_per_sol = day_hours + night_hours
base_daily_consumption = 1420  # Target daily consumption in kWh

# Seasonal multipliers for spring, summer, autumn, winter
season_multipliers = [1.1, 1.2, 0.9, 0.8]

# Dust storm parameters
dust_storm_probability = 0.05  # 5% chance of a dust storm on any given sol
dust_storm_reduction = 0.8     # During a dust storm, reduce non-essential consumption by 20%

# Initialize data structure for total hourly energy consumption
data = {
    "Sol": [],
    "Hour": [],
    "Total_Energy_Consumption_kWh": []
}

# Function to generate hourly consumption to meet the target daily value
def generate_hourly_distribution(daily_target, day_hours, night_hours, peak_hours):
    # Generate a base distribution for day and night
    base_day = daily_target * 0.65 / day_hours  # 65% of daily target during the day
    base_night = daily_target * 0.35 / night_hours  # 35% during night

    # Apply peak adjustments to selected hours (e.g., morning and evening)
    hourly_distribution = []
    for hour in range(day_hours):
        if hour in peak_hours:
            hourly_distribution.append(base_day * 1.5)  # Increase consumption during peak hours
        else:
            hourly_distribution.append(base_day)

    for hour in range(night_hours):
        hourly_distribution.append(base_night)
    
    # Scale distribution to meet the exact daily target, ensuring total = daily_target
    scale_factor = daily_target / sum(hourly_distribution)
    return [consumption * scale_factor for consumption in hourly_distribution]

# Generate total hourly consumption for each sol
sol_counter = 0
for season_index, season_length in enumerate([194, 178, 142, 154]):
    season_multiplier = season_multipliers[season_index]
    
    for sol in range(season_length):
        # Determine if there is a dust storm on this sol
        dust_storm = np.random.rand() < dust_storm_probability
        
        # Determine target daily consumption with seasonal adjustment and small variation (±3%)
        daily_target = base_daily_consumption * season_multiplier * (1 + np.random.uniform(-0.03, 0.03))
        
        # Generate hourly distribution for the day with peak times in morning and evening
        peak_hours = [5, 6, 17, 18]  # Example peak hours (morning and evening)
        hourly_consumption = generate_hourly_distribution(daily_target, day_hours, night_hours, peak_hours)
        
        # Apply dust storm reduction to nighttime non-essential consumption if applicable
        if dust_storm:
            for i in range(day_hours, day_hours + night_hours):
                hourly_consumption[i] *= dust_storm_reduction
        
        # Populate data for each hour of the sol
        for hour in range(hours_per_sol):
            data["Sol"].append(sol_counter + 1)  # Sol number
            data["Hour"].append(hour)
            data["Total_Energy_Consumption_kWh"].append(hourly_consumption[hour])

        # Increment sol counter
        sol_counter += 1

# Create DataFrame and save to CSV
df = pd.DataFrame(data)
file_path = "C:\\Users\\Aly Mohammed Masani\\Desktop\\University Documents\\Matlab Hackathon 2024\\martian_year_total_energy_consumption.csv"
df.to_csv(file_path, index=False)

print(f"CSV file saved at: {file_path}")
