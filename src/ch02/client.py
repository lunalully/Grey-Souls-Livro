# client.py — Lab 2-18
import socket

s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.connect(('localhost', 4242))
s.sendall(b'Say something: ')
data = s.recv(1024)
s.close()
print('Received', data)
