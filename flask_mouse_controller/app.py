from flask import Flask
from flask_socketio import SocketIO
import pyautogui

app = Flask(__name__)
socketio = SocketIO(app, cors_allowed_origins="*")

@socketio.on('left_click')
def left_click():
    pyautogui.click()

@socketio.on('right_click')
def right_click():
    pyautogui.click(button='right')

@socketio.on('move_mouse')
def move_mouse(data):
    x, y = data['x'], data['y']
    pyautogui.moveTo(x, y)

if __name__ == "__main__":
    socketio.run(app, host='0.0.0.0', port=5000)
