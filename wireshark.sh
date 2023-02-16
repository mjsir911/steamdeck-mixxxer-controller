ssh deck@steamdeck 'sudo modprobe usbmon'
ssh deck@steamdeck 'sudo setfacl -m u:$USER:r /dev/usbmon*'

wireshark '-oextcap.sshdump.remotehost:steamdeck' \
          '-oextcap.sshdump.remoteusername:deck' \
          '-oextcap.sshdump.remotecapturecommand:flatpak run --command=dumpcap org.wireshark.Wireshark -i usbmon0 -P -w -' \
            -i sshdump -k \
            -X lua_script:steamdeck.lua
