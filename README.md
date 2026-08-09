- <https://open-sd.gitlab.io/opensd-docs/opensd-docs/latest/hardware_notes/gamepad.html#_hardware>
- <https://github.com/sm-Fifteen/SteamControllerTools/blob/master/steam_controller_usb/interrupts.lua>
- <https://github.com/libsdl-org/SDL/commit/67d44c1017ad3eb883b29083681c441bbc6f1bd0>
- <https://github.com/rodrigorc/steamctrl>



To load into mix:
- Move `SteamDeck.hid.xml` & `SteamDeck.js` into [mixx's user mapping folder](https://manual.mixxx.org/2.3/en/chapters/controlling_mixxx.html#installing-a-mapping-from-the-forum) (for me it's `~/.mixxx/controlelrs`)


```
flatpak run org.mixxx.Mixxx --controller-debug |& grep -i "emmmmmma"
```
