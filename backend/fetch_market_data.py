import yfinance as yf
import pandas as pd
import json
import os
import datetime
import time

TICKERS = {
    "NIFTY 50": "^NSEI",
    "SENSEX": "^BSESN",
    "Technology": "^CNXIT",
    "Finance": "^NSEBANK",
    "FMCG": "^CNXFMCG",
    "Energy": "^CNXENERGY",
    "Auto": "^CNXAUTO",
    "Pharma": "^CNXPHARMA",
    "Metals": "^CNXMETAL",
    "Realty": "^CNXREALTY",
    "Media": "^CNXMEDIA"
}

def get_market_data():
    print("Fetching market data via yfinance...")
    
    out_path = os.path.join(os.path.dirname(__file__), "market_overview.json")
    
    # Load cache
    cached_data = {}
    if os.path.exists(out_path):
        try:
            with open(out_path, "r", encoding="utf-8") as f:
                cached_data = json.load(f)
        except Exception as e:
            print(f"Failed to read cache: {e}")
            
    # Helper to get cached sector
    def get_cached_sector(name):
        if "sectors" in cached_data:
            for s in cached_data["sectors"]:
                if s["name"] == name:
                    return s
        if "indices" in cached_data:
            for i in cached_data["indices"]:
                if i["name"] == name:
                    return i
        return None
            
    # Fetch VIX first
    vix_close = 15.0
    try:
        vix = yf.download("^INDIAVIX", period="5d", progress=False)
        vix_col = vix['Close'].dropna()
        if not vix_col.empty:
            vix_close = float(vix_col.iloc[-1])
    except:
        if "vix_value" in cached_data:
            vix_close = float(cached_data["vix_value"])

    results = {}
    current_utc = datetime.datetime.now(datetime.timezone.utc).isoformat()
    
    for name, ticker in TICKERS.items():
        try:
            print(f"Fetching info for {name} ({ticker})...")
            t_info = yf.Ticker(ticker).info
            actual_name = t_info.get('longName', t_info.get('shortName', ''))
            
            # Rate limit backoff
            time.sleep(1.5)
            
            if not actual_name:
                raise ValueError("Name not found")
                
            print(f"[MATCH] {name} -> {ticker} | {actual_name}")
            
            pct_change = t_info.get('regularMarketChangePercent')
            price = t_info.get('regularMarketPrice')
            
            if pct_change is None or price is None:
                # fallback to download if info is missing fields
                data = yf.download(ticker, period="5d", progress=False)
                col = data['Close'].dropna()
                if len(col) >= 2:
                    price = float(col.iloc[-1])
                    prev = float(col.iloc[-2])
                    pct_change = ((price - prev) / prev) * 100
                else:
                    raise ValueError("Not enough historical data")
                    
            results[name] = {
                "price": price,
                "change": f"{'+' if pct_change >= 0 else ''}{pct_change:.2f}%",
                "isPositive": pct_change >= 0,
                "tracked_as": actual_name,
                "last_updated": current_utc
            }
            
        except Exception as e:
            print(f"[WARNING] Error processing {name}: {e}. Falling back to cache.")
            cached = get_cached_sector(name)
            if cached:
                # Add stale warning if it doesn't have one
                tracked_as = cached.get("tracked_as", "")
                if "stale" not in tracked_as.lower():
                    tracked_as = f"{tracked_as} (stale)".strip()
                
                results[name] = {
                    "price": float(str(cached.get("price", "0")).replace("₹", "").replace(",", "")),
                    "change": cached.get("change", "unavailable"),
                    "isPositive": cached.get("isPositive", None),
                    "tracked_as": tracked_as,
                    "last_updated": cached.get("last_updated", cached_data.get("fetched_at_utc"))
                }
            else:
                results[name] = {
                    "price": 0.0, 
                    "change": "unavailable", 
                    "isPositive": None, 
                    "tracked_as": "Unknown",
                    "last_updated": current_utc
                }
            
    nifty_pct = 0.0
    if results.get("NIFTY 50", {}).get("isPositive") is not None:
        try:
            nifty_str = results["NIFTY 50"]["change"].replace("%", "").replace("+", "")
            nifty_pct = float(nifty_str)
        except:
            pass
    
    score = 50 + (15 - vix_close) * 2.5
    score += nifty_pct * 10
    final_score = max(0, min(100, score))
    
    # Format for UI
    sectors = []
    for s_name in ["Technology", "Finance", "FMCG", "Energy", "Auto", "Pharma", "Metals", "Realty", "Media"]:
        sectors.append({
            "name": s_name,
            "change": results[s_name]["change"],
            "isPositive": results[s_name]["isPositive"],
            "tracked_as": results[s_name]["tracked_as"]
        })
    
    output = {
        "fetched_at_utc": current_utc,
        "sentimentScore": round(final_score),
        "vix_value": round(vix_close, 2),
        "indices": [
            {
                "name": "NIFTY 50",
                "price": f"₹{results['NIFTY 50']['price']:,.2f}",
                "change": results['NIFTY 50']['change'],
                "isPositive": results['NIFTY 50']['isPositive'],
                "tracked_as": results['NIFTY 50']['tracked_as']
            },
            {
                "name": "SENSEX",
                "price": f"₹{results['SENSEX']['price']:,.2f}",
                "change": results['SENSEX']['change'],
                "isPositive": results['SENSEX']['isPositive'],
                "tracked_as": results['SENSEX']['tracked_as']
            }
        ],
        "sectors": sectors
    }
    
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(output, f, indent=4)
        
    print(f"Successfully saved market overview to {out_path}!")

if __name__ == "__main__":
    get_market_data()
