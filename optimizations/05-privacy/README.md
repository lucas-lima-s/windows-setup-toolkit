# 05-privacy

## Files

| File | What it does | Effectiveness |
|---|---|---|
| `app-permissions.reg` | Denies location/contacts/calendar/email/etc. for UWP apps. **Webcam and microphone stay on Allow** | LOW–MEDIUM |
| `configure-dns-cloudflare.bat` | Cloudflare Family DNS (1.1.1.2/1.0.0.2) + DoH on every active interface. Blocks malware via threat intel | HIGH |

## DNS variants

To switch from Cloudflare Family to another option, edit the `.bat` file's variables:

| Provider | DNS1 / DNS2 | When to use it |
|---|---|---|
| Plain Cloudflare | `1.1.1.1` / `1.0.0.1` | No filtering |
| Cloudflare Family (malware) | `1.1.1.2` / `1.0.0.2` | **DEFAULT** — blocks malware |
| Cloudflare Family (adult) | `1.1.1.3` / `1.0.0.3` | Malware + adult content |
| Quad9 | `9.9.9.9` / `149.112.112.112` | Switzerland-based, threat intel via APWG/IBM |
| AdGuard DNS | `94.140.14.14` / `94.140.15.15` | Blocks ads and tracking system-wide |

**To revert to your router's DNS**: `netsh interface ipv4 set dnsservers "Interface Name" source=dhcp`

## Trade-offs

- UWP apps rarely touch most of these permissions in practice — the privacy gain is more
  preventive than measurable.
- **Webcam and microphone are preserved on purpose** — Discord, meetings, and voice chat need
  them.
- If you use the native Outlook/Calendar/Mail apps, EDIT the `.reg` file first to remove
  `appointments` and `email` from the Deny list.
- Voice activation (Cortana wake word) is turned off — remove the last block if you use it.

## Reversal

Restore everything to "Allow" (the default):
```cmd
:: for each key, use:
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\<category>" /v Value /t REG_SZ /d Allow /f
```

Or simply: Settings → Privacy & Security → pick the category and adjust it manually.
