"""
prosshd_dep.py — alvo do Lab 14-3.

Emula o comportamento descrito no capítulo: um servidor SSH (ProSSHD) que,
depois da autenticação, recebe o caminho de um arquivo em uma requisição
SCP e copia esse caminho sem limite para um buffer de 500 bytes no
processo filho da sessão (emulando wsshd.exe).

Uso:
   python3 prosshd_dep.py 2222
   python3 exploit14.py 127.0.0.1 2222

Aviso: laboratório isolado.
"""
import socket
import sys
import threading

BUF = 500
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 2222


def session(conn, addr):
    try:
        conn.sendall(b"sshd: autenticado\nSCP> ")
        path = conn.recv(4096).rstrip(b"\n")
        # Emula wsshd.exe: copia o caminho em um buffer fixo (vulnerável).
        buffer_ = (path + b"\x00" * 32)[:BUF]
        conn.sendall(b"OK " + buffer_[:60] + b"\n")
    except OSError:
        pass
    finally:
        conn.close()


def main():
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", PORT))
    srv.listen(5)
    print(f"prosshd_dep em 127.0.0.1:{PORT} (buffer de {BUF} bytes)")
    while True:
        conn, addr = srv.accept()
        # cada sessão roda no próprio "processo filho" (thread)
        threading.Thread(target=session, args=(conn, addr), daemon=True).start()


if __name__ == "__main__":
    main()