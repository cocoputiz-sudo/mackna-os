#!/bin/bash
echo "Passe o dedo indicador direito no leitor varias vezes."; echo
fprintd-enroll -f right-index-finger && echo && fprintd-verify
read -rp "Enter para fechar"
