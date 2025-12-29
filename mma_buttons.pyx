import os
from groq import Groq

# Получаем API ключ из переменной окружения
GROQ_API_KEY = os.getenv('GROQ_API_KEY')

# Инициализация клиента Groq
client = Groq(api_key=GROQ_API_KEY)

def analyze_technique(video_path, technique_name):
    """
    Анализ техники ММА из видео
    """
    try:
        # Здесь будет логика анализа видео через Groq API
        response = client.chat.completions.create(
            model="llama3-8b-8192",
            messages=[
                {
                    "role": "system",
                    "content": "Ты эксперт по ММА. Анализируй технику выполнения приёмов."
                },
                {
                    "role": "user",
                    "content": f"Проанализируй технику: {technique_name}"
                }
            ]
        )
        return response.choices[0].message.content
    except Exception as e:
        return f"Ошибка анализа: {str(e)}"

def generate_training_plan(user_level, goals):
    """
    Генерация тренировочного плана
    """
    try:
        response = client.chat.completions.create(
            model="llama3-8b-8192",
            messages=[
                {
                    "role": "system",
                    "content": "Ты тренер по ММА. Создавай персональные планы тренировок."
                },
                {
                    "role": "user",
                    "content": f"Уровень: {user_level}, Цели: {goals}. Составь план тренировок на неделю."
                }
            ]
        )
        return response.choices[0].message.content
    except Exception as e:
        return f"Ошибка генерации плана: {str(e)}"import telebot
import requests
from telebot import types

bot = telebot.TeleBot('8320666425:AAEVZjmx-pyF076mFZcScxzKYBLABy4632w')
KEY = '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'
URL = 'https://api.groq.com/openai/v1/chat/completions'

PROMPT = 'Ты тренер по ММА. Отвечай на русском, кратко, с цифрами.'

def ai(q):
    h = {'Authorization': 'Bearer ' + KEY, 'Content-Type': 'application/json'}
    d = {'model': 'llama-3.3-70b-versatile', 'messages': [{'role': 'system', 'content': PROMPT}, {'role': 'user', 'content': q}], 'max_tokens': 400}
    try:
        r = requests.post(URL, headers=h, json=d, timeout=30)
        if r.status_code == 200:
            return r.json()['choices'][0]['message']['content']
        return 'Ошибка API'
    except:
        return 'Ошибка подключения'

def menu():
    m = types.ReplyKeyboardMarkup(resize_keyboard=True)
    m.row('Тренировки', 'Питание')
    m.row('Советы', 'Калькулятор')
    return m

@bot.message_handler(commands=['start'])
def start(m):
    bot.send_message(m.chat.id, 'MMA Тренер AI - Выбери действие:', reply_markup=menu())

@bot.message_handler(func=lambda m: m.text == 'Тренировки')
def tr(m):
    msg = bot.send_message(m.chat.id, 'Опиши уровень и цель:')
    bot.register_next_step_handler(msg, tr_answer)

def tr_answer(m):
    bot.send_message(m.chat.id, 'Составляю план...')
    bot.send_message(m.chat.id, ai('План тренировок: ' + m.text), reply_markup=menu())

@bot.message_handler(func=lambda m: m.text == 'Питание')
def nut(m):
    msg = bot.send_message(m.chat.id, 'Напиши: вес, рост, цель')
    bot.register_next_step_handler(msg, nut_answer)

def nut_answer(m):
    bot.send_message(m.chat.id, 'Считаю...')
    bot.send_message(m.chat.id, ai('План питания: ' + m.text), reply_markup=menu())

@bot.message_handler(func=lambda m: m.text == 'Советы')
def tips(m):
    bot.send_message(m.chat.id, ai('7 главных советов для бойца ММА'), reply_markup=menu())

@bot.message_handler(func=lambda m: m.text == 'Калькулятор')
def calc(m):
    msg = bot.send_message(m.chat.id, 'Введи: вес рост возраст. Пример: 75 180 25')
    bot.register_next_step_handler(msg, calc_answer)

def calc_answer(m):
    try:
        d = m.text.split()
        w, h, a = int(d[0]), int(d[1]), int(d[2])
        bmr = 10*w + 6.25*h - 5*a + 5
        cal = int(bmr*1.6 + 500)
        p, f = int(w*2.2), int(w*1)
        c = int((cal - p*4 - f*9)/4)
        txt = f'Калории: {cal} ккалБелки: {p}гЖиры: {f}гУглеводы: {c}г'
        bot.send_message(m.chat.id, txt, reply_markup=menu())
    except:
        bot.send_message(m.chat.id, 'Ошибка! Попробуй снова', reply_markup=menu())

@bot.message_handler(func=lambda m: True)
def chat(m):
    bot.send_message(m.chat.id, ai(m.text), reply_markup=menu())

print('Бот с кнопками запущен!')
bot.polling(none_stop=True)
