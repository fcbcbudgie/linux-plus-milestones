#!/bin/bash
# Script to automate employee onboarding into a primary department group

USERNAME="newhire"
GROUP="hrgrp"

echo "=== Starting User Onboarding ==="

# Create the group if it doesn't already exist
sudo groupadd -f $GROUP
echo "[+] Ensured group '$GROUP' exists."

# Create the user with a home directory (-m) and assign primary group (-g)
if id "$USERNAME" &>/dev/null; then
    echo "[!] User '$USERNAME' already exists."
else
    sudo useradd -m -g $GROUP $USERNAME
    echo "[+] Successfully created user '$USERNAME' inside group '$GROUP'."
fi