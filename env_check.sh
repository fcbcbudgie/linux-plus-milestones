#!/bin/bash
# Environment diagnostics tool for auditing active user sessions

echo "====================================="
echo "   LINUX ENVIRONMENT AUDIT TOOL     "
echo "====================================="

echo -e "\n[1] CURRENT IDENTITY & GROUPS:"
id

echo -e "\n[2] CURRENT SHELL PROFILE:"
echo "Active Shell: $SHELL"

echo -e "\n[3] READABLE PATH DIRECTORIES:"
# Replaces the colon separator with a clean newline for readability
echo "$PATH" | tr ':' '\n'
echo "====================================="