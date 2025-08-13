# Caleb-CK – Ultimate Character Kill System for FiveM

**Author:** Caleb  
**Version:** 2.0.0  
**Framework:** ESX  
**Dependencies:** `ox_lib`  

---

## Features

✅ **Admin Menu with Search** – Quickly find players by name or ID.  
✅ **Preset + Custom Reasons** – Choose from common CK reasons or type your own.  
✅ **Confirmation Dialog** – Prevents accidental character kills.  
✅ **Partial or Full Revert Options** – Restore money, inventory, weapons, job, vehicle individually or all at once.  
✅ **Discord Logging** – Sends embeds to a Discord webhook with admin name, player info, reason, and timestamp.  
✅ **Audit Logging** – Optional secondary webhook for server logs.  
✅ **Visual Feedback** – CKed players get on-screen alerts.  
✅ **Backup & Restore** – Safely saves player money, inventory, weapons, job, and vehicle.  
✅ **Searchable Menus** – Easy navigation even on large servers.  
✅ **Admin-Only Access** – Fully restricted with ACE permissions (`command.calebck.admin`).  
✅ **Integration Ready** – Works with ESX money, jobs, inventory, weapons, vehicles.  
✅ **Localization Ready** – Easy to translate notifications, menus, and prompts.  

---

## Installation

1. Place the `caleb-ck` folder in your **resources** directory.  
2. Add `start caleb-ck` in your `server.cfg`.  
3. Make sure `ox_lib` is installed and running.  
4. Set your Discord webhook URLs in `config.lua`.  
5. Add ACE permissions for admins:

```cfg
add_ace group.management command allow
add_ace group.leadadmin command allow
add_ace group.leadadmin command.giveitem allow
add_ace group.leadadmin command.setitem allow
add_ace group.leadadmin command.removeitem allow
add_ace group.leadadmin command.givelicense allow
add_ace group.leadadmin command.calebck.admin allow
```

---

## Commands

- `/ckmenu` – Opens the admin CK menu.  
  - Select a player  
  - Choose a reason (preset or custom)  
  - Confirm CK  
  - Optionally revert later with partial/full restore  

---

## Usage

1. Admin types `/ckmenu`.  
2. Select the player to CK or revert.  
3. Input reason (or select preset).  
4. Confirm action.  
5. Player is CKed with full backup.  
6. Revert CK anytime using the same menu.  

---

## Support

- Free updates & bug fixes for all users.  
- Report issues on Discord or GitHub.  
- Optional: Paid support for custom features.  

---

## License

- **Free Version:** Use freely on your server, credit Caleb.  
- **Paid Version:** Contact Caleb for purchase options, premium features, and priority support.  

---

💡 **Tips for Admins:**  
- Always backup your server before major CK events.  
- Use preset reasons for consistent audit logs.  
- Customize Discord embeds to match your server branding.