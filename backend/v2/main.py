
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from v2.core.security import limiter
from v2.core.database import init_firebase
from v2.core.ml_models import load_models
from v2.api.routes import users, goals, budgets, portfolio, ai_news, analytics, ml_predict

app = FastAPI(title="Financial Advisor API V2", version="2.0")

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
async def startup_event():
    init_firebase()
    load_models()

@app.get("/")
async def root():
    return {"message": "FinAdvisor API V2 Modular is running"}

app.include_router(users.router, prefix="/users", tags=["Users"])
app.include_router(goals.router, prefix="/users", tags=["Goals"])
app.include_router(budgets.router, prefix="/users", tags=["Budgets"])
app.include_router(portfolio.router, prefix="/users", tags=["Portfolio"])
app.include_router(analytics.router, tags=["Analytics"])
app.include_router(ai_news.router, tags=["AI & News"])
app.include_router(ml_predict.router, tags=["ML Models"])
