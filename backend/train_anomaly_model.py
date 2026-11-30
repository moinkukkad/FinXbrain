import pandas as pd
import numpy as np
from sklearn.ensemble import IsolationForest
import joblib
import os

model_path = os.path.join(os.path.dirname(__file__), 'anomaly_model.pkl')

def train_anomaly_model():
    print("Generating synthetic transaction dataset for Anomaly Detection...")
    
    # Generate realistic transaction amounts for different categories
    np.random.seed(42)
    data = []
    categories = ['Groceries', 'Rent', 'Entertainment', 'Transport', 'Utilities']
    
    for _ in range(5000):
        cat = np.random.choice(categories)
        if cat == 'Groceries':
            amt = np.random.normal(50, 15)
        elif cat == 'Rent':
            amt = np.random.normal(1500, 200)
        elif cat == 'Entertainment':
            amt = np.random.normal(100, 40)
        elif cat == 'Transport':
            amt = np.random.normal(30, 10)
        elif cat == 'Utilities':
            amt = np.random.normal(120, 25)
        
        # Add some random high anomalies
        if np.random.random() < 0.01:
            amt *= np.random.uniform(5, 10)
            
        data.append({'Category': cat, 'Amount': abs(amt)})
        
    df = pd.DataFrame(data)
    
    # One-hot encode Category
    df_features = pd.get_dummies(df[['Category']])
    df_features['Amount'] = df['Amount']
    
    print("Training Isolation Forest...")
    # contamination=0.01 means we expect roughly 1% of transactions to be anomalies
    model = IsolationForest(n_estimators=100, contamination=0.01, random_state=42)
    model.fit(df_features)
    
    # Save the model
    joblib.dump(model, model_path)
    
    # Save feature columns
    feature_columns = list(df_features.columns)
    joblib.dump(feature_columns, os.path.join(os.path.dirname(__file__), 'anomaly_features.pkl'))
    
    print(f"Anomaly Detection model saved to {model_path}")

if __name__ == "__main__":
    train_anomaly_model()
