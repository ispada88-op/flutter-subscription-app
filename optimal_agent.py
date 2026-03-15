import asyncio
import os
from langchain_google_genai import ChatGoogleGenerativeAI
from browser_use import Agent, Browser

async def main():
    # 1. إعداد المفتاح
    os.environ["GOOGLE_API_KEY"] = "AIzaSyCiHdFuXh7PV2v-dLYIn7ZNiNnCOZvmoKw"
    
    # 2. إنشاء المحرك
    llm = ChatGoogleGenerativeAI(model="gemini-1.5-flash", temperature=0.0)
    
    # 3. تجاوز حماية Pydantic قسراً (الممر الوحيد في بايثون 3.14)
    object.__setattr__(llm, 'provider', 'google')
    object.__setattr__(llm, 'model_name', 'gemini-1.5-flash')

    # 4. المتصفح بالإعدادات الافتراضية
    browser = Browser()

    # 5. المهمة
    task = "Go to google.com, search for flights Riyadh to Dubai May 2026, and find the cheapest price. Summarize in Arabic."

    print(">> جاري التشغيل... راقب المتصفح الآن.")
    
    agent = Agent(
        task=task,
        llm=llm,
        browser=browser,
        use_vision=False 
    )

    try:
        history = await agent.run(max_steps=10)
        print("\n" + "="*40)
        print("النتيجة:")
        print("="*40)
        print(history.final_result())
    except Exception as e:
        print(f"\n[Error]: {e}")
    finally:
        await browser.close()

if __name__ == "__main__":
    asyncio.run(main())