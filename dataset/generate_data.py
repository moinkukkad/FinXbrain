import pandas as pd
import numpy as np
import os

# Define the number of samples
n_samples = 50000

# Set seed for reproducibility
np.random.seed(42)

# Generate synthetic data
age = np.random.randint(18, 75, size=n_samples)
income = np.random.uniform(15000, 800000, size=n_samples) # Monthly income in INR

# Expenses depend somewhat on income, but let's add more randomness
expenses_ratio = np.random.beta(a=5, b=2, size=n_samples) * 0.9 # Left-skewed
fixed_expenses = income * expenses_ratio

dependents = np.random.randint(0, 6, size=n_samples)

# EMI depends on income and age
has_emi = np.random.choice([0, 1], size=n_samples, p=[0.3, 0.7])
existing_emi = np.where(has_emi == 1, income * np.random.beta(a=2, b=5, size=n_samples), 0)

# Calculate savings rate
savings = income - fixed_expenses - existing_emi
savings_rate = np.clip(savings / income, 0, 1)

# Rule-based Risk Tolerance target generation to simulate realistic labeling
# 0 = Conservative, 1 = Moderate, 2 = Aggressive
risk_tolerance = np.zeros(n_samples)

for i in range(n_samples):
    score = 0
    
    # Age factor: younger -> more aggressive
    if age[i] < 35:
        score += 3
    elif age[i] < 55:
        score += 1
    else:
        score -= 2
        
    # Savings factor: higher savings -> can take more risk
    if savings_rate[i] > 0.5:
        score += 3
    elif savings_rate[i] > 0.2:
        score += 1
    else:
        score -= 2
        
    # Dependents factor: more dependents -> more conservative
    if dependents[i] > 3:
        score -= 2
    elif dependents[i] > 0:
        score -= 1
        
    # EMI factor: high EMI -> more conservative
    if existing_emi[i] > income[i] * 0.4:
        score -= 3
    elif existing_emi[i] > income[i] * 0.2:
        score -= 1
        
    # Add slight random noise to mimic human unpredictability, but keep it low to ensure high accuracy
    score += np.random.choice([-1, 0, 1], p=[0.02, 0.96, 0.02])
    
    if score >= 4:
        risk_tolerance[i] = 2 # Aggressive
    elif score >= 1:
        risk_tolerance[i] = 1 # Moderate
    else:
        risk_tolerance[i] = 0 # Conservative

# Create DataFrame
df = pd.DataFrame({
    'age': age,
    'income': income,
    'fixed_expenses': fixed_expenses,
    'dependents': dependents,
    'existing_emi': existing_emi,
    'savings_rate': savings_rate,
    'risk_tolerance': risk_tolerance
})

# Save to CSV
output_path = 'financial_profiles.csv'
df.to_csv(output_path, index=False)

print(f"Generated {n_samples} samples and saved to {output_path}")
