#!/bin/sh
# Abre o cofre de senhas (contas do Claude e do ChatGPT) com a senha ja digitada ao ligar.
grep -q '^autologin-user=mackna' /etc/lightdm/lightdm.conf.d/45-mackna-senha-unica.conf 2>/dev/null || exit 0
A=${XDG_RUNTIME_DIR:?}/mackna-senha; n=0; while [ ! -s "$A" ] && [ $n -lt 40 ]; do sleep 1; n=$((n+1)); done
[ -s "$A" ] || exit 0
# Mesmo pedido que o login comum (pam_gnome_keyring) faz ao cofre.
python3 -I - "$A" "$XDG_RUNTIME_DIR/keyring/control" <<'P'
import socket, struct, sys, time
senha = open(sys.argv[1], 'rb').read()
corpo = struct.pack('>II', 1, len(senha)) + senha
r = None
for _ in range(15):
    try:
        s = socket.socket(socket.AF_UNIX); s.settimeout(20); s.connect(sys.argv[2])
        s.sendall(b'\0'); s.sendall(struct.pack('>I', len(corpo) + 4) + corpo)
        d = b''
        while len(d) < 8:
            p = s.recv(8 - len(d))
            if not p: break
            d += p
        if len(d) == 8: r = struct.unpack('>II', d)[1]; break
    except OSError: pass
    time.sleep(1)
print('mackna: cofre', {0: 'aberto', 1: 'recusou a senha'}.get(r, 'sem resposta (%s)' % r), file=sys.stderr)
P
rm -f "$A"
