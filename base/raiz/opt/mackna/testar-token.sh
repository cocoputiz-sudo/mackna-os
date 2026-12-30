#!/bin/bash
echo "Teste do token A3 (nao pede senha)"; echo
echo "Aparelhos USB:"; lsusb | grep -v 'root hub'; echo
echo "Leitor visto pelo sistema:"; timeout 6 pcsc_scan -r 2>&1 || echo "nenhum leitor encontrado"
echo; echo "Copie este resultado e mande no chat para achar o driver."
read -rp "Enter para fechar"
