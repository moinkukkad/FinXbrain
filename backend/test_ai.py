import asyncio
import os
from dotenv import load_dotenv
from openai import AsyncOpenAI

load_dotenv()
GROK_API_KEY = os.getenv("GROK_API_KEY")

async def test_grok():
    print("Testing Groq AI...")
    if not GROK_API_KEY:
        print("ERROR: GROK_API_KEY not found in environment!")
        return

    try:
        client = AsyncOpenAI(
            api_key=GROK_API_KEY,
            base_url="https://api.groq.com/openai/v1",
        )
        response = await client.chat.completions.create(
            model="llama-3.3-70b-versatile",
            messages=[
                {"role": "user", "content": "Hello! Give me a 1 sentence tip on saving money."}
            ],
            temperature=0.7
        )
        print("Response received successfully!")
        print("AI Says:", response.choices[0].message.content.strip())
    except Exception as e:
        print("Failed to call AI API:", str(e))

if __name__ == "__main__":
    asyncio.run(test_grok())
