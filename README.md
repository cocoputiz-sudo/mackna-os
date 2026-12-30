# MackNa OS

Kernel, pacotes e atualizações do MackNa OS (base Debian 13).

- `kernel/`: configuração, série e revisão do kernel (ao mudar `config`, aumente `revisao`). Todo dia o GitHub procura versão nova, confere a assinatura, compila, liga numa máquina virtual e só então publica.
- `base/`: ícones, ferramentas e atualizador. Para publicar uma mudança, altere os arquivos e aumente `base/versao`.
- `iso/`: receita da imagem de instalação.

Ligar as atualizações num MackNa OS já instalado no disco:

    curl -fsSL https://github.com/cocoputiz-sudo/mackna-os/releases/download/apt/ligar.sh -o /tmp/ligar.sh && sudo bash /tmp/ligar.sh
