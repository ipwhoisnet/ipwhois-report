# ipwhois-report

Send IP addresses that attack your server to the free [IPWHOIS.net Blacklist](https://ipwhois.net/blacklist). Works on its own or with Fail2Ban, which then reports every new ban.

## Install

| Where | How |
|---|---|
| Ubuntu and any distro with snap | `sudo snap install ipwhois-report` |
| Arch Linux (AUR) | `yay -S ipwhois-report` |
| Anywhere else | copy `bin/ipwhois-report` to `/usr/local/bin/` (needs `sh` and `curl`) |

## Use

Report one address:

```
ipwhois-report report 192.0.2.7 brute-force
```

Report types: `brute-force`, `scan`, `spam`, `bot`, `ddos`, `web-attack`, `phishing`, `malware`, `other`.

## With Fail2Ban

1. Write the action file:

   ```
   sudo sh -c 'ipwhois-report action > /etc/fail2ban/action.d/ipwhois.conf'
   ```

2. Add it to the jails you want to report, for example in `/etc/fail2ban/jail.d/ipwhois.local`:

   ```
   [sshd]
   action = %(action_)s
            ipwhois[bl_type=brute-force]
   ```

3. `sudo fail2ban-client reload`

Each new ban is now sent once. Bans that Fail2Ban restores after a restart are not sent again. The result of each report goes to `/var/log/ipwhois-report.log`.

If you would rather install only the action file, without this command, use the installer from [fail2ban-ipwhois](https://github.com/ipwhoisnet/fail2ban-ipwhois) or follow [ipwhois.net/blacklist/fail2ban](https://ipwhois.net/blacklist/fail2ban).

## What is sent

Only the banned IP address, the report type and a short note with the jail name, for example `Fail2Ban sshd ban`. Nothing about your server or your logs.

## Packaging

* `snap/snapcraft.yaml`: the snap, built on every push by GitHub Actions.
* `aur/PKGBUILD` and `aur/.SRCINFO`: the AUR package.
* `test/run.sh`: tests with a stand-in curl, nothing is sent.

## License

MIT
