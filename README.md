# Linux System Administration Toolkit

This repository serves as a practical toolkit for core Linux system administration tasks, focusing on user management, permission tracking, and environment configuration.

## 🛠️ Included Tools
1. **`create_user.sh`**: Automated script to onboard a new employee, create their primary department group, and spin up their home directory safely.
2. **`env_check.sh`**: A diagnostics utility that audits the current user's UID, shell type, and splits the active `$PATH` environment variable into a readable list.

## 📋 Quick SysAdmin Reference Cheat Sheet

### User & Group Management
* **Modify user primary group:** `sudo usermod -g [group] [username]`
* **Lock a user account:** `sudo usermod -L [username]`
* **Rename an existing group:** `sudo groupmod -n [new_name] [old_name]`

### Environment Variables
* **System-wide configuration (All users):** `/etc/profile`
* **User-specific interactive configuration:** `~/.bashrc`
* **Append directory to PATH safely:** `export PATH=$PATH:/new/directory/path`