# Roomtap

Pair your watch in [Garmin Connect](https://apps.apple.com/app/id583446403). In [Fieldpin](https://github.com/bradleyseanf/fieldpin-ios), select and confirm that watch.

## Sign in

In **Controls**, enter a domain, `homeassistant.local` or a private IP address. Include the port if you use a custom one. Prefer HTTPS. Unencrypted HTTP is limited to local addresses and exposes local traffic to anyone who can intercept it. Use it only on trusted networks.

Sign in on your Home Assistant server. It checks a [static public registration file](https://github.com/bradleyseanf/fieldpin-ios/blob/745af78d1486bd8b9621b633abddbf3b3754a873/docs/home-assistant.html) to confirm it can return to Fieldpin. GitHub can see a request for this file. Your credentials, return code and tokens do not go to GitHub. See [Home Assistant’s authentication guide](https://developers.home-assistant.io/docs/auth_api/).

Fieldpin keeps its authorization in the iPhone’s device-only Keychain and sends it only to your server. Use a dedicated non-admin account where practical. Its permissions can be wider than the favorites shown here.

## Set up your wrist

Select up to eight favorites, turn on **Share with Roomtap** and tap **Save**. Choose only devices safe to operate from a watch, including while the iPhone is locked. Eligible controls include lights, fans, switches and input booleans. Sensors are read-only. Locks, covers, alarms and scripts are excluded.

| On the watch | Result |
| --- | --- |
| Tap the center or press the upper button | Switch power |
| Tap or drag the brightness rail | Set a level from 1% to 100% |
| Swipe horizontally on an adjustable light that’s on | Change brightness by 10 percentage points |
| Hold the bulb or tap its rainbow button | Choose a color on a compatible light |
| Tap the checkmark | Apply the color |
| Tap the cross or press Back on the color wheel | Cancel your selection |
| Tap either arrow or swipe vertically | Change favorite |
| Tap the count at the top | Refresh |

Brightness and color changes can switch a light on. The watch sends a single level on release. A light that only supports white or color temperature has no color wheel. Fieldpin checks the result with Home Assistant.

![Roomtap color selection on a Venu 4 simulator](images/color.png)

## Watch buttons

Use **Up** and **Down** to move through favorites. Press **Start** to switch or refresh. On a dimmable lamp, hold **Menu** to choose brightness or color. Adjust with **Up** and **Down**, then press **Start** to continue or apply. **Back** cancels. On older touch models, tap a point on the brightness bar if dragging is unavailable.

## Privacy and recovery

The watch receives short labels, states, supported controls, brightness and color through Garmin’s mobile SDK. It keeps these in memory while the app is open. Your server address, device IDs and tokens stay off the watch.

If updates stop, open Fieldpin and check that the iPhone can reach your server. iOS can suspend the app. Refresh before repeating an action. If you force-quit Fieldpin, reopen it.

Pause sharing in **Controls**. To disconnect, choose **Control settings** and **Remove connection**. This deletes the saved connection and attempts to revoke the session. If the server is unreachable or you lose a device, end the session in Home Assistant’s profile security settings.
