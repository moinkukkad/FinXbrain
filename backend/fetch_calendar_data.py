import json
import os
import datetime

def generate_calendar_data():
    current_utc = datetime.datetime.now(datetime.timezone.utc).isoformat()
    
    # In a full production app, live_events would be populated by scraping 
    # Chittorgarh or NSE's IPO pipeline.
    
    data = {
        "fetched_at_utc": current_utc,
        "last_reviewed_utc": "2026-08-06T15:00:00Z",  # Human review timestamp for static events
        "static_events": [
            {
                "title": "RBI Repo Rate Decision",
                "date": "Oct 20, 2026",
                "description": "Monetary Policy Committee meeting to decide repo rate.",
                "type": "Economy"
            },
            {
                "title": "Advance Tax Deadline",
                "date": "Dec 15, 2026",
                "description": "Ensure 75% of your advance tax is paid.",
                "type": "TAX"
            }
        ],
        "live_events": []
    }
    
    out_path = os.path.join(os.path.dirname(__file__), "calendar.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=4)
        
    print(f"Successfully generated calendar data at {out_path}")

if __name__ == "__main__":
    generate_calendar_data()
