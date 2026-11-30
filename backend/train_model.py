import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.metrics import accuracy_score, classification_report
import joblib
import os

print("Loading synthetic dataset...")
dataset_path = '../dataset/financial_profiles.csv'

if not os.path.exists(dataset_path):
    print(f"Error: Dataset not found at {dataset_path}. Please run generate_data.py first.")
    exit(1)

df = pd.read_csv(dataset_path)

# Features: age, income, fixed_expenses, dependents, existing_emi, savings_rate
X = df[['age', 'income', 'fixed_expenses', 'dependents', 'existing_emi', 'savings_rate']]
# Target: risk_tolerance
y = df['risk_tolerance']

print("Splitting data into train/test sets...")
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

print("Scaling data...")
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

print("Training Random Forest Classifier...")
model = RandomForestClassifier(
    n_estimators=200, 
    max_depth=15,
    min_samples_split=5,
    random_state=42
)
model.fit(X_train_scaled, y_train)

print("Evaluating model...")
y_pred = model.predict(X_test_scaled)
accuracy = accuracy_score(y_test, y_pred)
print(f"Model Accuracy: {accuracy * 100:.2f}%")
print("\nClassification Report:")
print(classification_report(y_test, y_pred, target_names=["Conservative", "Moderate", "Aggressive"]))

print("Saving model to risk_model.pkl and scaler to scaler.pkl...")
joblib.dump(model, 'risk_model.pkl')
joblib.dump(scaler, 'scaler.pkl')
print("Done! The model and scaler are ready to be used by the Flask API.")
