# Roomtap

[Roomtap on Connect IQ](https://apps.garmin.com/apps/01de8160-8d2b-46c3-bc3c-032e045e9646) and [Fieldpin Watch Tools for iPhone](https://apps.apple.com/app/id6852918972) are coming to the stores. Garmin review is pending. The links may not open yet.

Once both apps are available, install them. Sync your watch in [Garmin Connect](https://apps.apple.com/app/id583446403). On an iPhone with iOS 17 or later, open **Fieldpin** and tap **Choose watch**. Select your watch in Garmin Connect and confirm it in Fieldpin. Leave Bluetooth on.

## Sign in

In **Controls**, enter your Home Assistant address, including a custom port if needed. Prefer HTTPS. Fieldpin allows unencrypted HTTP only for local addresses such as `homeassistant.local` or a private IP. Use it only on a trusted network.

Sign in on your own Home Assistant server. It can request a public registration file from GitHub to confirm where to return after sign-in. GitHub can see that request. Fieldpin sends GitHub no password, sign-in code or token.

Fieldpin keeps its authorization in the iPhone’s device-only Keychain and sends it only to your server. Use a dedicated non-admin account where practical. Its permissions can be wider than the favorites shown here.

## Set up your wrist

Select up to eight favorites, turn on **Share with Roomtap** and tap **Save**. Choose only devices safe to operate from a watch, including while the iPhone is locked. Eligible controls include lights, fans, switches and input booleans. Sensors are read-only. Locks, covers, alarms and scripts are excluded.

| On the watch | Result |
| --- | --- |
| Tap the center or press Start | Switch power |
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

The watch receives the labels, states and available controls of your shared favorites, including brightness and color. It keeps these in memory while the app is open. Your server address, device IDs and tokens stay off the watch.

If updates stop, open Fieldpin and check that the iPhone can reach your server. iOS can suspend the app. Refresh before repeating an action. If you force-quit Fieldpin, reopen it.

Pause sharing in **Controls**. To disconnect, choose **Control settings** and **Remove connection**. This deletes the saved connection and attempts to revoke the session. If the server is unreachable or you lose a device, end the session in Home Assistant’s profile security settings.

[Privacy policy](https://bradleyseanf.github.io/fieldpin-ios/privacy/)
