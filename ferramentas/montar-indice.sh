#!/bin/bash
# Gera e assina o indice do repositorio. Uso: montar-indice.sh PASTA CHAVE
set -euo pipefail
cd "$1"; rm -f Packages* Release* InRelease
apt-ftparchive packages . > Packages; xz -k9 Packages
apt-ftparchive -o APT::FTPArchive::Release::Origin=MacknaOS -o APT::FTPArchive::Release::Label=MacknaOS -o APT::FTPArchive::Release::Suite=estavel -o APT::FTPArchive::Release::Codename=estavel -o APT::FTPArchive::Release::Architectures="amd64 all" release . > /tmp/Release.$$; mv /tmp/Release.$$ Release
gpg --batch --yes --pinentry-mode loopback -u "$2" --clearsign -o InRelease Release
gpg --batch --yes --pinentry-mode loopback -u "$2" -abo Release.gpg Release
gpg --verify Release.gpg Release
