
console = {
    log: function(output) {
        print("marco: " + JSON.stringify(output));
    },
}

wasd = {
    "l": false,
    "r": false,
}
SteamDeck = {
    // Mandatory function for mixxx controllers
    init: function(id) {
        this.timers = {};
        console.log("init: " + id);
        // this.id = id;
        this.controller = new HIDController();
        mycontroller = this.controller; 
        packet = new HIDPacket("control", 0, undefined, [0x01, 0x00, 0x09]);
        this.packet = packet;
        // packet.addControl("hid","R2", 8,"B", 0x01, false, function(field) { engine.setValue("[Channel2]","LoadSelectedTrack", field.value); });
        // packet.addControl("hid","L2", 8,"B", 0x02, false, function(field) { engine.setValue("[Channel1]","LoadSelectedTrack", field.value); });
        // packet.addControl("[Channel2]", "pfl", 8,"B", 0x01, false, function(field) {
        //     if (field.value) {
        //         val = !engine.getValue("[Channel2]", "pfl")
        //         wasd["r"] = val
        //         engine.setValue("[Channel2]", "pfl", val)
        //     }
        // });
        
        trigger_sensitivty = 50
        packet.addControl("hid", "r_trigger", 8,"B", 0x01, false, function(field) {
            wasd["r_lock"] = true
            if (field.value) {
                val = wasd["r"] = !wasd["r"]
                engine.setValue("[Channel2]", "pfl", val)
            }
        });
        packet.addControl("hid","r_trigger_amount", 46, "h", undefined, false, function(field) {
            if (field.value == 0) {
                wasd["r_lock"] = false
            }
            if (wasd["r_lock"]) {
                return
            }
            val = wasd["r"]
            if (field.value > 50) {
                engine.setValue("[Channel2]", "pfl", !val)
            } else {
                engine.setValue("[Channel2]", "pfl", val)
            }
        });
        packet.addControl("hid", "l_trigger", 8,"B", 0x02, false, function(field) {
            wasd["l_lock"] = true
            if (field.value) {
                val = wasd["l"] = !wasd["l"]
                engine.setValue("[Channel1]", "pfl", val)
            }
        });
        packet.addControl("hid","l_trigger_amount", 44, "h", undefined, false, function(field) {
            if (field.value == 0) {
                wasd["l_lock"] = false
            }
            if (wasd["l_lock"]) {
                return
            }
            val = wasd["l"]
            if (field.value > 50) {
                engine.setValue("[Channel1]", "pfl", !val)
            } else {
                engine.setValue("[Channel1]", "pfl", val)
            }
        });
        packet.setMinDelta("hid", "r_stick_x", 100);

        packet.addControl("[Channel2]","play", 11,"B", 0x04); // for some reason, only this works really well
        packet.addControl("[Channel1]","play", 10,"B", 0x40); // for some reason, only this works really well

        // packet.addControl("[Channel2]","jog_touch", 10,"B", 0x04); // for some reason, only this works really well
        // packet.addControl("[Channel1]","jog_touch", 10,"B", 0x02); // for some reason, only this works really well
        // packet.addControl("[Channel2]","jog_touch", 10,"B", 0x10); // for some reason, only this works really well
        // packet.addControl("[Channel1]","jog_touch", 10,"B", 0x08); // for some reason, only this works really well

        // this.controller.startAutoRepeatTimer = function(timer_id,interval) {
        //     if (controller.timers[timer_id])
        //         return;
        //     controller.timers[timer_id] = engine.beginTimer(
        //         interval,
        //         "SteamDeck.controller.autorepeatTimer()"
        //     );
        // }

        // packet.addControl("buttons","arrow_up", 9,"B", 0x01, false, function(field) {
        //     callback = function() {
        //         engine.setValue("[Library]","MoveUp", field.value); 
        //     }
        //     mycontroller.setAutoRepeat("buttons", "arrow_up", callback, 100);
        // });

        that = this;
        packet.addControl("buttons","arrow_up", 9,"B", 0x01, false, function(field) {
            // I can do better than mixxx's provided autoRepeat
            if (that.timers["buttons.arrow_up"]) {
                engine.stopTimer(that.timers["buttons.arrow_up"]);
                that.timers["buttons.arrow_up"] = null;
                return;
            }
            that.timers["buttons.arrow_up"] = engine.beginTimer(100, function() {
                // engine.setValue("[Library]","MoveUp", field.value); 
                engine.setValue("[Playlist]","SelectPrevTrack", field.value); 
            })
        });
        packet.addControl("buttons","arrow_down", 9,"B", 0x08, false, function(field) {
            // I can do better than mixxx's provided autoRepeat
            timer_id = "buttons.arrow_down"
            if (that.timers[timer_id]) {
                engine.stopTimer(that.timers[timer_id]);
                that.timers[timer_id] = null;
                return;
            }
            that.timers[timer_id] = engine.beginTimer(100, function() {
                // engine.setValue("[Library]","MoveDown", field.value); 
                engine.setValue("[Playlist]","SelectNextTrack", field.value); 
            })
        });
        packet.addControl("buttons","arrow_right", 9,"B", 0x02, false, function(field) { 
            modifiers = SteamDeck.controller.modifiers.modifiers;
            l = modifiers.l1 || modifiers.l5 || modifiers.l4
            r = modifiers.r1 || modifiers.r5 || modifiers.r4
            if (l) {
                engine.setValue("[Channel1]", "beatjump_forward", field.value); 
            }
            if (r) {
                engine.setValue("[Channel2]", "beatjump_forward", field.value); 
            }
            if (!l && !r) {
                engine.setValue("[Channel2]","LoadSelectedTrack", field.value);
            }
        });
        packet.addControl("buttons","arrow_left", 9,"B", 0x04, false,  function(field) {
            modifiers = SteamDeck.controller.modifiers.modifiers;
            l = modifiers.l1 || modifiers.l5 || modifiers.l4
            r = modifiers.r1 || modifiers.r5 || modifiers.r4
            if (l) {
                engine.setValue("[Channel1]", "beatjump_backward", field.value); 
            }
            if (r) {
                engine.setValue("[Channel2]", "beatjump_backward", field.value); 
            }
            if (!l && !r) {
                engine.setValue("[Channel1]","LoadSelectedTrack", field.value);
            }
        });


        volume_sidewidth = 24000
        scratch_natural_scroll = -1
        packet.addControl("rpad","touch", 10,"B", 0x10, false, function(field) { 
            r_pad_x = SteamDeck.packet.getField("hid", "r_pad_x").value
            if (field.value && r_pad_x < volume_sidewidth) {
                engine.scratchEnable(2, 128*3, 45, 1.0/8, (1.0/8)/32);
            } else {
                engine.scratchDisable(2);
            }
        });
        packet.addControl("hid","r_pad_x", 20, "h", undefined, true, function(field) {
            if (field.value == 0 || field.value == field.delta) { // if just pressed down, unpressed val is 0
                return;
            }
            if (field.value < volume_sidewidth) {
                val = field.delta / 400;
                engine.scratchTick(2, val * scratch_natural_scroll); 
            }
        });
        packet.addControl("hid","r_pad_y", 22, "h", undefined, false, function(field) {
            val = (field.value / 55000) + 0.5;
            channel = "[Channel2]"
            current_val = engine.getParameter(channel, "volume");
            if (SteamDeck.packet.getField("hid", "r_pad_x").value > volume_sidewidth && Math.abs(current_val - val) < 0.08)
                engine.setParameter(channel, "volume", val);
        });

        packet.addControl("lpad","touch", 10,"B", 0x08, false, function(field) {
            l_pad_x = SteamDeck.packet.getField("hid", "l_pad_x").value
            if (field.value && l_pad_x > -volume_sidewidth) {
                engine.scratchEnable(1, 128*3, 45, 1.0/8, (1.0/8)/32);
            } else {
                engine.scratchDisable(1);
            }
        });
        packet.addControl("hid","l_pad_x", 16, "h", undefined, true, function(field) {
            if (field.value == 0 || field.value == field.delta) { // if just pressed down, unpressed val is 0
                return;
            }
            if (field.value > -volume_sidewidth) {
                val = field.delta / 400;
                engine.scratchTick(1, val * scratch_natural_scroll); 
            }
        });
        packet.addControl("hid","l_pad_y", 18, "h", undefined, false, function(field) {
            val = (field.value / 55000) + 0.5;
            channel = "[Channel1]"
            current_val = engine.getParameter(channel, "volume");
            if (SteamDeck.packet.getField("hid", "l_pad_x").value < -volume_sidewidth && Math.abs(current_val - val) < 0.08)
                engine.setParameter(channel, "volume", val);
        });

        packet.addControl("modifiers","r5", 10,"B", 0x01);
        packet.addControl("modifiers","r4", 13,"B", 0x04);

        packet.addControl("modifiers","l5", 9,"B", 0x80);
        packet.addControl("modifiers","l4", 13,"B", 0x02);

        packet.addControl("modifiers","r1", 8,"B", 0x04);
        packet.addControl("modifiers","l1", 8,"B", 0x08);

        packet.addControl("modifiers","a", 8,"B", 0x80);

        // packet.addControl("hid","l_trigger_amount", 44, "h", undefined, false, function(field) {
        //     val = (field.value / 32767);
        //     modifiers = SteamDeck.controller.modifiers.modifiers;
        //     if (!modifiers.a) {
        //         engine.setParameter("[Channel1]", "volume", 1 - val);
        //     }
        // });
        // packet.addControl("hid","r_trigger_amount", 46, "h", undefined, false, function(field) {
        //     // console.log(Object.keys(field));
        //     val = (field.value / 32767);
        //     if (!modifiers.a) {
        //         engine.setParameter("[Channel2]", "volume", 1 - val);
        //     }
        // });

        // packet.addControl("hid","stick_y", 54, "h", undefined, false, this.test);
        // packet.setMinDelta("hid", "stick_y", 50);
        packet.addControl("hid","r_stick_x", 52, "h", undefined, false, function(field) {
            modifiers = SteamDeck.controller.modifiers.modifiers;
            val = ((field.value / 32767) / 2) + 0.5;
            console.log(modifiers)
            console.log(modifiers["r5"])
            if (modifiers["r5"] && modifiers["r4"]) {
                engine.setParameter("[Channel2]", "filterMid", val);
            } else if ( modifiers["r5"] ) {
                engine.setParameter("[Channel2]", "filterLow", val);
            } else if (modifiers["r4"]) {
                engine.setParameter("[Channel2]", "filterHigh", val);
            }
        });
        packet.setMinDelta("hid", "r_stick_x", 100);

        packet.addControl("hid","l_stick_x", 48, "h", undefined, false, function(field) {
            modifiers = SteamDeck.controller.modifiers.modifiers;
            val = ((field.value / 32767) / 2) + 0.5;
            console.log(modifiers)
            console.log(modifiers["l5"])
            if (modifiers["l5"] && modifiers["l4"]) {
                engine.setParameter("[Channel1]", "filterMid", val);
            } else if ( modifiers["l5"] ) {
                engine.setParameter("[Channel1]", "filterLow", val);
            } else if (modifiers["l4"]) {
                engine.setParameter("[Channel1]", "filterHigh", val);
            }
        });
        packet.setMinDelta("hid", "l_stick_x", 100);

        this.controller.registerInputPacket(packet)





        packet = new HIDPacket("setmode", 0x8d);
        packet.addControl("mode","mode",0,"B");
        packet.addControl("mode","padding",62,"B");
        this.controller.registerOutputPacket(packet);

        // packet = new HIDPacket("writeregister", 0x87);
        // packet.addControl("register","length",0,"B");
        // packet.addControl("register","register",1,"B");
        // packet.addControl("register","value",2,"B");
        // packet.addControl("register","padding",62,"B");
        // this.controller.registerOutputPacket(packet);
        function writeRegister(reg, val) {
            // this.controller.setOutput("register", "length", val.length + 1);
            // this.controller.setOutput("register", "register", reg);
            // this.controller.setOutput("register", "value", val);
            // this.controller.getOutputPacket("writeregister").send(true);
            const data = new Array();
            for (var i = 0; i < 63; i++) data[i] = 0;
            data[0] = val.length + 1
            data[1] = reg
            val.forEach(function(v, i) {
                data[i + 2] = v;
            })
            // controller.sendOutputReport(0x87, data)
            controller.send(data, data.length, 0x87)
        }

        packet = new HIDPacket("defaultmouse", 0x8e);
        packet.addControl("register","padding",62,"B");
        this.controller.registerOutputPacket(packet);

        packet = new HIDPacket("defaultmappings", 0x85);
        packet.addControl("register","padding",62,"B");
        this.controller.registerOutputPacket(packet);

        packet = new HIDPacket("clearmappings", 0x81);
        packet.addControl("register","padding",62,"B");
        this.controller.registerOutputPacket(packet);

        // if the controllers don't get this periodically, lizard brain takes over
        engine.beginTimer(2000, function() {
            writeRegister(0x08, [0x07, 0x01]);
            this.controller.getOutputPacket("clearmappings").send();
        });


        // this.controller.setOutput("mode","mode", 2);
        // this.controller.getOutputPacket("setmode").send(true);
    },

    // Mandatory function for mixxx controllers
    shutdown: function() {
        console.log('shutdown');
        this.controller.getOutputPacket("defaultmouse").send();
        this.controller.getOutputPacket("defaultmappings").send();
        this.controller.close();
    },

    // Mandatory function to receive anything from HID
    incomingData: function(data, length) {
        this.controller.parsePacket(data, length);
    },
}
