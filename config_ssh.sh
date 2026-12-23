#!/bin/bash
#
# This file perform a config in the file .ssh/config
#

echo "[!]Creating .ssh folder!"
mkdir $HOME/.ssh && chmod 700 $HOME/.ssh
echo "[+]Folder Created!"

echo "Creating config file!"
config_file="$HOME/.ssh/config"
touch $HOME/.ssh/config && chmod 600 $HOME/.ssh/config

for i in {1..3}; do 
  printf 'Host hostname%d\n\tUser CHANGE_USERNAME\n\tIdentityFile CHANGE_SSH_FILE\n\tDynamicForward \tCHANGE_PORT\n\n' "$i"; done
echo "[+]File Created!"
