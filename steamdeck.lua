usb_capdata_f = Field.new("usb.capdata")
usb_datafragment_f = Field.new("usb.data_fragment")

function printtb(tb)
    for i, v in pairs(tb) do
        print(i, v)
    end
end


steamdeck_proto = Proto("steamdeck", "Steamdeck USB HID protocol")


steamdeck_feature = Proto("steamdeck.feature", "Steamdeck USB HID protocol feature report")
steamdeck_report = DissectorTable.new("steamdeck.feature.type", "Steam Deck Feature Report", ftypes.UINT8, base.HEX, steamdeck_feature)

steamdeck_feature.fields.message_type = ProtoField.uint8("steamdeck.feature.type", "Message Type", base.HEX, 
    {
        [0x80] = "SET_MAPPINGS",
        [0x81] = "CLEAR_MAPPINGS",
        [0x82] = "GET_MAPPINGS",
        [0x83] = "GET_ATTRIB",
        [0x84] = "GET_ATTRIB_LABEL",
        [0x85] = "DEFAULT_MAPPINGS",
        [0x86] = "FACTORY_RESET",
        [0x87] = "WRITE_REGISTER", -- has args
        [0x88] = "CLEAR_REGISTER",
        [0x89] = "READ_REGISTER",
        [0x8a] = "GET_REGISTER_LABEL",
        [0x8b] = "GET_REGISTER_MAX",
        [0x8c] = "GET_REGISTER_DEFAULT",
        [0x8d] = "SET_MODE",
        [0x8e] = "DEFAULT_MOUSE",
        [0x8f] = "FORCE_FEEDBACK", -- has args
        [0xb4] = "REQUEST_COMM_STATUS",
        [0xae] = "GET_SERIAL",
        [0xea] = "HAPTIC_PULSE",
    }
)

function steamdeck_feature.dissector(buffer, pinfo, root)
    if usb_datafragment_f() == nil then return end
	buffer = usb_datafragment_f().range

	local tree = root:add(steamdeck_feature, buffer())

	local filter_field = tree:add(steamdeck_proto, buffer)
    filter_field.hidden = true

	local _, type =tree:add_packet_field(steamdeck_feature.fields.message_type, buffer(0,1), ENC_LITTLE_ENDIAN)
    local type = buffer(0, 1):le_uint() -- why is previous type nil?

    if steamdeck_report:get_dissector(type) ~= nil then
        steamdeck_report:try(type, buffer(1):tvb(), pinfo, tree)
    end
end

-- DissectorTable.get("usb.control"):add(0xffff, steamdeck_feature)
register_postdissector(steamdeck_feature)


writeRegister = Proto("steamdeck.feature.write", "Steamdeck USB HID Register Write")
writeRegister.fields.message_length = ProtoField.uint8("steamdeck.feature.write.length", "Data length", base.DEC)
writeRegister.fields.message_register = ProtoField.uint8("steamdeck.feature.write.dest", "Destination register", base.HEX, 
    {
        [0x07] = "LPAD_MODE", -- 07 to disable, 00 to enable
        [0x08] = "RPAD_MODE", -- 07 to disable mouse, 00 to enable mouse
        [0x18] = "RPAD_MARGIN", -- boolean
        [0x30] = "GYRO_MODE", -- 00 to disable, 0x14 to enable
        [0x34] = "LPAD_CLICK_PRESSURE",
        [0x35] = "LPAD_CLICK_PRESSURE",
    }
)
writeRegister.fields.message_value = ProtoField.bytes("steamdeck.feature.write.data", "Register data")
function writeRegister.dissector(buffer, pinfo, tree)
    local length = buffer(0, 1):le_uint()

	local filter_field = tree:add(writeRegister, buffer(0, length + 1))
    filter_field.hidden = true

	tree:add(writeRegister.fields.message_length, buffer(0,1))

    -- iterate over length // 3, field 1 is register field 2+3 are bytes
    for i=1,length,3 do
        tree:add(writeRegister.fields.message_register, buffer(i, 1))
        tree:add(writeRegister.fields.message_value, buffer(i+1, 2))
    end

end
steamdeck_report:add(0x87, writeRegister)










steamdeck_input = Proto("steamdeck.input", "Steamdeck USB HID protocol input report")

steamdeck_input.fields.major_ver = ProtoField.uint8("steamdeck.input.major_ver", "Major version", base.HEX)
steamdeck_input.fields.minor_ver = ProtoField.uint8("steamdeck.input.minor_ver", "Minor version", base.HEX)
steamdeck_input.fields.report_type = ProtoField.uint8("steamdeck.input.report_type", "Report type", base.HEX)
steamdeck_input.fields.report_size = ProtoField.uint8("steamdeck.input.report_size", "Report size")
steamdeck_input.fields.frame_num = ProtoField.uint32("steamdeck.input.frame_num", "Frame counter")
steamdeck_input.fields.r2            = ProtoField.bool("steamdeck.input.r2",            "R2",            8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields.l2            = ProtoField.bool("steamdeck.input.l2",            "L2",            8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.r1            = ProtoField.bool("steamdeck.input.r1",            "R1",            8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields.l1            = ProtoField.bool("steamdeck.input.l1",            "L1",            8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields.y             = ProtoField.bool("steamdeck.input.y",             "y",             8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields.b             = ProtoField.bool("steamdeck.input.b",             "b",             8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields.x             = ProtoField.bool("steamdeck.input.x",             "x",             8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields.a             = ProtoField.bool("steamdeck.input.a",             "a",             8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields.up            = ProtoField.bool("steamdeck.input.up",            "up",            8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields.right         = ProtoField.bool("steamdeck.input.right",         "right",         8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.left          = ProtoField.bool("steamdeck.input.left",          "left",          8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields.down          = ProtoField.bool("steamdeck.input.down",          "down",          8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields.options       = ProtoField.bool("steamdeck.input.options",       "options",       8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields.steam         = ProtoField.bool("steamdeck.input.steam",         "steam",         8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields.menu          = ProtoField.bool("steamdeck.input.menu",          "menu",          8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields.l5            = ProtoField.bool("steamdeck.input.l5",            "l5",            8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields.r5            = ProtoField.bool("steamdeck.input.r5",            "r5",            8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields.l_pad_press   = ProtoField.bool("steamdeck.input.l_pad_press",   "l_pad_press",   8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.r_pad_press   = ProtoField.bool("steamdeck.input.r_pad_press",   "r_pad_press",   8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields.l_pad_touch   = ProtoField.bool("steamdeck.input.l_pad_touch",   "l_pad_touch",   8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields.r_pad_touch   = ProtoField.bool("steamdeck.input.r_pad_touch",   "r_pad_touch",   8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields._unk3         = ProtoField.bool("steamdeck.input._unk3",         "_unk3",         8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields.l3            = ProtoField.bool("steamdeck.input.l3",            "l3",            8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields._unk4         = ProtoField.bool("steamdeck.input._unk4",         "_unk4",         8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields._unk5         = ProtoField.bool("steamdeck.input._unk5",         "_unk5",         8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields._unk6         = ProtoField.bool("steamdeck.input._unk6",         "_unk6",         8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.r3            = ProtoField.bool("steamdeck.input.r3",            "r3",            8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields._unk7         = ProtoField.bool("steamdeck.input._unk7",         "_unk7",         8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields._unk8         = ProtoField.bool("steamdeck.input._unk8",         "_unk8",         8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields._unk9         = ProtoField.bool("steamdeck.input._unk9",         "_unk9",         8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields._unk10        = ProtoField.bool("steamdeck.input._unk10",        "_unk10",        8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields._unk11        = ProtoField.bool("steamdeck.input._unk11",        "_unk11",        8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields._unk12        = ProtoField.bool("steamdeck.input._unk12",        "_unk12",        8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields._unk13        = ProtoField.bool("steamdeck.input._unk13",        "_unk13",        8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields._unk14        = ProtoField.bool("steamdeck.input._unk14",        "_unk14",        8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields._unk15        = ProtoField.bool("steamdeck.input._unk15",        "_unk15",        8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields._unk16        = ProtoField.bool("steamdeck.input._unk16",        "_unk16",        8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields._unk17        = ProtoField.bool("steamdeck.input._unk17",        "_unk17",        8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields._unk18        = ProtoField.bool("steamdeck.input._unk18",        "_unk18",        8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields._unk19        = ProtoField.bool("steamdeck.input._unk19",        "_unk19",        8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields._unk20        = ProtoField.bool("steamdeck.input._unk20",        "_unk20",        8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields.l4            = ProtoField.bool("steamdeck.input.l4",            "l4",            8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.r4            = ProtoField.bool("steamdeck.input.r4",            "r4",            8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields._unk21        = ProtoField.bool("steamdeck.input._unk21",        "_unk21",        8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields._unk22        = ProtoField.bool("steamdeck.input._unk22",        "_unk22",        8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields._unk23        = ProtoField.bool("steamdeck.input._unk23",        "_unk23",        8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields.l_stick_touch = ProtoField.bool("steamdeck.input.l_stick_touch", "r_stick_touch", 8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields.r_stick_touch = ProtoField.bool("steamdeck.input.r_stick_touch", "l_stick_touch", 8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields._unk24        = ProtoField.bool("steamdeck.input._unk24",        "_unk24",        8, {"pressed", "depressed"}, 0x01)
steamdeck_input.fields._unk25        = ProtoField.bool("steamdeck.input._unk25",        "_unk25",        8, {"pressed", "depressed"}, 0x02)
steamdeck_input.fields.quick_access  = ProtoField.bool("steamdeck.input.quick_access",  "quick_access",  8, {"pressed", "depressed"}, 0x04)
steamdeck_input.fields._unk26        = ProtoField.bool("steamdeck.input._unk26",        "_unk26",        8, {"pressed", "depressed"}, 0x08)
steamdeck_input.fields._unk27        = ProtoField.bool("steamdeck.input._unk27",        "_unk27",        8, {"pressed", "depressed"}, 0x10)
steamdeck_input.fields._unk28        = ProtoField.bool("steamdeck.input._unk28",        "_unk28",        8, {"pressed", "depressed"}, 0x20)
steamdeck_input.fields._unk29        = ProtoField.bool("steamdeck.input._unk29",        "_unk29",        8, {"pressed", "depressed"}, 0x40)
steamdeck_input.fields._unk30        = ProtoField.bool("steamdeck.input._unk30",        "_unk30",        8, {"pressed", "depressed"}, 0x80)
steamdeck_input.fields._unk31 = ProtoField.uint8("steamdeck.input._unk31")
steamdeck_input.fields.l_pad_x  = ProtoField.int16("steamdeck.input.l_pad_x","l_pad_x") 
steamdeck_input.fields.l_pad_y  = ProtoField.int16("steamdeck.input.l_pad_y","l_pad_y") 
steamdeck_input.fields.r_pad_x  = ProtoField.int16("steamdeck.input.r_pad_x","r_pad_x") 
steamdeck_input.fields.r_pad_y  = ProtoField.int16("steamdeck.input.r_pad_y","r_pad_y") 
steamdeck_input.fields.accel_x  = ProtoField.int16("steamdeck.input.accel_x","accel_x") 
steamdeck_input.fields.accel_y  = ProtoField.int16("steamdeck.input.accel_y","accel_y") 
steamdeck_input.fields.accel_z  = ProtoField.int16("steamdeck.input.accel_z","accel_z") 
steamdeck_input.fields.pitch    = ProtoField.int16("steamdeck.input.pitch",  "pitch") 
steamdeck_input.fields.yaw      = ProtoField.int16("steamdeck.input.yaw",    "yaw") 
steamdeck_input.fields.roll     = ProtoField.int16("steamdeck.input.roll",   "roll") 
steamdeck_input.fields.gyro_w   = ProtoField.int16("steamdeck.input.gyro_w", "gyro_w") 
steamdeck_input.fields.gyro_x   = ProtoField.int16("steamdeck.input.gyro_x", "gyro_x") 
steamdeck_input.fields.gyro_y   = ProtoField.int16("steamdeck.input.gyro_w", "gyro_w") 
steamdeck_input.fields.gyro_z   = ProtoField.int16("steamdeck.input.gyro_z", "gyro_z") 
steamdeck_input.fields.l_trigg  = ProtoField.uint16("steamdeck.input.l_trigg", "l_trigg")
steamdeck_input.fields.r_trigg  = ProtoField.uint16("steamdeck.input.r_trigg", "r_trigg")
steamdeck_input.fields.l_stick_x = ProtoField.int16("steamdeck.input.l_stick_x", "l_stick_x") 
steamdeck_input.fields.l_stick_y = ProtoField.int16("steamdeck.input.l_stick_y", "l_stick_y") 
steamdeck_input.fields.r_stick_x = ProtoField.int16("steamdeck.input.r_stick_x", "r_stick_x") 
steamdeck_input.fields.r_stick_y = ProtoField.int16("steamdeck.input.r_stick_y", "r_stick_y") 
steamdeck_input.fields.l_pad_force   = ProtoField.uint16("steamdeck.input.l_pad_force", "l_pad_force")
steamdeck_input.fields.r_pad_force   = ProtoField.uint16("steamdeck.input.r_pad_force", "r_pad_force")
steamdeck_input.fields.l_stick_force = ProtoField.uint16("steamdeck.input.l_stick_force", "l_stick_force")
steamdeck_input.fields.r_stick_force = ProtoField.uint16("steamdeck.input.r_stick_force", "r_stick_force")

function steamdeck_input.dissector(buffer, pinfo, root)
    if usb_capdata_f() == nil then return end
	buffer = usb_capdata_f().range

	local tree = root:add(steamdeck_input, buffer())

	local filter_field = tree:add(steamdeck_proto, buffer)
    filter_field.hidden = true

	tree:add_le(steamdeck_input.fields.major_ver, buffer(0,1))
	tree:add_le(steamdeck_input.fields.minor_ver, buffer(1,1))
	tree:add_le(steamdeck_input.fields.report_type, buffer(2,1))
	tree:add_le(steamdeck_input.fields.report_size, buffer(3,1))
	tree:add_le(steamdeck_input.fields.frame_num, buffer(4,4))
	tree:add_le(steamdeck_input.fields.r2,                      buffer(8, 1))
	tree:add_le(steamdeck_input.fields.l2,                      buffer(8, 1))
	tree:add_le(steamdeck_input.fields.r1,                      buffer(8, 1))
	tree:add_le(steamdeck_input.fields.l1,                      buffer(8, 1))
	tree:add_le(steamdeck_input.fields.y,                       buffer(8, 1))
	tree:add_le(steamdeck_input.fields.b,                       buffer(8, 1))
	tree:add_le(steamdeck_input.fields.x,                       buffer(8, 1))
	tree:add_le(steamdeck_input.fields.a,                       buffer(8, 1))
	tree:add_le(steamdeck_input.fields.up,                      buffer(9, 1))
	tree:add_le(steamdeck_input.fields.right,                   buffer(9, 1))
	tree:add_le(steamdeck_input.fields.left,                    buffer(9, 1))
	tree:add_le(steamdeck_input.fields.down,                    buffer(9, 1))
	tree:add_le(steamdeck_input.fields.options,                 buffer(9, 1))
	tree:add_le(steamdeck_input.fields.steam,                   buffer(9, 1))
	tree:add_le(steamdeck_input.fields.menu,                    buffer(9, 1))
	tree:add_le(steamdeck_input.fields.l5,                      buffer(9, 1))
	tree:add_le(steamdeck_input.fields.r5,                      buffer(10,1))
	tree:add_le(steamdeck_input.fields.l_pad_press,             buffer(10,1))
	tree:add_le(steamdeck_input.fields.r_pad_press,             buffer(10,1))
	tree:add_le(steamdeck_input.fields.l_pad_touch,             buffer(10,1))
	tree:add_le(steamdeck_input.fields.r_pad_touch,             buffer(10,1))
	 tree:add_le(steamdeck_input.fields._unk3,                buffer(10,1))
	tree:add_le(steamdeck_input.fields.l3,                      buffer(10,1))
	tree:add_le(steamdeck_input.fields._unk4,                buffer(10,1))
	tree:add_le(steamdeck_input.fields._unk5,                buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk6,                buffer(11,1))
	tree:add_le(steamdeck_input.fields.r3,                      buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk7,                buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk8,                buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk9,                buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk10,               buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk11,               buffer(11,1))
	tree:add_le(steamdeck_input.fields._unk12,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk13,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk14,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk15,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk16,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk17,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk18,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk19,               buffer(12,1))
	tree:add_le(steamdeck_input.fields._unk20,               buffer(13,1))
	tree:add_le(steamdeck_input.fields.l4,                      buffer(13,1))
	tree:add_le(steamdeck_input.fields.r4,                      buffer(13,1))
	tree:add_le(steamdeck_input.fields._unk21,               buffer(13,1))
	tree:add_le(steamdeck_input.fields._unk22,               buffer(13,1))
	tree:add_le(steamdeck_input.fields._unk23,               buffer(13,1))
	tree:add_le(steamdeck_input.fields.l_stick_touch,           buffer(13,1))
	tree:add_le(steamdeck_input.fields.r_stick_touch,           buffer(13,1))
	tree:add_le(steamdeck_input.fields._unk24,               buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk25,               buffer(14,1))
	tree:add_le(steamdeck_input.fields.quick_access ,           buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk26,               buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk27,               buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk28,               buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk29,               buffer(14,1))
	tree:add_le(steamdeck_input.fields._unk30,               buffer(14,1))
    
	-- tree:add_le(steamdeck_input.fields._unk31,               buffer(15,1))
	tree:add_le(steamdeck_input.fields.l_pad_x,          buffer(16,2))
	tree:add_le(steamdeck_input.fields.l_pad_y,          buffer(18,2))
	tree:add_le(steamdeck_input.fields.r_pad_x,          buffer(20,2))
	tree:add_le(steamdeck_input.fields.r_pad_y,          buffer(22,2))
	tree:add_le(steamdeck_input.fields.accel_x,          buffer(24,2))
	tree:add_le(steamdeck_input.fields.accel_y,          buffer(26,2))
	tree:add_le(steamdeck_input.fields.accel_z,          buffer(28,2))
	tree:add_le(steamdeck_input.fields.pitch,            buffer(30,2))
	tree:add_le(steamdeck_input.fields.yaw,              buffer(32,2))
	tree:add_le(steamdeck_input.fields.roll,             buffer(34,2))
	tree:add_le(steamdeck_input.fields.gyro_w,           buffer(36,2))
	tree:add_le(steamdeck_input.fields.gyro_x,           buffer(38,2))
	tree:add_le(steamdeck_input.fields.gyro_y,           buffer(40,2))
	tree:add_le(steamdeck_input.fields.gyro_z,           buffer(42,2))
	tree:add_le(steamdeck_input.fields.l_trigg,          buffer(44,2))
	tree:add_le(steamdeck_input.fields.r_trigg,          buffer(46,2))
	tree:add_le(steamdeck_input.fields.l_stick_x,        buffer(48,2))
	tree:add_le(steamdeck_input.fields.l_stick_y,        buffer(50,2))
	tree:add_le(steamdeck_input.fields.r_stick_x,        buffer(52,2))
	tree:add_le(steamdeck_input.fields.r_stick_y,        buffer(54,2))
	tree:add_le(steamdeck_input.fields.l_pad_force,      buffer(56,2))
	tree:add_le(steamdeck_input.fields.r_pad_force,      buffer(58,2))
	tree:add_le(steamdeck_input.fields.l_stick_force,    buffer(60,2))
	tree:add_le(steamdeck_input.fields.r_stick_force,    buffer(62,2))
end

register_postdissector(steamdeck_input)
