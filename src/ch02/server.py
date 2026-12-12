# server.py — equivalente Python do "nc -l -p 4242" (Lab 2-18)
import socket

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(('127.0.0.1', 4242))
srv.listen(1)
conn, addr = srv.accept()
data = conn.recv(1024)
print('Received', data)
conn.sendall(b'response from server')
conn.close()
srv.close()
