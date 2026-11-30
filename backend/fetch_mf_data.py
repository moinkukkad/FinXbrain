import requests
import json
import os
import datetime
from concurrent.futures import ThreadPoolExecutor

# We define our app's target base names. 
# The script will search for (base_name + "Direct" + "Growth")
TARGET_FUNDS = [
    {"short_name": "Axis Bluechip Fund", "search_term": "Axis Bluechip Fund", "category": "Equity", "stars": 5, "aum": "₹45,234Cr"},
    {"short_name": "Mirae Asset Large Cap", "search_term": "Mirae Asset Large Cap", "category": "Equity", "stars": 4, "aum": "₹38,120Cr"},
    {"short_name": "SBI Small Cap Fund", "search_term": "SBI Small Cap Fund", "category": "Equity", "stars": 5, "aum": "₹22,450Cr"},
    {"short_name": "HDFC Mid-Cap Opp", "search_term": "HDFC Mid-Cap", "category": "Equity", "stars": 4, "aum": "₹56,780Cr"},
    {"short_name": "ICICI Pru Corporate Bond", "search_term": "ICICI Prudential Corporate Bond", "category": "Debt", "stars": 5, "aum": "₹18,200Cr"},
    {"short_name": "SBI Equity Hybrid Fund", "search_term": "SBI Equity Hybrid Fund", "category": "Hybrid", "stars": 4, "aum": "₹45,000Cr"},
    {"short_name": "Quant Active Fund", "search_term": "Quant Active Fund", "category": "ELSS", "stars": 5, "aum": "₹8,400Cr"}
]

AMFI_URL = "https://www.amfiindia.com/spages/NAVAll.txt"
MFAPI_BASE_URL = "https://api.mfapi.in/mf/"

def get_matched_amfi_navs():
    print("Fetching live NAVs from AMFI...")
    try:
        response = requests.get(AMFI_URL, timeout=15)
        response.raise_for_status()
    except Exception as e:
        print(f"Failed to fetch AMFI data: {e}")
        return []

    lines = response.text.split("\n")
    matched_funds = []
    
    for target in TARGET_FUNDS:
        search_term = target["search_term"].lower().replace("-", " ").replace("  ", " ")
        found = False
        for line in lines:
            line = line.strip()
            if not line or ";" not in line:
                continue
            
            parts = line.split(";")
            if len(parts) >= 5:
                scheme_code = parts[0].strip()
                scheme_name = parts[3].strip()
                nav_val = parts[4].strip()
                
                name_lower = scheme_name.lower().replace("-", " ").replace("  ", " ")
                
                # Dynamic matching
                if search_term in name_lower and "direct" in name_lower and "growth" in name_lower:
                    try:
                        nav = float(nav_val)
                        print(f"[MATCH] {target['short_name']} -> {scheme_code} | {scheme_name}")
                        matched_funds.append({
                            "short_name": target["short_name"],
                            "matched_scheme_name": scheme_name,
                            "scheme_code": scheme_code,
                            "nav": nav,
                            "category": target["category"],
                            "stars": target["stars"],
                            "aum": target["aum"]
                        })
                        found = True
                        break # stop after first match for this fund
                    except ValueError:
                        pass
        if not found:
            print(f"[WARNING] Could not find a match for {target['short_name']}")
            
    return matched_funds

def get_historical_cagr(fund_data):
    scheme_code = fund_data["scheme_code"]
    try:
        url = f"{MFAPI_BASE_URL}{scheme_code}"
        res = requests.get(url, timeout=10).json()
        data = res.get('data', [])
        if not data:
            return 0.0, 0.0, 0.0
            
        latest_nav = float(data[0]['nav'])
        
        # Helper to find closest NAV for years back
        target_dates = {
            1: datetime.datetime.strptime(data[0]['date'], "%d-%m-%Y") - datetime.timedelta(days=365),
            3: datetime.datetime.strptime(data[0]['date'], "%d-%m-%Y") - datetime.timedelta(days=365*3),
            5: datetime.datetime.strptime(data[0]['date'], "%d-%m-%Y") - datetime.timedelta(days=365*5),
        }
        
        nav_values = {1: None, 3: None, 5: None}
        
        for entry in data:
            entry_date = datetime.datetime.strptime(entry['date'], "%d-%m-%Y")
            for y in [1, 3, 5]:
                if nav_values[y] is None and entry_date <= target_dates[y]:
                    nav_values[y] = float(entry['nav'])
        
        # Fallback to oldest if not old enough
        oldest_nav = float(data[-1]['nav'])
        for y in [1, 3, 5]:
            if nav_values[y] is None:
                nav_values[y] = oldest_nav
                
        r1y = ((latest_nav / nav_values[1]) - 1) * 100
        r3y = (((latest_nav / nav_values[3]) ** (1/3)) - 1) * 100
        r5y = (((latest_nav / nav_values[5]) ** (1/5)) - 1) * 100
        
        fund_data["r1y"] = round(r1y, 2)
        fund_data["r3y"] = round(r3y, 2)
        fund_data["r5y"] = round(r5y, 2)
        return fund_data
    except Exception as e:
        print(f"Failed to fetch historical for {scheme_code}: {e}")
        fund_data["r1y"] = 0.0
        fund_data["r3y"] = 0.0
        fund_data["r5y"] = 0.0
        return fund_data

def main():
    print("--- Starting Mutual Fund Data Pipeline ---")
    matched_funds = get_matched_amfi_navs()
    
    if not matched_funds:
        print("No funds matched. Exiting.")
        return
        
    print(f"\nComputing historical CAGR for {len(matched_funds)} funds via MFAPI...")
    results = []
    with ThreadPoolExecutor(max_workers=5) as executor:
        futures = [executor.submit(get_historical_cagr, f) for f in matched_funds]
        for future in futures:
            results.append(future.result())
            
    output = {
        "fetched_at_utc": datetime.datetime.utcnow().isoformat() + "Z",
        "funds": results
    }
    
    out_path = os.path.join(os.path.dirname(__file__), "mutual_funds.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(output, f, indent=4)
        
    print(f"\nSuccessfully wrote {len(results)} funds to {out_path}!")

if __name__ == "__main__":
    main()
