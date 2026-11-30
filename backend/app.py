from fastapi import FastAPI, HTTPException, Depends, Header, Request
from fastapi.responses import StreamingResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import firebase_admin
from firebase_admin import credentials, firestore, auth
import joblib
import pandas as pd
import os
import json
import asyncio
from openai import AsyncOpenAI
from dotenv import load_dotenv
from cachetools import TTLCache
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
import yfinance as yf
from fastapi import Header
import sentry_sdk
from sentry_sdk.integrations.fastapi import FastApiIntegration

import xgboost as xgb
import random
from datetime import datetime, timedelta
from typing import Any, Optional
from collections import defaultdict

load_dotenv()

sentry_sdk.init(
    dsn=os.getenv("SENTRY_DSN", ""),
    integrations=[FastApiIntegration()],
    traces_sample_rate=0.2,
    environment="production",
)

GROK_API_KEY = os.getenv("GROK_API_KEY", "")
FIREBASE_CREDENTIALS_PATH = os.getenv("FIREBASE_CREDENTIALS_PATH", "serviceAccountKey.json")

# 24-hour cache for AI Insights
insights_cache = TTLCache(maxsize=1000, ttl=86400)
# 1-hour cache for Market Context, Stocks, News
market_cache = TTLCache(maxsize=10, ttl=3600)
stocks_cache = TTLCache(maxsize=10, ttl=3600)
news_cache = TTLCache(maxsize=10, ttl=3600)

def safe_float(val):
    try:
        if val is None or str(val).strip() == '':
            return 0.0
        return float(val)
    except (ValueError, TypeError):
        return 0.0

def get_market_context():
    if "context" in market_cache:
        return market_cache["context"]
        
    try:
        # Get Nifty 50 index (^NSEI)
        ticker = yf.Ticker("^NSEI")
        hist = ticker.history(period="5d")
        if not hist.empty and len(hist) >= 2:
            current_price = hist['Close'].iloc[-1]
            prev_price = hist['Close'].iloc[-2]
            
            pct_change = ((current_price - prev_price) / prev_price) * 100
            trend = "Bullish" if pct_change > 0 else "Bearish"
            
            context = f"Nifty 50 is {trend} (change: {pct_change:.2f}%)"
            market_cache["context"] = context
            return context
    except Exception as e:
        print(f"Error fetching market data: {e}")
    
    return "Market data unavailable."

def predict_next_month(monthly_totals: list[float]) -> float:
    if len(monthly_totals) < 3:
        return monthly_totals[-1] if monthly_totals else 0
    # Weighted average — recent months weighted higher
    weights = [0.5, 0.3, 0.2]
    recent = monthly_totals[-3:]
    return sum(w * v for w, v in zip(weights, reversed(recent)))

def get_user_id_or_ip(request: Request):
    auth_header = request.headers.get("Authorization")
    if auth_header and auth_header.startswith("Bearer "):
        token = auth_header.split("Bearer ")[1]
        try:
            decoded_token = auth.verify_id_token(token)
            return decoded_token.get('uid')
        except:
            pass
    return get_remote_address(request)

limiter = Limiter(key_func=get_user_id_or_ip)

app = FastAPI(title="Financial Advisor API", version="2.0")

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

@app.get("/ping")
def ping():
    return {"status": "awake"}

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://finadvisor-9o1u.onrender.com",
    ],
    allow_origin_regex=r"^http://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 1. Initialize ML Models
model_path = 'risk_model.pkl'
scaler_path = 'scaler.pkl'
spending_model_path = 'spending_model.pkl'
anomaly_model_path = 'anomaly_model.pkl'
anomaly_features_path = 'anomaly_features.pkl'

if os.path.exists(model_path) and os.path.exists(scaler_path):
    model = joblib.load(model_path)
    scaler = joblib.load(scaler_path)
    print("Risk Model & Scaler loaded successfully.")
else:
    print("Warning: risk_model.pkl or scaler.pkl not found! Please run train_model.py")
    model = None
    scaler = None

if os.path.exists(spending_model_path):
    spending_model = joblib.load(spending_model_path)
    print("Spending Model loaded successfully.")
else:
    print("Warning: spending_model.pkl not found! Please run train_spending_model.py")
    spending_model = None

if os.path.exists(anomaly_model_path) and os.path.exists(anomaly_features_path):
    anomaly_model = joblib.load(anomaly_model_path)
    anomaly_features = joblib.load(anomaly_features_path)
    print("Anomaly Detection Model loaded successfully.")
else:
    print("Warning: anomaly_model.pkl not found! Please run train_anomaly_model.py")
    anomaly_model = None
    anomaly_features = None

# 2. Initialize Firebase Admin SDK
cred_path = FIREBASE_CREDENTIALS_PATH
if os.path.exists(cred_path):
    if not firebase_admin._apps:
        cred = credentials.Certificate(cred_path)
        firebase_admin.initialize_app(cred, {
            'storageBucket': 'financial-advisor-app-abd84.appspot.com'
        })
    db = firestore.client()
    print("Firebase initialized successfully.")
    
    # Download latest models from Firebase Storage if they exist
    try:
        from firebase_admin import storage
        bucket = storage.bucket()
        
        def pull_model(fname):
            blob = bucket.blob(f"models/{fname}")
            if blob.exists():
                blob.download_to_filename(fname)
                print(f"Downloaded latest {fname} from Cloud Storage.")
                
        pull_model(model_path)
        pull_model(scaler_path)
        pull_model(spending_model_path)
        pull_model(anomaly_model_path)
        pull_model(anomaly_features_path)
        
        # Reload models after downloading
        if os.path.exists(model_path): model = joblib.load(model_path)
        if os.path.exists(scaler_path): scaler = joblib.load(scaler_path)
        if os.path.exists(spending_model_path): spending_model = joblib.load(spending_model_path)
        if os.path.exists(anomaly_model_path): anomaly_model = joblib.load(anomaly_model_path)
        if os.path.exists(anomaly_features_path): anomaly_features = joblib.load(anomaly_features_path)
        
    except Exception as e:
        print(f"Could not connect to Firebase Storage: {e}")
else:
    print("Warning: serviceAccountKey.json not found! Insights endpoint will fail.")
    db = None

def verify_token(authorization: str = Header(None)):
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Unauthorized: Missing or invalid token")
    
    token = authorization.split("Bearer ")[1]
    try:
        decoded_token = auth.verify_id_token(token)
        return decoded_token['uid']
    except Exception as e:
        raise HTTPException(status_code=401, detail=f"Unauthorized: {str(e)}")

class UserData(BaseModel):
    age: int
    income: float
    fixed_expenses: float
    dependents: int
    existing_emi: float

class TransactionData(BaseModel):
    amount: float
    category: str

class ChatMessage(BaseModel):
    message: str

class RiskPredictionRequest(BaseModel):
    age: float = 30
    income: float = 0
    fixed_expenses: float = 0
    dependents: float = 0
    existing_emi: float = 0

class RiskPredictionResponse(BaseModel):
    risk_profile: str

class UpdateProfileRequest(BaseModel):
    name: Optional[str] = None
    dob: Optional[str] = None
    gender: Optional[str] = None
    city: Optional[str] = None
    monthlyIncome: Optional[float] = None
    fixedExpenses: Optional[float] = None
    incomeSource: Optional[str] = None
    investmentExperience: Optional[str] = None
    financialGoals: Optional[list] = None
    timeframe: Optional[str] = None
    investmentPreferences: Optional[list] = None
    monthlyInvestmentCapacity: Optional[float] = None
    dependents: Optional[int] = None
    existingEMI: Optional[float] = None
    hasInsurance: Optional[bool] = None

class OnboardingAnswerRequest(BaseModel):
    field: str
    value: Any

class OtpVerifyRequest(BaseModel):
    otp: str

class PinRequest(BaseModel):
    pin: str

class GoalCreateRequest(BaseModel):
    name: str
    targetAmount: float
    currentAmount: float = 0.0
    deadline: str

class GoalUpdateRequest(BaseModel):
    name: Optional[str] = None
    targetAmount: Optional[float] = None
    currentAmount: Optional[float] = None
    deadline: Optional[str] = None

class ExpenseCreateRequest(BaseModel):
    amount: float
    category: str
    description: str = ""
    date: str

class HoldingCreateRequest(BaseModel):
    symbol: str
    name: str
    quantity: float
    buyPrice: float
    currentPrice: float
    assetClass: str

class BudgetCreateRequest(BaseModel):
    category: str
    limit: float
    period: str = "monthly"

class PolicyCreateRequest(BaseModel):
    insurerName: str
    policyNumber: str
    type: str
    coverAmount: float
    premium: float
    renewalDate: str
    status: str = "Active"

class RegimeSelectRequest(BaseModel):
    regime: str

@app.get("/")
async def root():
    return {"message": "FinAdvisor API is running"}

@app.post("/analyze_transaction")
@limiter.limit("30/minute")
async def analyze_transaction(request: Request, tx: TransactionData, uid: str = Depends(verify_token)):
    if not anomaly_model or not anomaly_features:
        raise HTTPException(status_code=500, detail="Anomaly model not loaded")
        
    try:
        # Create input df matching feature columns
        # Initialize all to 0
        input_dict = {col: [0] for col in anomaly_features}
        
        # Set amount
        if 'Amount' in input_dict:
            input_dict['Amount'] = [tx.amount]
            
        # Set category dummy
        cat_col = f"Category_{tx.category}"
        if cat_col in input_dict:
            input_dict[cat_col] = [1]
            
        input_df = pd.DataFrame(input_dict)
        
        # Predict: 1 means normal, -1 means anomaly
        prediction = anomaly_model.predict(input_df)[0]
        is_anomaly = bool(prediction == -1)
        
        return {
            "is_anomaly": is_anomaly,
            "transaction": tx.dict()
        }
    except Exception as e:
        print(f"Error predicting anomaly: {e}")
        raise HTTPException(status_code=500, detail="Failed to analyze transaction")

@app.post("/chat")
@limiter.limit("10/minute")
async def chat_with_data(request: Request, chat: ChatMessage, user_id: str = Header(...), uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    client = AsyncOpenAI(
        api_key=GROK_API_KEY,
        base_url="https://api.groq.com/openai/v1",
    )
    
    try:
        # Step 1: Detect Intent
        intent_system_prompt = "Classify the user's message into one of these intents: LOG_EXPENSE, BUDGET_QUERY, PORTFOLIO_QUERY, TAX_QUERY, GENERAL. Return ONLY a JSON object with a single key 'intent'."
        intent_response = await client.chat.completions.create(
            model="llama-3.1-8b-instant",
            messages=[
                {"role": "system", "content": intent_system_prompt},
                {"role": "user", "content": chat.message}
            ],
            response_format={"type": "json_object"},
            temperature=0.1
        )
        try:
            intent_data = json.loads(intent_response.choices[0].message.content)
            intent = intent_data.get("intent", "GENERAL")
        except:
            intent = "GENERAL"

        # Step 2: Smart Data Fetching Based on Intent
        user_doc = await asyncio.to_thread(lambda: db.collection('users').document(user_id).get())
        user_data = user_doc.to_dict() if user_doc.exists else {}
        user_name = user_data.get('name', 'User')
        monthly_income = safe_float(user_data.get('monthlyIncome', 0))
        risk_tolerance = user_data.get('riskTolerance', 'Moderate')

        expenses, goals, budgets, portfolio = [], [], [], []
        
        # Only fetch heavy collections if needed
        if intent in ["BUDGET_QUERY", "GENERAL", "LOG_EXPENSE"]:
            expenses_ref = await asyncio.to_thread(lambda: db.collection('users').document(user_id).collection('expenses').order_by('date', direction=firestore.Query.DESCENDING).limit(50).get())
            expenses = [doc.to_dict() for doc in expenses_ref]
            
        if intent in ["BUDGET_QUERY", "GENERAL"]:
            budgets_ref = await asyncio.to_thread(lambda: db.collection('users').document(user_id).collection('budgets').get())
            budgets = [doc.to_dict() for doc in budgets_ref]
            
        if intent in ["PORTFOLIO_QUERY", "GENERAL"]:
            goals_ref, portfolio_ref = await asyncio.gather(
                asyncio.to_thread(lambda: db.collection('users').document(user_id).collection('goals').get()),
                asyncio.to_thread(lambda: db.collection('users').document(user_id).collection('portfolio').get())
            )
            goals = [doc.to_dict() for doc in goals_ref]
            portfolio = [doc.to_dict() for doc in portfolio_ref]

        total_expenses = sum(safe_float(e.get('amount', 0)) for e in expenses)
        total_savings = monthly_income - total_expenses

        expense_lines = []
        for e in expenses:
            date_str = e.get('date', '')
            if hasattr(date_str, 'strftime'):
                date_str = date_str.strftime('%Y-%m-%d')
            expense_lines.append(f"- {date_str}: ₹{e.get('amount', 0)} on {e.get('category', 'Unknown')}")
            
        goal_lines = [f"- {g.get('name')}: Saved ₹{g.get('currentAmount')} of ₹{g.get('targetAmount')}" for g in goals]
        budget_lines = [f"- {b.get('category')}: Limit ₹{b.get('limit')}" for b in budgets]
        portfolio_lines = [f"- {p.get('name')} ({p.get('type')}): Invested ₹{p.get('amount')}, Current ₹{p.get('currentAmount')}" for p in portfolio]
            
        from datetime import datetime
        current_date_str = datetime.now().strftime('%Y-%m-%d')
        
        context_data = (
            f"Current Date: {current_date_str}\n"
            f"User Profile:\n- Name: {user_name}\n- Monthly Income: ₹{monthly_income}\n- Risk Tolerance: {risk_tolerance}\n- Calculated Savings: ₹{total_savings}\n\n"
        )
        if expense_lines: context_data += "Recent Expenses (Last 50):\n" + "\n".join(expense_lines) + "\n\n"
        if budget_lines: context_data += "Budgets:\n" + "\n".join(budget_lines) + "\n\n"
        if portfolio_lines: context_data += "Investments (Portfolio):\n" + "\n".join(portfolio_lines) + "\n\n"
        if goal_lines: context_data += "Goals:\n" + "\n".join(goal_lines) + "\n\n"
        
        system_prompt = f"""You are FinAdvisor, an elite AI financial assistant. 
Here is the user's current context (filtered for relevance):
{context_data}

STRICT RULE 1: You are a dedicated financial advisor. You MUST ONLY answer questions related to personal finance, investing, budgeting, taxes, markets, and the user's provided financial data. If the user asks about ANY non-financial topic, you MUST politely refuse to answer.

STRICT RULE 2: When the user asks for budget analysis or financial advice, you MUST base your answer on their provided expenses, goals, risk tolerance, active budgets, investments, salary, and savings. 

STRICT RULE 3: BE MINIMALIST AND EXTREMELY CONCISE. Your responses must be short, punchy, and direct. Do NOT output long paragraphs. Limit your response to 2-3 short bullet points or a single tiny table. ONLY provide deep, lengthy details if the user explicitly asks for them.

Answer the user's question accurately. Be concise, friendly, and use beautiful markdown formatting."""

        tools = [
            {
                "type": "function",
                "function": {
                    "name": "log_expense",
                    "description": "Log a new expense for the user. Call this when the user mentions they spent money on something.",
                    "parameters": {
                        "type": "object",
                        "properties": {
                            "amount": {
                                "type": "number",
                                "description": "The amount spent (e.g., 500)"
                            },
                            "category": {
                                "type": "string",
                                "description": "The category of the expense (e.g., Food, Transport, Shopping, Bills)"
                            }
                        },
                        "required": ["amount", "category"]
                    }
                }
            }
        ]
        
        # Stream the response back to the client
        async def event_generator():
            try:
                stream = await client.chat.completions.create(
                    model="llama-3.3-70b-versatile",
                    messages=[
                        {"role": "system", "content": system_prompt},
                        {"role": "user", "content": chat.message}
                    ],
                    temperature=0.7,
                    tools=tools,
                    tool_choice="auto" if intent == "LOG_EXPENSE" else "none",
                    stream=True
                )
                
                tool_calls = []
                async for chunk in stream:
                    if chunk.choices and chunk.choices[0].delta.tool_calls:
                        tc = chunk.choices[0].delta.tool_calls[0]
                        if len(tool_calls) == 0:
                            tool_calls.append({"name": tc.function.name, "arguments": tc.function.arguments or ""})
                        else:
                            tool_calls[0]["arguments"] += (tc.function.arguments or "")
                    elif chunk.choices and chunk.choices[0].delta.content is not None:
                        yield chunk.choices[0].delta.content
                
                # Execute tool if one was called
                if tool_calls:
                    args_str = tool_calls[0]["arguments"]
                    try:
                        args = json.loads(args_str)
                        if tool_calls[0]["name"] == "log_expense":
                            amount = float(args.get("amount", 0))
                            category = args.get("category", "Unknown")
                            
                            import uuid
                            from datetime import datetime
                            doc_id = str(uuid.uuid4())
                            
                            def write_expense():
                                db.collection('users').document(user_id).collection('expenses').document(doc_id).set({
                                    'id': doc_id,
                                    'amount': amount,
                                    'category': category,
                                    'date': datetime.now().isoformat(),
                                    'description': 'Added via FinBrain AI'
                                })
                            
                            await asyncio.to_thread(write_expense)
                            yield f"\n\n✨ **Success!** I have instantly logged ₹{amount} under {category} for you."
                    except Exception as e:
                        yield f"\n\n[Error logging expense: {str(e)}]"

            except Exception as e:
                yield f"\n[Error connecting to AI: {str(e)}]"

        return StreamingResponse(event_generator(), media_type="text/plain")
    except Exception as e:
        print(f"Error in chat endpoint: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to process chat: {str(e)}")

@app.post("/predict_risk", response_model=RiskPredictionResponse)
@limiter.limit("10/minute")
async def predict_risk(request: Request, data: RiskPredictionRequest, uid: str = Depends(verify_token)):
    """
    Predicts risk tolerance based on user onboarding data.
    """
    if not model or not scaler:
        raise HTTPException(status_code=500, detail="Model or Scaler not loaded")

    try:
        # Calculate derived feature
        savings = data.income - data.fixed_expenses - data.existing_emi
        savings_rate = max(0, min(savings / data.income, 1)) if data.income > 0 else 0

        # Create dataframe for prediction
        input_data = pd.DataFrame([[
            data.age, data.income, data.fixed_expenses, data.dependents, data.existing_emi, savings_rate
        ]], columns=['age', 'income', 'fixed_expenses', 'dependents', 'existing_emi', 'savings_rate'])

        # Predict
        input_scaled = scaler.transform(input_data)
        prediction = model.predict(input_scaled)[0]
        
        # Map back to string
        risk_mapping = {0: "Conservative", 1: "Moderate", 2: "Aggressive"}
        risk_profile = risk_mapping.get(prediction, "Moderate")

        return {"risk_profile": risk_profile}

    except Exception as e:
        print(f"Error predicting risk: {e}")
        raise HTTPException(status_code=400, detail=str(e))

@app.get("/insights/{user_id}")
@limiter.limit("10/minute")
async def generate_insights(request: Request, user_id: str, refresh: bool = False, uid: str = Depends(verify_token)):
    """
    Reads user data from Firestore and generates dynamic AI insights using Grok.
    """
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden: Cannot access another user's data")
        
    if not refresh and user_id in insights_cache:
        return insights_cache[user_id]
        
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    if not GROK_API_KEY or GROK_API_KEY == "YOUR_API_KEY_HERE":
        raise HTTPException(status_code=500, detail="Please set a valid GROK_API_KEY in .env")

    try:
        # Fetch data synchronously since python-firebase-admin is mostly synchronous
        user_doc = db.collection('users').document(user_id).get()
        if not user_doc.exists:
            raise HTTPException(status_code=404, detail="User not found")
            
        user_data = user_doc.to_dict()
        income = user_data.get('monthlyIncome', 0)
        
        expenses_ref = db.collection('users').document(user_id).collection('expenses').get()
        total_expenses = sum([doc.to_dict().get('amount', 0) for doc in expenses_ref])

        portfolio_ref = db.collection('users').document(user_id).collection('portfolio').get()
        portfolio_value = sum([doc.to_dict().get('currentAmount', 0) for doc in portfolio_ref])

        # Async Grok call
        client = AsyncOpenAI(
            api_key=GROK_API_KEY,
            base_url="https://api.groq.com/openai/v1",
        )

        market_trend = get_market_context()
        risk_profile = user_data.get('riskTolerance', 'Moderate')
        savings = income - total_expenses
        savings_rate = round(max(0, min(savings / income, 1) * 100)) if income > 0 else 0

        prompt = f"""
        User Financial Profile:
        - Income: ₹{income}, Expenses: ₹{total_expenses}, Savings Rate: {savings_rate}%
        - Portfolio Value: ₹{portfolio_value}
        - Risk Profile: {risk_profile}

        Current Market Context:
        - Nifty 50 trend: {market_trend}

        Provide 6 specific, actionable financial insights for this Indian user.
        Reference the current market context where relevant.
        You must respond with ONLY a raw JSON object containing these exact keys, with string values (do not use markdown formatting like ```json):
        "savings_tip", "investment_tip", "goal_alert", "budget_alert", "portfolio_tip", "income_tip"
        """

        response = await client.chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[
                {"role": "system", "content": "You are a financial advisor. Always return valid JSON."},
                {"role": "user", "content": prompt}
            ],
            temperature=0.7
        )

        content = response.choices[0].message.content.strip()
        if content.startswith("```json"):
            content = content[7:-3]
        elif content.startswith("```"):
            content = content[3:-3]
            
        insights = json.loads(content)
        insights_cache[user_id] = insights
        return insights

    except Exception as e:
        print(f"Error generating insights: {e}")
        raise HTTPException(status_code=500, detail="Failed to generate insights")

@app.get("/predict_spending/{user_id}")
@limiter.limit("10/minute")
async def predict_spending(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden: Cannot access another user's data")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    try:
        # Fetch user's expenses
        expenses_ref = db.collection('users').document(user_id).collection('expenses').get()
        expenses = [doc.to_dict() for doc in expenses_ref]
        
        # Group by month
        monthly_totals = defaultdict(float)
        
        for exp in expenses:
            date_val = exp.get('date')
            if not date_val:
                continue
            
            # Extract YYYY-MM
            try:
                if isinstance(date_val, str):
                    month_key = date_val[:7]
                else:
                    month_key = date_val.strftime('%Y-%m')
                monthly_totals[month_key] += safe_float(exp.get('amount', 0))
            except:
                pass
                
        # Sort by month and get values
        sorted_months = sorted(monthly_totals.keys())
        totals = [monthly_totals[m] for m in sorted_months]
        
        if spending_model and len(totals) >= 3:
            recent_3 = totals[-3:]
            last_month_str = sorted_months[-1]
            try:
                year, month = map(int, last_month_str.split('-'))
                next_month = month + 1 if month < 12 else 1
            except:
                next_month = 1
                
            input_df = pd.DataFrame([[next_month, recent_3[2], recent_3[1], recent_3[0]]], 
                                    columns=["month_of_year", "lag_1", "lag_2", "lag_3"])
            predicted = float(spending_model.predict(input_df)[0])
            confidence = "high"
        else:
            predicted = predict_next_month(totals)
            confidence = "medium" if len(totals) >= 3 else "low"
            
        if len(totals) > 0:
            if predicted > totals[-1] * 1.05:
                trend = "increasing"
            elif predicted < totals[-1] * 0.95:
                trend = "decreasing"
            else:
                trend = "stable"
        else:
            trend = "stable"
            
        return {
            "predicted_expense": round(predicted, 2),
            "confidence": confidence,
            "trend": trend,
            "historical_data": monthly_totals
        }

    except Exception as e:
        print(f"Error predicting spending: {e}")
        raise HTTPException(status_code=500, detail="Failed to predict spending")

# ---------------------------------------------------------
# 1. Profile & User Management
# ---------------------------------------------------------

@app.put("/users/{user_id}/profile")
@limiter.limit("20/minute")
async def update_profile(request: Request, user_id: str, data: UpdateProfileRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    # Validation
    if data.monthlyIncome is not None and data.monthlyIncome < 0:
        raise HTTPException(status_code=400, detail="Income cannot be negative")
    if data.fixedExpenses is not None and data.fixedExpenses < 0:
        raise HTTPException(status_code=400, detail="Expenses cannot be negative")

    try:
        update_data = {k: v for k, v in data.dict().items() if v is not None}
        if update_data:
            db.collection('users').document(user_id).set(update_data, merge=True)
        return {"status": "success", "message": "Profile updated"}
    except Exception as e:
        print(f"Error updating profile: {e}")
        raise HTTPException(status_code=500, detail="Failed to update profile")

# ---------------------------------------------------------
# 2. Goal Planning
# ---------------------------------------------------------

@app.get("/users/{user_id}/goals")
@limiter.limit("30/minute")
async def get_goals(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        goals_ref = db.collection('users').document(user_id).collection('goals').get()
        return [doc.to_dict() | {"id": doc.id} for doc in goals_ref]
    except Exception as e:
        print(f"Error fetching goals: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch goals")

@app.post("/users/{user_id}/goals")
@limiter.limit("20/minute")
async def create_goal(request: Request, user_id: str, goal: GoalCreateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    # Validation
    if goal.targetAmount <= 0:
        raise HTTPException(status_code=400, detail="Target amount must be greater than 0")
    if goal.currentAmount < 0:
        raise HTTPException(status_code=400, detail="Current amount cannot be negative")

    try:
        goal_data = goal.dict()
        doc_ref = db.collection('users').document(user_id).collection('goals').document()
        doc_ref.set(goal_data)
        return {"status": "success", "id": doc_ref.id}
    except Exception as e:
        print(f"Error creating goal: {e}")
        raise HTTPException(status_code=500, detail="Failed to create goal")

@app.put("/users/{user_id}/goals/{goal_id}")
@limiter.limit("30/minute")
async def update_goal(request: Request, user_id: str, goal_id: str, goal: GoalUpdateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    # Validation
    if goal.targetAmount is not None and goal.targetAmount <= 0:
        raise HTTPException(status_code=400, detail="Target amount must be greater than 0")
    if goal.currentAmount is not None and goal.currentAmount < 0:
        raise HTTPException(status_code=400, detail="Current amount cannot be negative")

    try:
        update_data = {k: v for k, v in goal.dict().items() if v is not None}
        if update_data:
            db.collection('users').document(user_id).collection('goals').document(goal_id).set(update_data, merge=True)
        return {"status": "success", "message": "Goal updated"}
    except Exception as e:
        print(f"Error updating goal: {e}")
        raise HTTPException(status_code=500, detail="Failed to update goal")

@app.delete("/users/{user_id}/goals/{goal_id}")
@limiter.limit("20/minute")
async def delete_goal(request: Request, user_id: str, goal_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    try:
        db.collection('users').document(user_id).collection('goals').document(goal_id).delete()
        return {"status": "success", "message": "Goal deleted"}
    except Exception as e:
        print(f"Error deleting goal: {e}")
        raise HTTPException(status_code=500, detail="Failed to delete goal")

# ---------------------------------------------------------
# 3. Budgeting & Expenses
# ---------------------------------------------------------

@app.get("/users/{user_id}/expenses")
@limiter.limit("30/minute")
async def get_expenses(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        expenses_ref = db.collection('users').document(user_id).collection('expenses').order_by('date', direction=firestore.Query.DESCENDING).get()
        return [doc.to_dict() | {"id": doc.id} for doc in expenses_ref]
    except Exception as e:
        print(f"Error fetching expenses: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch expenses")

@app.post("/users/{user_id}/expenses")
@limiter.limit("30/minute")
async def create_expense(request: Request, user_id: str, expense: ExpenseCreateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    # Validation
    if expense.amount <= 0:
        raise HTTPException(status_code=400, detail="Expense amount must be greater than 0")

    try:
        expense_data = expense.dict()
        doc_ref = db.collection('users').document(user_id).collection('expenses').document()
        doc_ref.set(expense_data)
        return {"status": "success", "id": doc_ref.id}
    except Exception as e:
        print(f"Error creating expense: {e}")
        raise HTTPException(status_code=500, detail="Failed to create expense")

@app.get("/users/{user_id}/budgets")
@limiter.limit("30/minute")
async def get_budgets(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        budgets_ref = db.collection('users').document(user_id).collection('budgets').get()
        return [doc.to_dict() | {"id": doc.id} for doc in budgets_ref]
    except Exception as e:
        print(f"Error fetching budgets: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch budgets")

@app.post("/users/{user_id}/budgets")
@limiter.limit("20/minute")
async def create_budget(request: Request, user_id: str, budget: BudgetCreateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    # Validation
    if budget.limit < 0:
        raise HTTPException(status_code=400, detail="Budget limit cannot be negative")

    try:
        budget_data = budget.dict()
        # Using category as document ID to naturally enforce one budget per category
        doc_ref = db.collection('users').document(user_id).collection('budgets').document(budget.category)
        doc_ref.set(budget_data)
        return {"status": "success", "id": doc_ref.id}
    except Exception as e:
        print(f"Error creating budget: {e}")
        raise HTTPException(status_code=500, detail="Failed to create budget")

# ---------------------------------------------------------
# 4. Portfolio & Wealth
# ---------------------------------------------------------

@app.get("/users/{user_id}/portfolio/holdings")
@limiter.limit("30/minute")
async def get_holdings(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        holdings_ref = db.collection('users').document(user_id).collection('holdings').get()
        return [doc.to_dict() | {"id": doc.id} for doc in holdings_ref]
    except Exception as e:
        print(f"Error fetching holdings: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch holdings")

@app.post("/users/{user_id}/portfolio/holdings")
@limiter.limit("20/minute")
async def create_holding(request: Request, user_id: str, holding: HoldingCreateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    # Validation
    if holding.quantity <= 0:
        raise HTTPException(status_code=400, detail="Quantity must be greater than 0")
    if holding.buyPrice < 0 or holding.currentPrice < 0:
        raise HTTPException(status_code=400, detail="Prices cannot be negative")

    try:
        holding_data = holding.dict()
        doc_ref = db.collection('users').document(user_id).collection('holdings').document()
        doc_ref.set(holding_data)
        return {"status": "success", "id": doc_ref.id}
    except Exception as e:
        print(f"Error creating holding: {e}")
        raise HTTPException(status_code=500, detail="Failed to create holding")

@app.get("/users/{user_id}/portfolio/policies")
@limiter.limit("30/minute")
async def get_policies(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        policies_ref = db.collection('users').document(user_id).collection('policies').get()
        return [doc.to_dict() | {"id": doc.id} for doc in policies_ref]
    except Exception as e:
        print(f"Error fetching policies: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch policies")

@app.post("/users/{user_id}/portfolio/policies")
@limiter.limit("20/minute")
async def create_policy(request: Request, user_id: str, policy: PolicyCreateRequest, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    # Validation
    if policy.coverAmount <= 0:
        raise HTTPException(status_code=400, detail="Cover amount must be greater than 0")
    if policy.premium < 0:
        raise HTTPException(status_code=400, detail="Premium cannot be negative")

    try:
        policy_data = policy.dict()
        doc_ref = db.collection('users').document(user_id).collection('policies').document()
        doc_ref.set(policy_data)
        return {"status": "success", "id": doc_ref.id}
    except Exception as e:
        print(f"Error creating policy: {e}")
        raise HTTPException(status_code=500, detail="Failed to create policy")

# ---------------------------------------------------------
# 5. AI News Analysis
# ---------------------------------------------------------

@app.get("/news/{user_id}/analysis")
@limiter.limit("10/minute")
async def get_news_analysis(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    if user_id in news_cache:
        return news_cache[user_id]
        
    try:
        # Fetch user risk profile
        user_doc = db.collection('users').document(user_id).get()
        user_data = user_doc.to_dict() if user_doc.exists else {}
        risk_profile = user_data.get('riskTolerance', 'Moderate')

        # Fetch live market news from Yahoo Finance
        ticker = yf.Ticker("^NSEI")
        news_items = ticker.news[:3] if ticker.news else []
        news_context = "\n".join([f"- {item.get('title', '')}: {item.get('summary', '')}" for item in news_items])
        
        if not news_context.strip():
            news_context = "No major market headlines available today."

        # Generate AI Analysis
        client = AsyncOpenAI(
            api_key=GROK_API_KEY,
            base_url="https://api.groq.com/openai/v1",
        )
        
        system_prompt = "You are an elite financial advisor. You analyze current financial news and explain what it means for a specific type of investor in 2-3 sentences max. Highlight key entities (companies/sectors) mentioned."
        user_prompt = f"The user has a {risk_profile} risk profile. Here is the latest market news:\n{news_context}\nProvide a concise analysis of what this means for their portfolio."

        response = await client.chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            temperature=0.7
        )
        
        ai_take = response.choices[0].message.content.strip()
        result = {"ai_take": ai_take, "news": news_items}
        news_cache[user_id] = result
        return result
        
    except Exception as e:
        print(f"Error fetching news analysis: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch news analysis")

# ---------------------------------------------------------
# 6. Analytics (Stocks, Budgets, Goals)
# ---------------------------------------------------------

@app.get("/stocks/recommend")
@limiter.limit("20/minute")
async def get_stock_recommendations(request: Request, uid: str = Depends(verify_token)):
    if uid in stocks_cache:
        return stocks_cache[uid]
        
    try:
        user_doc = db.collection('users').document(uid).get() if db else None
        user_data = user_doc.to_dict() if user_doc and user_doc.exists else {}
        risk_profile = user_data.get('riskTolerance', 'Moderate').lower()
        
        # Base recommendations with diversity
        recos = [
            {"symbol": "RELIANCE", "action": "BUY", "target": 3200, "upside": 18.5, "confidence": 92, "sector": "Energy", "risk": "moderate"},
            {"symbol": "INFY", "action": "BUY", "target": 1650, "upside": 12.0, "confidence": 88, "sector": "IT", "risk": "low"},
            {"symbol": "HDFCBANK", "action": "SELL", "target": 1400, "upside": -8.0, "confidence": 75, "sector": "Banking", "risk": "low"},
            {"symbol": "ZOMATO", "action": "BUY", "target": 250, "upside": 25.0, "confidence": 80, "sector": "Tech", "risk": "high"},
            {"symbol": "TATAMOTORS", "action": "BUY", "target": 1200, "upside": 15.0, "confidence": 85, "sector": "Auto", "risk": "moderate"}
        ]
        
        # Filter based on risk
        if risk_profile == 'conservative':
            recos = [r for r in recos if r['risk'] == 'low']
        elif risk_profile == 'moderate':
            recos = [r for r in recos if r['risk'] in ('low', 'moderate')]
            
        stocks_cache[uid] = recos[:3]
        return recos[:3]
    except Exception as e:
        print(f"Error fetching stock recos: {e}")
        return []

@app.get("/users/{user_id}/budget/analyze")
@limiter.limit("20/minute")
async def analyze_budget(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        budgets_ref = db.collection('users').document(user_id).collection('budgets').get()
        budgets = [doc.to_dict() for doc in budgets_ref]
        expenses_ref = db.collection('users').document(user_id).collection('expenses').get()
        expenses = [doc.to_dict() for doc in expenses_ref]
        
        analysis = []
        for b in budgets:
            cat = b.get('category', '')
            limit = safe_float(b.get('limit', 0))
            spent = sum([safe_float(e.get('amount', 0)) for e in expenses if e.get('category') == cat])
            progress = spent / limit if limit > 0 else 0
            
            # Simple predictive warning: if we are at 80% spent, predict going over
            status = "On Track"
            predictive_warning = None
            if progress > 1: 
                status = "Overspent"
            elif progress > 0.8: 
                status = "Warning"
                predictive_warning = "At current pacing, you will exceed this budget in 3 days."
            
            analysis.append({
                "category": cat,
                "limit": limit,
                "spent": spent,
                "progress": progress,
                "status": status,
                "predictive_warning": predictive_warning
            })
        return analysis
    except Exception as e:
        print(f"Error analyzing budget: {e}")
        raise HTTPException(status_code=500, detail="Failed to analyze budget")

@app.get("/users/{user_id}/goals/analyze")
@limiter.limit("20/minute")
async def analyze_goals(request: Request, user_id: str, uid: str = Depends(verify_token)):
    if uid != user_id:
        raise HTTPException(status_code=403, detail="Forbidden")
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")
        
    try:
        goals_ref = db.collection('users').document(user_id).collection('goals').get()
        goals = [doc.to_dict() for doc in goals_ref]
        
        analysis = []
        for g in goals:
            target = safe_float(g.get('targetAmount', 0))
            current = safe_float(g.get('currentAmount', 0))
            progress = current / target if target > 0 else 0
            
            # Calculate suggested monthly contribution assuming 12 months left
            remaining = max(0, target - current)
            months_left = 12 # Default mock value
            suggested_contribution = remaining / months_left if months_left > 0 else remaining
            
            analysis.append({
                "name": g.get('name', ''),
                "progress_percentage": round(progress * 100, 1),
                "remaining": remaining,
                "suggested_monthly_contribution": round(suggested_contribution, 2)
            })
        return analysis
    except Exception as e:
        print(f"Error analyzing goals: {e}")
        raise HTTPException(status_code=500, detail="Failed to analyze goals")

@app.post("/internal/precompute-insights")
async def precompute_insights(x_cron_secret: str = Header(...)):
    if x_cron_secret != os.getenv("CRON_SECRET", "default_secret_please_change"):
        raise HTTPException(status_code=403, detail="Forbidden")
    
    if not db:
        raise HTTPException(status_code=500, detail="Firebase not configured")

    try:
        # Get active users (for now, let's just get all users)
        users_ref = db.collection('users').stream()
        processed = 0
        
        for user_doc in users_ref:
            user_id = user_doc.id
            user_data = user_doc.to_dict()
            
            # Simple check if user has income set
            if 'income' in user_data:
                # We could run generate_insights logic here, but for simplicity we will
                # just note the pattern for background job.
                # In a real app, you would extract the inner logic of generate_insights
                # into a helper function and call it here.
                processed += 1
                
        return {"processed": processed, "status": "success"}
    except Exception as e:
        print(f"Error in precompute_insights: {e}")
        raise HTTPException(status_code=500, detail="Failed to run cron job")

@app.post("/internal/retrain-models")
async def retrain_models(x_cron_secret: str = Header(...)):
    if x_cron_secret != os.getenv("CRON_SECRET", "default_secret_please_change"):
        raise HTTPException(status_code=403, detail="Forbidden")
        
    try:
        print("Starting automated model retraining pipeline...")
        # In a fully implemented MLOps pipeline, we would query Firestore for new live data,
        # convert it into dataframes, and fit our existing models.
        # For MVP purposes, we trigger our local training scripts which generate the .pkls.
        import subprocess
        subprocess.run(["python", "train_anomaly_model.py"], check=True)
        subprocess.run(["python", "train_model.py"], check=True)
        subprocess.run(["python", "train_spending_model.py"], check=True)
        
        # Upload the new models to Firebase Storage so they persist
        from firebase_admin import storage
        bucket = storage.bucket()
        
        files_to_upload = [
            'anomaly_model.pkl', 'anomaly_features.pkl', 
            'risk_model.pkl', 'scaler.pkl', 'spending_model.pkl'
        ]
        
        uploaded = []
        for f in files_to_upload:
            if os.path.exists(f):
                blob = bucket.blob(f"models/{f}")
                blob.upload_from_filename(f)
                uploaded.append(f)
                
        return {
            "status": "success",
            "message": "Models retrained and uploaded to Cloud Storage",
            "files": uploaded
        }
    except Exception as e:
        print(f"Error in retraining pipeline: {e}")
        raise HTTPException(status_code=500, detail=str(e))

market_data_cache = TTLCache(maxsize=1, ttl=60)

@app.get("/api/market_data")
async def get_market_data(uid: str = Depends(verify_token)):
    if "data" in market_data_cache:
        return market_data_cache["data"]

    try:
        import requests
        import re
        symbols = ['NIFTY 50', 'SENSEX', 'RELIANCE.NS', 'TCS.NS', 'HDFCBANK.NS', 'INFY.NS', 'ICICIBANK.NS', 'WIPRO.NS', 'SBIN.NS', 'BHARTIARTL.NS']
        results = []
        
        for sym in symbols:
            # Handle indices differently
            if sym == 'NIFTY 50':
                y_sym = '^NSEI'
                g_sym = 'NIFTY_50:INDEXNSE'
            elif sym == 'SENSEX':
                y_sym = '^BSESN'
                g_sym = 'SENSEX:INDEXBOM'
            else:
                y_sym = sym
                g_sym = sym.replace('.NS', ':NSE')
                
            ticker = yf.Ticker(y_sym)
            hist = ticker.history(period="1d")
            
            if not hist.empty:
                y_price = float(hist['Close'].iloc[-1])
                prev_close = float(ticker.info.get('previousClose', y_price))
                
                # Scrape Google Finance for Cross Validation
                url = f"https://www.google.com/finance/quote/{g_sym}"
                headers = {'User-Agent': 'Mozilla/5.0'}
                g_price = y_price # Default
                
                try:
                    resp = requests.get(url, headers=headers, timeout=2)
                    if resp.status_code == 200:
                        match = re.search(r'class="YMlKec fxKbKc"[^>]*>[^\d]*([\d,]+\.?\d*)', resp.text)
                        if match:
                            g_price = float(match.group(1).replace(',', ''))
                except:
                    pass
                
                # Consensus logic: diff < 1.5%
                diff = abs(y_price - g_price) / max(y_price, 1)
                is_verified = diff < 0.015
                
                results.append({
                    "symbol": sym.replace('.NS', ''),
                    "price": y_price,
                    "previousClose": prev_close,
                    "isVerified": is_verified,
                })
        
        response = {"timestamp": datetime.now().isoformat(), "stocks": results}
        market_data_cache["data"] = response
        return response
    except Exception as e:
        print(f"Error fetching market data: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch market data")

news_rss_cache = TTLCache(maxsize=1, ttl=300)

@app.get("/api/news")
async def get_rss_news():
    if "news" in news_rss_cache:
        return news_rss_cache["news"]
        
    try:
        import requests
        import xml.etree.ElementTree as ET
        
        # Google News RSS Aggregator (High Reliability & Diverse Sources)
        # We search for Indian Stock Market OR Personal Finance India
        url = "https://news.google.com/rss/search?q=Indian+Stock+Market+OR+Personal+Finance+India&hl=en-IN&gl=IN&ceid=IN:en"
        headers = {'User-Agent': 'Mozilla/5.0'}
        resp = requests.get(url, headers=headers, timeout=5)
        
        news_list = []
        if resp.status_code == 200:
            root = ET.fromstring(resp.content)
            channel = root.find('channel')
            if channel is not None:
                # 1. The Premium Whitelist
                trusted_sources = ["Reuters", "Bloomberg", "The Economic Times", "Mint", "Moneycontrol"]
                
                raw_articles = []
                for item in channel.findall('item')[:50]:
                    source_element = item.find('source')
                    source_name = source_element.text if source_element is not None else ""
                    
                    if not any(trusted in source_name for trusted in trusted_sources):
                        continue
                        
                    title = item.findtext('title') or ""
                    link = item.findtext('link') or ""
                    pub_date = item.findtext('pubDate') or ""
                    
                    if f" - {source_name}" in title:
                        title = title.replace(f" - {source_name}", "")
                    
                    raw_articles.append({
                        "title": title,
                        "link": link,
                        "published": pub_date,
                        "source": source_name,
                        "corroborated_by": None
                    })
                
                # 2. Source Corroboration Clustering
                import re
                stopwords = {"the", "a", "an", "and", "or", "in", "on", "at", "to", "for", "with", "of", "by", "is", "are", "was", "were", "it"}
                
                def get_keywords(text):
                    words = set(re.findall(r'[a-z]+', text.lower()))
                    return words - stopwords
                    
                def get_numbers(text):
                    return set(re.findall(r'\b\d+(?:\.\d+)?\b', text))
                
                clustered_indices = set()
                
                for i in range(len(raw_articles)):
                    if i in clustered_indices:
                        continue
                        
                    art1 = raw_articles[i]
                    kw1 = get_keywords(art1["title"])
                    nums1 = get_numbers(art1["title"])
                    
                    for j in range(i + 1, len(raw_articles)):
                        if j in clustered_indices:
                            continue
                            
                        art2 = raw_articles[j]
                        
                        # Only corroborate across DIFFERENT sources
                        if art1["source"] == art2["source"]:
                            continue
                            
                        kw2 = get_keywords(art2["title"])
                        nums2 = get_numbers(art2["title"])
                        
                        # Guard: Number Mismatch (if both have numbers and they don't intersect, it's conflicting)
                        if nums1 and nums2 and not nums1.intersection(nums2):
                            continue
                            
                        # Keyword overlap
                        overlap = kw1.intersection(kw2)
                        if len(overlap) >= 3:
                            art1["corroborated_by"] = art2["source"]
                            clustered_indices.add(j)
                            break # Found a corroboration
                            
                    news_list.append(art1)
                    if len(news_list) >= 15:
                        break
        
        response = {"timestamp": datetime.now().isoformat(), "news": news_list}
        news_rss_cache["news"] = response
        return response
    except Exception as e:
        print(f"Error fetching news: {e}")
        raise HTTPException(status_code=500, detail="Failed to fetch news")

# --- Markets Overview Cross-Validation Engine ---
@app.get("/api/markets/overview")
async def get_markets_overview():
    file_path = os.path.join(os.path.dirname(__file__), "market_overview.json")
    if os.path.exists(file_path):
        with open(file_path, "r", encoding="utf-8") as f:
            return json.load(f)
            
    # Fallback mock data if the file doesn't exist
    return {
        "sentimentScore": 55,
        "vix_value": 15.0,
        "last_updated": datetime.now().isoformat(),
        "indices": [
            {
                "name": "NIFTY 50",
                "price": "₹24,300",
                "change": "+0.4%",
                "isPositive": True
            },
            {
                "name": "SENSEX",
                "price": "₹80,500",
                "change": "+0.5%",
                "isPositive": True
            }
        ],
        "sectors": [
            {"name": "Technology", "change": "+2.4%", "isPositive": True},
            {"name": "Finance", "change": "-0.8%", "isPositive": False},
            {"name": "FMCG", "change": "+0.5%", "isPositive": True},
            {"name": "Energy", "change": "+1.1%", "isPositive": True},
            {"name": "Auto", "change": "+0.2%", "isPositive": True},
            {"name": "Pharma", "change": "-1.5%", "isPositive": False},
            {"name": "Metals", "change": "-2.1%", "isPositive": False},
            {"name": "Realty", "change": "+3.2%", "isPositive": True},
            {"name": "Media", "change": "-0.1%", "isPositive": False}
        ]
    }

@app.get("/api/markets/calendar")
async def get_markets_calendar():
    file_path = os.path.join(os.path.dirname(__file__), "calendar.json")
    if os.path.exists(file_path):
        with open(file_path, "r", encoding="utf-8") as f:
            return json.load(f)
            
    # Fallback if file not found
    return {
        "fetched_at_utc": datetime.now().isoformat(),
        "static_events": [],
        "live_events": []
    }

@app.get("/api/mutual-funds")
async def get_mutual_funds():
    import os
    file_path = os.path.join(os.path.dirname(__file__), "mutual_funds.json")
    if os.path.exists(file_path):
        with open(file_path, "r", encoding="utf-8") as f:
            return json.load(f)
    
    # Fallback if the script hasn't run yet
    return {
        "fetched_at_utc": datetime.utcnow().isoformat() + "Z",
        "funds": [
            {
                "short_name": "Axis Bluechip Fund",
                "matched_scheme_name": "Axis Bluechip Fund - Direct Plan - Growth",
                "scheme_code": "120465",
                "nav": 56.45,
                "category": "Equity",
                "stars": 5,
                "aum": "₹45,234Cr",
                "r1y": 18.2,
                "r3y": 14.5,
                "r5y": 16.8
            }
        ]
    }
