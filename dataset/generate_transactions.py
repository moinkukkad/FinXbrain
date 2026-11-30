import pandas as pd
import numpy as np

n_users = 5000
n_months = 24

# Set seed for reproducibility
np.random.seed(42)

data = []

print("Generating synthetic time-series transaction data...")
for user_id in range(1, n_users + 1):
    # Base monthly expense for this user
    base_expense = np.random.uniform(10000, 100000)
    
    # User-specific volatility
    volatility = np.random.uniform(0.05, 0.20)
    
    for month_idx in range(n_months):
        # Calculate real month (e.g. 1 to 12)
        # Assume month_idx 0 is January of year 1
        month_of_year = (month_idx % 12) + 1
        
        # Seasonality: Higher expenses in Oct(10), Nov(11), Dec(12) due to festivals/holidays
        seasonal_multiplier = 1.0
        if month_of_year in [10, 11, 12]:
            seasonal_multiplier = np.random.uniform(1.1, 1.4)
            
        # Trend: 5% inflation over 24 months
        trend_multiplier = 1.0 + (month_idx * 0.05 / 24)
        
        # Random Noise
        noise_multiplier = np.random.normal(1.0, volatility)
        
        final_expense = base_expense * seasonal_multiplier * trend_multiplier * noise_multiplier
        
        data.append({
            "user_id": user_id,
            "month_idx": month_idx,
            "month_of_year": month_of_year,
            "total_expense": round(max(500, final_expense), 2)
        })

df = pd.DataFrame(data)
output_path = "transaction_history.csv"
df.to_csv(output_path, index=False)
print(f"Generated {len(df)} monthly transaction records and saved to {output_path}")
