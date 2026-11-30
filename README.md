# FinBrain - AI Financial Advisor

Welcome to FinBrain! This project consists of a Python FastAPI backend (for real-time market data, AI chat, and news aggregation) and a Flutter frontend.

## 🚀 How to Run the Project

### 1. Start the Backend (Python)
The backend requires Python 3 to be installed.

1. Open a terminal and navigate to the `backend` folder:
   ```bash
   cd backend
   ```
2. Create a virtual environment and activate it:
   - **Windows:** `python -m venv venv` then `.\venv\Scripts\activate`
   - **Mac/Linux:** `python3 -m venv venv` then `source venv/bin/activate`
3. Install the required dependencies:
   ```bash
   pip install -r requirements.txt
   ```
   *(If requirements.txt is missing, run: `pip install fastapi uvicorn yfinance pydantic requests`)*
4. Start the backend server:
   ```bash
   uvicorn app:app --reload --host 127.0.0.1 --port 8000
   ```
   *The backend should now be running at http://127.0.0.1:8000*

### 2. Start the Frontend (Flutter)
The frontend requires the Flutter SDK to be installed.

1. Open a new terminal and navigate to the `frontend` folder:
   ```bash
   cd frontend
   ```
2. Fetch the Flutter packages:
   ```bash
   flutter pub get
   ```
3. Run the app on your preferred device (Chrome, Edge, Android emulator, iOS simulator):
   ```bash
   flutter run
   ```

## 🛠️ Features
- **Dashboard:** Net worth tracking, goals, and clustered top-tier financial news.
- **Markets:** Live sectoral indices tracking with fail-safe caching and a real-time Fear/Greed indicator.
- **AI Advisor:** Interactive chat interface for personalized financial advice.
- **Calculators:** Advanced SIP, Lumpsum, and Tax calculators.
