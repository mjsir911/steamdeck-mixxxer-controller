ssh -t steamdeck 'sudo modprobe usbmon'
ssh -t steamdeck 'sudo setfacl -m u:$USER:r /dev/usbmon*'
ssh -t steamdeck 'sudo usermod -aG wireshark $USER'

wireshark '-oextcap.sshdump.remotehost:steamdeck' \
          '-oextcap.sshdump.remoteusername:deck' \
          '-oextcap.sshdump.remotecapturecommand:dumpcap -i usbmon0 -P -w -' \
            -i sshdump -k \
            -X lua_script:steamdeck.lua

          # '-oextcap.sshdump.remotecapturecommand:flatpak run --command=dumpcap org.wireshark.Wireshark -i usbmon0 -P -w -' \
