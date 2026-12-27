# Connecting Home Assistant

Install [Garmin Connect](https://apps.apple.com/app/id583446403) and [Fieldpin](https://github.com/bradleyseanf/fieldpin-ios) on your iPhone. Choose and confirm the paired watch in Fieldpin. Open Home and enter your Home Assistant HTTPS origin, including its port if needed. Use a trusted certificate. Avoid exposing a local server to the internet solely to use this app.

Use a dedicated, non-admin account with the least access needed. Create a [long-lived access token](https://developers.home-assistant.io/docs/auth_api/#long-lived-access-token) in that account’s security settings. Treat it like a password. Paste it into Fieldpin only. Choose up to eight devices whose actions you are comfortable making available on your watch. A token can give more access than your list of favorites.

## What travels

Fieldpin stores the token in the local iPhone Keychain. It sends only short labels, control types, statuses and brightness levels to the paired watch via Garmin’s mobile SDK. Fieldpin uses the [Home Assistant REST API](https://developers.home-assistant.io/docs/api/rest/) directly. It rejects redirects and limits commands to the selected entities. Roomtap saves a first-connection flag on the watch and keeps the favorites in memory while open.

Switches can operate equipment. Only select devices that are safe to operate remotely. Locks, covers, alarms, scripts and scenes are excluded. The slider appears only for dimmable lights. A successful power tap uses explicit on or off commands. The displayed state comes from a new server reading.

## Recovery

If updates stop, check the phone's Bluetooth link, open Fieldpin and make sure the server is reachable from your iPhone. Refresh from the top of the dial before repeating any action. iOS may suspend the companion or limit background communication. After force-quitting Fieldpin you must reopen it.

Pause sharing or remove the connection in Fieldpin. Revoke the token in Home Assistant if you lose a device or suspect exposure. Demo controls work entirely in memory and have no connection to your home.
