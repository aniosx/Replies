import os
import re
import random
from flask import Flask, request, abort
import telebot

TOKEN = os.getenv("BOT_TOKEN")
if not TOKEN:
    raise ValueError("BOT_TOKEN غير موجود!")

bot = telebot.TeleBot(TOKEN, threaded=False)   # مهم جداً على Render Free

app = Flask(__name__)

# قائمة التحيات
GREETINGS = [
    "مرحبا", "سلام", "سلام عليكم", "السلام عليكم", "اهلا", "اهلاً", "صباح الخير", "مساء الخير", "هاي",
    "hello", "hi", "hey", "good morning", "good afternoon", "good evening",
    "bonjour", "salut", "hola", "ciao", "هلا", "هلا وغلا", "مرحب", "assalamualaikum"
]

GREETINGS_REGEX = re.compile(r'\b(' + '|'.join(re.escape(g) for g in GREETINGS) + r')\b', re.IGNORECASE)

# ردودك المخصصة (يمكنك تعديلها بسهولة)
REPLIES = [
    "وعليكم السلام ورحمة الله وبركاته 👋",
    "مرحبا يا {name}! كيف حالك اليوم؟ 😊",
    "أهلاً وسهلاً بك ❤️",
    "سلام! شو أخبارك؟ 🔥",
    "هاي يا {name}! تفضل في المجموعة 🌟",
    "مرحبًا! إذا تحتاج مساعدة قل لي.",
    "هلا والله يا {name}!"
]

@app.route('/', methods=['GET'])
def home():
    return "البوت يعمل بنجاح على Render Web Service ✅"

@app.route(f'/{TOKEN}', methods=['POST'])
def webhook():
    if request.headers.get('content-type') == 'application/json':
        json_string = request.get_data().decode('utf-8')
        update = telebot.types.Update.de_json(json_string)
        bot.process_new_updates([update])
        return '', 200
    abort(403)

@bot.message_handler(func=lambda message: message.chat.type in ['group', 'supergroup'])
def handle_greeting(message):
    if not message.text:
        return
    
    if GREETINGS_REGEX.search(message.text):
        reply_text = random.choice(REPLIES)
        user_name = message.from_user.first_name or "صديقي"
        final_reply = reply_text.format(name=user_name)
        
        try:
            bot.reply_to(message, final_reply)
        except Exception as e:
            print(f"خطأ: {e}")

# ====================== تشغيل Flask ======================
if __name__ == "__main__":
    # مهم: Render يعطي الـ PORT تلقائياً
    port = int(os.environ.get("PORT", 10000))
    app.run(host="0.0.0.0", port=port)
