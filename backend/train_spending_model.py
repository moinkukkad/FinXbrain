1   import pandas as pd
import xgboost as xgb
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, mean_squared_error
import numpy as np
import joblib

print("Loading transaction dataset...")
df = pd.read_csv("../dataset/transaction_history.csv")

print("Engineering features...")
df = df.sort_values(by=["user_id", "month_idx"])

df["lag_1"] = df.groupby("user_id")["total_expense"].shift(1)
df["lag_2"] = df.groupby("user_id")["total_expense"].shift(2)
df["lag_3"] = df.groupby("user_id")["total_expense"].shift(3)

df_clean = df.dropna().copy()

X = df_clean[["month_of_year", "lag_1", "lag_2", "lag_3"]]
y = df_clean["total_expense"]

print("Splitting data...")
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

print("Training XGBoost Regressor...")
model = xgb.XGBRegressor(
    n_estimators=100,
    learning_rate=0.1,
    max_depth=5,
    random_state=42
)

model.fit(X_train, y_train)

print("Evaluating model...")
y_pred = model.predict(X_test)
mae = mean_absolute_error(y_test, y_pred)
rmse = np.sqrt(mean_squared_error(y_test, y_pred))
print(f"Mean Absolute Error: {mae:.2f}")
print(f"Root Mean Squared Error: {rmse:.2f}")

print("Saving model to spending_model.pkl...")
joblib.dump(model, "spending_model.pkl")
print("Done!")
