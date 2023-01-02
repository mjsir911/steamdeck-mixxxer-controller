ssh deck@192.168.1.58 'sudo modprobe usbmon'
ssh deck@192.168.1.58 'sudo setfacl -m u:$USER:r /dev/usbmon*'

wireshark '-oextcap.sshdump.remotehost:192.168.1.58' \
          '-oextcap.sshdump.remoteusername:deck' \
          '-oextcap.sshdump.remotecapturecommand:flatpak run --command=dumpcap org.wireshark.Wireshark -i usbmon0 -P -w -' \
            -i sshdump -k \
            -X lua_script:steamdeck.lua
