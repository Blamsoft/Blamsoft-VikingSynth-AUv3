-- Apollo GUI Script
-- Copyright 2012 Blamsoft, Inc.
format_version = "1.0"

front = jbox.panel{
	graphics= { main_node="/root/Panel" },
	widgets = {
		-- Device Name
		jbox.device_name{
			graphics={
				main_node="/root/synthesizer/Device_Name",
			},
		},
		-- Patch Browser
		jbox.patch_browse_group{
			graphics={
				main_node="/root/synthesizer/Patch_Browser_Group",
			},
		},
		jbox.patch_name{
			graphics={
				main_node="/root/synthesizer/Patch_Display",
				--boundaries={left=-65, right=65, bottom=-3, top=3}
			},
			text_style = "Bold LCD font",
			fg_color = {0,0,0},
			loader_alt_color = {0,0,0},
			center = true,
		},
		-- ui_group = "none"
		-- Pitch Bend Range Display
		jbox.value_display{
			graphics={
				main_node="/root/synthesizer/Range_Display"
			},
			value = "/custom_properties/pitch_range",
			text_style = "Bold LCD font",
			text_color = { 0, 0, 0, 255 },
			-- ui_name = "Pitch Wheel Range"
			-- short_ui_name = "Range"
			-- shortest_ui_name = "PWR"
			-- min = 1
			-- max = 24
			-- default = 11
			-- decimals = 0
			-- au_ui_type = "slider"
		},
		-- Pitch Bend Range Control
		jbox.up_down_button{
			graphics={
				main_node="/root/synthesizer/Range_Up_Down"
			},
			value = "/custom_properties/pitch_range",
		},
		jbox.pitch_wheel {
			graphics={
				main_node="/root/synthesizer/Pitch_Wheel",
			},
			value = "/custom_properties/pitch_bend",
			-- ui_name = "Pitch Wheel"
			-- performance = pitchbend
			-- iir = 0.995
		},
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Mod_Wheel",
			},
			value="/custom_properties/mod_wheel",
			-- ui_name = "Mod Wheel"
			-- performance = modwheel
			-- iir = 0.995
		},
		--jbox.float{
			-- value="/custom_properties/pressure",
			-- performance = aftertouch
		--},
		--jbox.float{
			-- value="/custom_properties/sustain",
			-- performance = sustainpedal
		--},
		-- Gate LED
		jbox.sequence_meter{
			graphics={
				main_node="/root/synthesizer/Gate_LED",
			},
			value="/custom_properties/gate_led",
			-- ui_name = "Gate LED"
			-- min = 0
			-- max = 10
			-- decimals = 0
			-- rt_owner = true
		},
	    -- ui_group = "LFO"
		-- LFO Rate LED
		jbox.sequence_meter{
			graphics={
				main_node="/root/synthesizer/Main_Panel/LFO_Column/Rate_LED",
			},
			value="/custom_properties/rate_led",
			-- ui_name = "Rate LED"
			-- min = 0
			-- max = 10
			-- decimals = 0
			-- rt_owner = true
		},
		-- LFO Rate Knob
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/LFO_Column/Rate",
				boundaries={left=-17, right=17, bottom=-21, top=17},
				hit_boundaries={left=-15, right=15, bottom=-15, top=15},
			},
			value_switch = "/custom_properties/lfo_sync",
			values={
				"/custom_properties/lfo_rate_normal",
				-- ui_name = "LFO Rate"
				-- short_ui_name = "Rate"
				-- shortest_ui_name = "LFOR"
				-- default = 0.25
				-- data_to_gui = 0.2*math.pow(2, 7.9657842846620870436109582884682*data_value)
				-- gui_to_data = (1/7.9657842846620870436109582884682)*math.log10(gui_value/0.2)/math.log10(2)
				-- units = "Hz"
				-- iir = 0.995
				-- decimals = 1
				-- midi_cc = 3
				-- au_ui_type = "none"
				"/custom_properties/lfo_rate_normal",
				"/custom_properties/lfo_rate_normal",
				"/custom_properties/lfo_rate_synced",
				-- ui_name = "LFO Rate Synced"
				-- short_ui_name = "Synced"
				-- shortest_ui_name = "LFOS"
				-- default = 6
				-- ui_selector_text = "16/4"
				-- ui_selector_text = "12/4"
				-- ui_selector_text = "8/4"
				-- ui_selector_text = "7/4"
				-- ui_selector_text = "3/2"
				-- ui_selector_text = "5/4"
				-- ui_selector_text = "4/4"
				-- ui_selector_text = "3/4"
				-- ui_selector_text = "1/2"
				-- ui_selector_text = "3/8"
				-- ui_selector_text = "1/4"
				-- ui_selector_text = "3/16"
				-- ui_selector_text = "1/8T"
				-- ui_selector_text = "1/8"
				-- ui_selector_text = "1/16T"
				-- ui_selector_text = "1/16"
				-- ui_selector_text = "1/32T"
				-- ui_selector_text = "1/32"
				-- ui_selector_text = "1/64"
				-- ui_selector_text = "1/128"
				-- au_ui_type = "none"
			},
		},
		-- LFO Sync Knob
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/LFO_Column/LFO_Sync",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/lfo_sync",
			-- ui_name = "LFO Sync"
			-- short_ui_name = "LFO Sync"
			-- shortest_ui_name = "LSyn"
			-- ui_selector_text = "Free"
			-- ui_selector_text = "Gate"
			-- ui_selector_text = "KB"
			-- ui_selector_text = "Sync"
			-- midi_cc = 67
			-- au_ui_type = "popup"
		},
		-- ui_group = "Tuning"
		-- Fine Tune Knob
		jbox.zero_snap_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/LFO_Column/Fine_Tune",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/fine_tune",
			-- ui_name = "Fine Tune"
			-- short_ui_name = "Tune"
			-- shortest_ui_name = "Tune"
			-- default = 0.5
			-- min = -3
			-- max = 3
			-- decimals = 2
			-- au_ui_type = "slider"
		},
		-- Glide Rate Knob
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/LFO_Column/Glide_Rate",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/glide_rate",
			-- ui_name = "Glide Rate"
			-- short_ui_name = "Glide"
			-- shortest_ui_name = "Glid"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- midi_cc = 5
			-- au_ui_type = "knob"
		},
		-- ui_group = "MW Mod Bus"
		-- MW Source
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mod_Wheel_Column/Source",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/mw_source",
			-- ui_name = "Mod Wheel Source"
			-- short_ui_name = "MW Src"
			-- shortest_ui_name = "MSrc"
			-- ui_selector_text = "Triangle"
			-- ui_selector_text = "Square"
			-- ui_selector_text = "Osc 3"
			-- ui_selector_text = "S+H"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "Constant"
			-- ui_selector_text = "-Constant"
			-- ui_selector_text = "Noise"
			-- ui_selector_text = "Filt Env"
			-- ui_selector_text = "-Filt Env"
			-- ui_selector_text = "S - Filt Env"
			-- ui_selector_text = "Filt Env - S"
			-- ui_selector_text = "Vol Env"
			-- ui_selector_text = "-Vol Env"
			-- ui_selector_text = "S - Vol Env"
			-- ui_selector_text = "Vol Env - S"
			-- ui_selector_text = "S+H Filt"
			-- ui_selector_text = "Osc 1"
			-- ui_selector_text = "Osc 2"
			-- midi_cc = 68
			-- au_ui_type = "popup"
		},
		-- MW Destination
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mod_Wheel_Column/Destination",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/mw_destination",
			-- ui_name = "Mod Wheel Destination"
			-- short_ui_name = "MW Dest"
			-- shortest_ui_name = "MDes"
			-- ui_selector_text = "Pitch"
			-- ui_selector_text = "Osc 2"
			-- ui_selector_text = "Osc 3"
			-- ui_selector_text = "Filt"
			-- ui_selector_text = "Wave"
			-- ui_selector_text = "LFO Rate"
			-- ui_selector_text = "Resonance"
			-- ui_selector_text = "Spacing"
			-- ui_selector_text = "Pan"
			-- ui_selector_text = "Osc 1 Amt"
			-- ui_selector_text = "Osc 2 Amt"
			-- ui_selector_text = "Osc 3 Amt"
			-- ui_selector_text = "Noise Amt"
			-- ui_selector_text = "Master Vol"
			-- midi_cc = 69
			-- au_ui_type = "popup"
		},
		-- MW Shaping
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mod_Wheel_Column/Shaping",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/mw_shaping",
			-- ui_name = "Mod Wheel Shaping"
			-- short_ui_name = "MW Shape"
			-- shortest_ui_name = "MShp"
			-- ui_selector_text = "Filt. Env"
			-- ui_selector_text = "Velocity"
			-- ui_selector_text = "Pressure"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "Constant"
			-- ui_selector_text = "PW"
			-- ui_selector_text = "MW"
			-- ui_selector_text = "Note"
			-- ui_selector_text = "LFO Rate"
			-- ui_selector_text = "Glide"
			-- ui_selector_text = "MW Amt"
			-- ui_selector_text = "On Amt"
			-- ui_selector_text = "On Bus"
			-- ui_selector_text = "1 Octave"
			-- ui_selector_text = "1 Wave"
			-- ui_selector_text = "2 Freq"
			-- ui_selector_text = "2 Octave"
			-- ui_selector_text = "2 Wave"
			-- ui_selector_text = "3 Freq"
			-- ui_selector_text = "3 Octave"
			-- ui_selector_text = "3 Wave"
			-- ui_selector_text = "Osc 1 Amt"
			-- ui_selector_text = "Osc 2 Amt"
			-- ui_selector_text = "Osc 3 Amt"
			-- ui_selector_text = "Noise Amt"
			-- ui_selector_text = "Cutoff"
			-- ui_selector_text = "Spacing"
			-- ui_selector_text = "Resonance"
			-- ui_selector_text = "KB Amt"
			-- ui_selector_text = "Filt Att"
			-- ui_selector_text = "Filt Dec"
			-- ui_selector_text = "Filt Sus"
			-- ui_selector_text = "Filt Rel"
			-- ui_selector_text = "Filt Amt"
			-- ui_selector_text = "Vol Att"
			-- ui_selector_text = "Vol Dec"
			-- ui_selector_text = "Vol Sus"
			-- ui_selector_text = "Vol Rel"
			-- ui_selector_text = "Master Vol"
			-- default = 3
			-- midi_cc = 70
			-- au_ui_type = "popup"
		},
		-- MW Amount
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mod_Wheel_Column/Amount",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/mw_amount",
			-- ui_name = "Mod Wheel Amount"
			-- short_ui_name = "MW Amt"
			-- shortest_ui_name = "MAmt"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 6
			-- au_ui_type = "knob"
		},
		-- ui_group = "On Mod Bus"
		-- On Source
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/On_Column/Source",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/on_source",
			-- ui_name = "On Source"
			-- short_ui_name = "On Src"
			-- shortest_ui_name = "OSrc"
			-- ui_selector_text = "Triangle"
			-- ui_selector_text = "Square"
			-- ui_selector_text = "Osc 3"
			-- ui_selector_text = "S+H"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "Constant"
			-- ui_selector_text = "-Constant"
			-- ui_selector_text = "Noise"
			-- ui_selector_text = "Filt Env"
			-- ui_selector_text = "-Filt Env"
			-- ui_selector_text = "S - Filt Env"
			-- ui_selector_text = "Filt Env - S"
			-- ui_selector_text = "Vol Env"
			-- ui_selector_text = "-Vol Env"
			-- ui_selector_text = "S - Vol Env"
			-- ui_selector_text = "Vol Env - S"
			-- ui_selector_text = "S+H Filt"
			-- ui_selector_text = "Osc 1"
			-- ui_selector_text = "Osc 2"
			-- midi_cc = 71
			-- au_ui_type = "popup"
		},
		-- On Destination
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/On_Column/Destination",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/on_destination",
			-- ui_name = "On Destination"
			-- short_ui_name = "On Dest"
			-- shortest_ui_name = "ODes"
			-- ui_selector_text = "Pitch"
			-- ui_selector_text = "Osc 2"
			-- ui_selector_text = "Osc 3"
			-- ui_selector_text = "Filt"
			-- ui_selector_text = "Wave"
			-- ui_selector_text = "LFO Rate"
			-- ui_selector_text = "Resonance"
			-- ui_selector_text = "Spacing"
			-- ui_selector_text = "Pan"
			-- ui_selector_text = "Osc 1 Amt"
			-- ui_selector_text = "Osc 2 Amt"
			-- ui_selector_text = "Osc 3 Amt"
			-- ui_selector_text = "Noise Amt"
			-- ui_selector_text = "Master Vol"
			-- midi_cc = 72
			-- au_ui_type = "popup"
		},
		-- On Shaping
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/On_Column/Shaping",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/on_shaping",
			-- ui_name = "On Shaping"
			-- short_ui_name = "Shaping"
			-- shortest_ui_name = "OShp"
			-- ui_selector_text = "Filt. Env"
			-- ui_selector_text = "Velocity"
			-- ui_selector_text = "Pressure"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "Constant"
			-- ui_selector_text = "PW"
			-- ui_selector_text = "MW"
			-- ui_selector_text = "Note"
			-- ui_selector_text = "LFO Rate"
			-- ui_selector_text = "Glide"
			-- ui_selector_text = "MW Amt"
			-- ui_selector_text = "MW Bus"
			-- ui_selector_text = "On Amt"
			-- ui_selector_text = "1 Octave"
			-- ui_selector_text = "1 Wave"
			-- ui_selector_text = "2 Freq"
			-- ui_selector_text = "2 Octave"
			-- ui_selector_text = "2 Wave"
			-- ui_selector_text = "3 Freq"
			-- ui_selector_text = "3 Octave"
			-- ui_selector_text = "3 Wave"
			-- ui_selector_text = "Osc 1 Amt"
			-- ui_selector_text = "Osc 2 Amt"
			-- ui_selector_text = "Osc 3 Amt"
			-- ui_selector_text = "Noise Amt"
			-- ui_selector_text = "Cutoff"
			-- ui_selector_text = "Spacing"
			-- ui_selector_text = "Resonance"
			-- ui_selector_text = "KB Amt"
			-- ui_selector_text = "Filt Att"
			-- ui_selector_text = "Filt Dec"
			-- ui_selector_text = "Filt Sus"
			-- ui_selector_text = "Filt Rel"
			-- ui_selector_text = "Filt Amt"
			-- ui_selector_text = "Vol Att"
			-- ui_selector_text = "Vol Dec"
			-- ui_selector_text = "Vol Sus"
			-- ui_selector_text = "Vol Rel"
			-- ui_selector_text = "Master Vol"
			-- default = 3
			-- midi_cc = 73
			-- au_ui_type = "popup"
		},
		-- On Amount
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/On_Column/Amount",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/on_amount",
			-- ui_name = "On Amount"
			-- short_ui_name = "On Amt"
			-- shortest_ui_name = "OAmt"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 8
			-- au_ui_type = "knob"
		},
		-- ui_group = "Oscillator 1"
		-- OSC 1 Octave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC1_Column/Octave",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/osc1_octave",
			-- ui_name = "Osc 1 Octave"
			-- short_ui_name = "OSC1 Oct"
			-- shortest_ui_name = "Oct1"
			-- ui_selector_text = "32'"
			-- ui_selector_text = "16'"
			-- ui_selector_text = "8'"
			-- ui_selector_text = "4'"
			-- ui_selector_text = "2'"
			-- ui_selector_text = "1'"
			-- default = 2
			-- au_ui_type = "slider"
		},
		-- OSC 1 Wave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC1_Column/Wave",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc1_wave",
			-- ui_name = "Osc 1 Wave"
			-- short_ui_name = "OSC1 Wav"
			-- shortest_ui_name = "Wav1"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 9
			-- au_ui_type = "knob"
		},
		-- 1-2 Sync
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Switches_Row/1_2_Sync",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/one_two_sync",
			-- ui_name = "Osc 1 - Osc 2 Sync"
			-- short_ui_name = "Sync 1-2"
			-- shortest_ui_name = "OSyn"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- midi_cc = 77
			-- au_ui_type = "button"
		},
		-- ui_group = "Oscillator 2"
		-- OSC 2 Frequency
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC2_Column/Frequency",
				boundaries={left=-17, right=17, bottom=-21, top=17},
				hit_boundaries={left=-15, right=15, bottom=-15, top=15},
			},
			value_switch = "/custom_properties/osc2_freq_sensitivity",
			values={
				"/custom_properties/osc2_freq_normal",
				-- ui_name = "Osc 2 Frequency"
				-- short_ui_name = "OSC2 Fre"
				-- shortest_ui_name = "Fre2"
				-- default = 0.5
				-- min = -7
				-- max = 7
				-- decimals = 1
				-- iir = 0.995
				-- midi_cc = 10
				-- au_ui_type = "none"
				"/custom_properties/osc2_freq_sensitive",
				-- ui_name = "Osc 2 Frequency Fine"
				-- short_ui_name = "OSC2 Frs"
				-- shortest_ui_name = "Frs2"
				-- default = 0.5
				-- min = -0.7
				-- max = 0.7
				-- decimals = 2
				-- iir = 0.995
				-- au_ui_type = "none"
			},
		},
		-- OSC 2 Octave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC2_Column/Octave",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/osc2_octave",
			-- ui_name = "Osc 2 Octave"
			-- short_ui_name = "OSC2 Oct"
			-- shortest_ui_name = "Oct2"
			-- ui_selector_text = "32'"
			-- ui_selector_text = "16'"
			-- ui_selector_text = "8'"
			-- ui_selector_text = "4'"
			-- ui_selector_text = "2'"
			-- ui_selector_text = "1'"
			-- default = 2
			-- au_ui_type = "slider"
		},
		-- OSC 2 Wave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC2_Column/Wave",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc2_wave",
			-- ui_name = "Osc 2 Wave"
			-- short_ui_name = "OSC2 Wav"
			-- shortest_ui_name = "Wav2"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 11
			-- au_ui_type = "knob"
		},
		-- ui_group = "Oscillator 3"
		-- OSC 3 Frequency
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC3_Column/Frequency",
				boundaries={left=-17, right=17, bottom=-21, top=17},
				hit_boundaries={left=-15, right=15, bottom=-15, top=15},
			},
			value_switch = "/custom_properties/osc3_freq_sensitivity",
			values={
				"/custom_properties/osc3_freq_normal",
				-- ui_name = "Osc 3 Frequency"
				-- short_ui_name = "OSC3 Fre"
				-- shortest_ui_name = "Fre3"
				-- default = 0.5
				-- min = -7
				-- max = 7
				-- decimals = 1
				-- iir = 0.995
				-- midi_cc = 12
				-- au_ui_type = "none"
				"/custom_properties/osc3_freq_sensitive",
				-- ui_name = "Osc 3 Frequency Fine"
				-- short_ui_name = "OSC3 Frs"
				-- shortest_ui_name = "Frs3"
				-- default = 0.5
				-- min = -0.7
				-- max = 0.7
				-- decimals = 2
				-- iir = 0.995
				-- au_ui_type = "none"
			},
		},
		-- OSC 3 Octave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC3_Column/Octave",
				boundaries={left=-16, right=16, bottom=-20, top=16},
				hit_boundaries={left=-14, right=14, bottom=-14, top=14},
			},
			value = "/custom_properties/osc3_octave",
			-- ui_name = "Osc 3 Octave"
			-- short_ui_name = "OSC3 Oct"
			-- shortest_ui_name = "Oct3"
			-- ui_selector_text = "32'"
			-- ui_selector_text = "16'"
			-- ui_selector_text = "8'"
			-- ui_selector_text = "4'"
			-- ui_selector_text = "2'"
			-- ui_selector_text = "1'"
			-- default = 2
			-- au_ui_type = "slider"
		},
		-- OSC 3 Wave
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/OSC3_Column/Wave",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc3_wave",
			-- ui_name = "Osc 3 Wave"
			-- short_ui_name = "OSC3 Wav"
			-- shortest_ui_name = "Wav3"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 13
			-- au_ui_type = "knob"
		},
		-- 3-1 FM
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Switches_Row/3_1_FM",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/three_one_fm",
			-- ui_name = "Osc 3 - Osc 1 FM"
			-- short_ui_name = "FM 3-1"
			-- shortest_ui_name = "FM"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- midi_cc = 78
			-- au_ui_type = "button"
		},
		-- 3 KB Control
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Switches_Row/3_KB_Cont",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/three_kb_control",
			-- ui_name = "Osc 3 KB Control"
			-- short_ui_name = "KB Cont"
			-- shortest_ui_name = "KB 3"
			-- ui_selector_text = "On"
			-- ui_selector_text = "Off"
			-- au_ui_type = "button"
		},
		-- 3 Freq
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Switches_Row/3_Freq",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/three_frequency",
			-- ui_name = "Osc 3 Frequency Range"
			-- short_ui_name = "Range 3"
			-- shortest_ui_name = "Rang"
			-- ui_selector_text = "Hi"
			-- ui_selector_text = "Lo"
			-- au_ui_type = "button"
		},
		-- ui_group = "Mixer"
		-- External LED
		jbox.sequence_meter{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/External_LED",
			},
			value="/custom_properties/external_led",
			-- ui_name = "External LED";
			-- min = 0
			-- max = 9
			-- decimals = 0
			-- rt_owner = true
		},
		-- Oscillator 1
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC1",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc1_mix",
			-- ui_name = "Osc 1 Volume"
			-- short_ui_name = "OSC1 Amt"
			-- shortest_ui_name = "Amt1"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 0.75
			-- iir = 0.995
			-- midi_cc = 15
			-- au_ui_type = "knob"
		},
		-- Oscillator 1 On
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC1_On",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/osc1_on",
			-- ui_name = "Osc 1 On"
			-- short_ui_name = "OSC1"
			-- shortest_ui_name = "On1"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- default = 1
			-- crossfade = 10 ms
			-- midi_cc = 82
			-- au_ui_type = "button"
		},
		-- Oscillator 2
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC2",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc2_mix",
			-- ui_name = "Osc 2 Volume"
			-- short_ui_name = "OSC2 Amt"
			-- shortest_ui_name = "Amt2"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 0.75
			-- iir = 0.995
			-- midi_cc = 16
			-- au_ui_type = "knob"
		},
		-- Oscillator 2 On
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC2_On",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/osc2_on",
			-- ui_name = "Osc 2 On"
			-- short_ui_name = "OSC2"
			-- shortest_ui_name = "On2"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- crossfade = 10 ms
			-- midi_cc = 83
			-- au_ui_type = "button"
		},
		-- Oscillator 3
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC3",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/osc3_mix",
			-- ui_name = "Osc 3 Volume"
			-- short_ui_name = "OSC3 Amt"
			-- shortest_ui_name = "Amt3"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 0.75
			-- iir = 0.995
			-- midi_cc = 17
			-- au_ui_type = "knob"
		},
		-- Oscillator 3 On
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/OSC3_On",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/osc3_on",
			-- ui_name = "Osc 3 On"
			-- short_ui_name = "OSC3"
			-- shortest_ui_name = "On3"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- crossfade = 10 ms
			-- midi_cc = 84
			-- au_ui_type = "button"
		},
		-- Noise
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/Noise",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/noise_mix",
			-- ui_name = "Noise Volume"
			-- short_ui_name = "Noise Am"
			-- shortest_ui_name = "AmtN"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 0.75
			-- iir = 0.995
			-- midi_cc = 18
			-- au_ui_type = "knob"
		},
		-- Noise On
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Mixer_Column/Noise_On",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/noise_on",
			-- ui_name = "Noise On"
			-- short_ui_name = "Noise"
			-- shortest_ui_name = "OnN"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- crossfade = 10 ms
			-- midi_cc = 85
			-- au_ui_type = "button"
		},
	    -- ui_group = "Filters"
		-- Cutoff
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filters_Column/Cutoff",
				boundaries={left=-17, right=17, bottom=-21, top=17},
				hit_boundaries={left=-15, right=15, bottom=-15, top=15},
			},
			value="/custom_properties/cutoff",
			-- ui_name = "Cutoff"
			-- short_ui_name = "Cutoff"
			-- shortest_ui_name = "Peak"
			-- default = 0.75
			-- data_to_gui = 20*math.pow(2, 9.2288186904958808771943778029266*data_value)
			-- gui_to_data = math.log10(gui_value/20)/math.log10(2)/9.2288186904958808771943778029266
			-- units = "Hz"
			-- iir = 0.995
			-- midi_cc = 19
			-- au_ui_type = "knob"
			-- decimals = 0
		},
		-- Spacing
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filters_Column/Spacing",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/spacing",
			-- ui_name = "Spacing"
			-- short_ui_name = "Spacing"
			-- shortest_ui_name = "Spac"
			-- min = -3
			-- max = 3
			-- decimals = 1
			-- midi_cc = 20
			-- default = 0.5
			-- iir = 0.995
			-- au_ui_type = "knob"
		},
		-- Resonance
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filters_Column/Resonance",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/resonance",
			-- ui_name = "Resonance"
			-- short_ui_name = "Resonanc"
			-- shortest_ui_name = "Reso"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- midi_cc = 21
			-- au_ui_type = "slider"
		},
		-- KB Amount
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filters_Column/KB_Cont_Amount",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/kb_cont_amount",
			-- ui_name = "Keyboard Control Amount"
			-- short_ui_name = "KBConAmt"
			-- shortest_ui_name = "KBAm"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 1.0
			-- iir = 0.995
			-- midi_cc = 22
			-- au_ui_type = "slider"
		},
		-- Mode
	    jbox.sequence_fader{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filters_Column/Mode",
				boundaries={left=-6, right=6, bottom=-12, top=12},
			},
			value = "/custom_properties/mode",
			-- ui_name = "Mode"
			-- short_ui_name = "Mode"
			-- shortest_ui_name = "Mode"
			-- ui_selector_text = "Dual LP"
			-- ui_selector_text = "HP/LP"
			-- midi_cc = 86
			-- crossfade = 20 ms
			-- au_ui_type = "popup"
		},
		-- ui_group = "Filter Envelope"
		-- Attack
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filter_Envelope_Column/Attack",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/filter_attack",
			-- ui_name = "Filter Attack"
			-- short_ui_name = "Filt A"
			-- shortest_ui_name = "FilA"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 23
			-- au_ui_type = "knob"
		},
		-- Decay
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filter_Envelope_Column/Decay",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/filter_decay",
			-- ui_name = "Filter Decay"
			-- short_ui_name = "Filt D"
			-- shortest_ui_name = "FilD"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 24
			-- au_ui_type = "knob"
		},
		-- Sustain
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filter_Envelope_Column/Sustain",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/filter_sustain",
			-- ui_name = "Filter Sustain"
			-- short_ui_name = "Filt S"
			-- shortest_ui_name = "FilS"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- default = 1.0
			-- midi_cc = 25
			-- au_ui_type = "knob"
		},
		-- Release
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filter_Envelope_Column/Release",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/filter_release",
			-- ui_name = "Filter Release"
			-- short_ui_name = "Filt R"
			-- shortest_ui_name = "FilR"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 26
			-- au_ui_type = "knob"
		},
		-- Amount to Filter
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Filter_Envelope_Column/Amount_To_Filter",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/filter_amount",
			-- ui_name = "Amount to Filter"
			-- short_ui_name = "Filt Amt"
			-- shortest_ui_name = "Amt"
			-- min = -5
			-- max = 5
			-- decimals = 1
			-- default = 0.5
			-- iir = 0.995
			-- midi_cc = 27
			-- au_ui_type = "knob"
		},
		-- ui_group = "Volume Envelope"
		-- Attack
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Volume_Envelope_Column/Attack",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/volume_attack",
			-- ui_name = "Volume Attack"
			-- short_ui_name = "Vol A"
			-- shortest_ui_name = "VolA"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 28
			-- au_ui_type = "knob"
		},
		-- Decay
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Volume_Envelope_Column/Decay",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/volume_decay",
			-- ui_name = "Volume Decay"
			-- short_ui_name = "Vol D"
			-- shortest_ui_name = "VolD"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 29
			-- au_ui_type = "knob"
		},
		-- Sustain
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Volume_Envelope_Column/Sustain",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/volume_sustain",
			-- ui_name = "Volume Sustain"
			-- short_ui_name = "Vol S"
			-- shortest_ui_name = "VolS"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- iir = 0.995
			-- default = 1.0
			-- midi_cc = 30
			-- au_ui_type = "knob"
		},
		-- Release
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Volume_Envelope_Column/Release",
				boundaries={left=-14, right=14, bottom=-18, top=14},
				hit_boundaries={left=-12, right=12, bottom=-12, top=12},
			},
			value="/custom_properties/volume_release",
			-- ui_name = "Volume Release"
			-- short_ui_name = "Vol R"
			-- shortest_ui_name = "VolR"
			-- data_to_gui = math.pow(10, -3.0 + 4.0*data_value)
			-- gui_to_data = 0.25*(math.log10(gui_value) + 3.0)
			-- decimals = 3
			-- units = "s"
			-- iir = 0.995
			-- midi_cc = 31
			-- au_ui_type = "knob"
		},
		-- Master Volume
		jbox.analog_knob{
			graphics={
				main_node="/root/synthesizer/Main_Panel/Volume_Envelope_Column/Master_Volume",
				boundaries={left=-17, right=17, bottom=-21, top=17},
				hit_boundaries={left=-15, right=15, bottom=-15, top=15},
			},
			value="/custom_properties/master_volume",
			-- ui_name = "Master Volume"
			-- short_ui_name = "Volume"
			-- shortest_ui_name = "Vol"
			-- min = 0
			-- max = 10
			-- decimals = 1
			-- default = 0.75
			-- iir = 0.995
			-- midi_cc = 7
			-- au_ui_type = "knob"
		},
		-- Programmer
		-- ui_group = "Filter PGM"
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_C/0/0",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/lp_poles",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "Low Pass Poles"
			-- short_ui_name = "LP Poles"
			-- shortest_ui_name = "LPP"
			-- default = 3
			-- ui_selector_text = "1"
			-- ui_selector_text = "2"
			-- ui_selector_text = "3"
			-- ui_selector_text = "4"
			-- crossfade = 20 ms
			-- au_ui_type = "popup"
		},
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_C/1/1",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/hp_poles",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "High Pass Poles"
			-- short_ui_name = "HP Poles"
			-- shortest_ui_name = "HPP"
			-- ui_selector_text = "1"
			-- ui_selector_text = "2"
			-- ui_selector_text = "3"
			-- ui_selector_text = "4"
			-- crossfade = 20 ms
			-- au_ui_type = "popup"
		},
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_C/2/2",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/filter_circuit",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "Filter Circuit"
			-- short_ui_name = "Filter C"
			-- shortest_ui_name = "FC"
			-- ui_selector_text = "Linear"
			-- ui_selector_text = "Nonlinear"
			-- ui_selector_text = "Bypass"
			-- ui_selector_text = "Drive I"
			-- ui_selector_text = "Drive II"
			-- ui_selector_text = "Drive III"
			-- default = 1
			-- crossfade = 20 ms
			-- au_ui_type = "popup"
		},
		-- ui_group = "Global PGM"
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_D/0/0",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/noise_circuit",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "Noise Circuit"
			-- short_ui_name = "Noise C"
			-- shortest_ui_name = "NC"
			-- ui_selector_text = "Classic"
			-- ui_selector_text = "White"
			-- ui_selector_text = "Pink"
			-- au_ui_type = "popup"
		},
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_D/1/1",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/gate",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "Gate Source"
			-- short_ui_name = "Gate Src"
			-- shortest_ui_name = "GSrc"
			-- ui_selector_text = "Legato"
			-- ui_selector_text = "On"
			-- ui_selector_text = "Retrigger"
			-- au_ui_type = "popup"
		},
		jbox.popup_button{
			graphics={
				main_node="/root/programmer/LCD/LCD/LCD/Group_D/2/2",
				boundaries={left=-14, right=16, bottom=-4, top=3},
			},
			value = "/custom_properties/kb_mode",
			text_style = "Small LCD font",
			text_color = { 0, 0, 0, 255},
			horizontal_justification = "left",
			-- ui_name = "Keyboard Mode"
			-- short_ui_name = "KB Mode"
			-- shortest_ui_name = "KBMd"
			-- ui_selector_text = "Last"
			-- ui_selector_text = "Lowest"
			-- ui_selector_text = "Highest"
			-- ui_selector_text = "Single"
			-- au_ui_type = "popup"
		},
	    jbox.toggle_button{
			graphics={
				main_node="/root/programmer/OSC2_Sensitivity/OSC2_Sensitivity"
			},
			value = "/custom_properties/osc2_freq_sensitivity",
			-- ui_name = "Osc 2 Frequency Fine Mode"
			-- short_ui_name = "OSC2 /10"
			-- shortest_ui_name = "2/10"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- midi_cc = 58
			-- au_ui_type = "button"
		},
	    jbox.toggle_button{
			graphics={
				main_node="/root/programmer/OSC3_Sensitivity/OSC3_Sensitivity"
			},
			value = "/custom_properties/osc3_freq_sensitivity",
			-- ui_name = "Osc 3 Frequency Fine Mode"
			-- short_ui_name = "OSC3 /10"
			-- shortest_ui_name = "3/10"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- midi_cc = 59
			-- au_ui_type = "button"
		},
	    jbox.toggle_button{
			graphics={
				main_node="/root/programmer/OSC2_Semitones/OSC2_Semitones"
			},
			value = "/custom_properties/osc2_freq_semitones",
			-- ui_name = "Osc 2 Frequency Semi Mode"
			-- short_ui_name = "OSC2 Sem"
			-- shortest_ui_name = "2Sem"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- au_ui_type = "button"
		},
	    jbox.toggle_button{
			graphics={
				main_node="/root/programmer/OSC3_Semitones/OSC3_Semitones"
			},
			value = "/custom_properties/osc3_freq_semitones",
			-- ui_name = "Osc 3 Frequency Semi Mode"
			-- short_ui_name = "OSC3 Sem"
			-- shortest_ui_name = "3Sem"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- au_ui_type = "button"
		},
		jbox.toggle_button{
			graphics={
				main_node="/root/programmer/Glide/Glide"
			},
			value = "/custom_properties/glide_on",
			-- ui_name = "Glide"
			-- short_ui_name = "Gld On"
			-- shortest_ui_name = "Gld"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- default = true
			-- midi_cc = 61
			-- au_ui_type = "none"
			-- au_read_write = true
		},
	    jbox.toggle_button{
			graphics={
				main_node="/root/programmer/Release/Release"
			},
			value = "/custom_properties/release_on",
			-- ui_name = "Release"
			-- short_ui_name = "Rel On"
			-- shortest_ui_name = "Rel"
			-- ui_selector_text = "Off"
			-- ui_selector_text = "On"
			-- default = true
			-- midi_cc = 60
			-- au_ui_type = "none"
			-- au_read_write = true
		},
	},
}

back = jbox.panel{
	graphics={ main_node="/root/Panel" },
	widgets = {
		-- Device Name
		jbox.device_name{
			graphics={
				main_node="/root/Device_Name",
			},
		},
		-- Audio Inputs
		-- External Audio In
		jbox.audio_input_socket{
			graphics={
				main_node="/root/Audio_In_Sockets/Audio_In_External",
			},
			socket = "/audio_inputs/audio_in_external",
			-- ui_name = "Audio Input External"
		},
		-- Audio Outputs
		-- Left Audio Out
		jbox.audio_output_socket{
			graphics={
				main_node="/root/Audio_Out_Sockets/Audio_Out_Left",
			},
			socket = "/audio_outputs/audio_out_left",
			-- ui_name = "Audio Output Left"
		},
		-- Right Audio Out
		jbox.audio_output_socket{
			graphics={
				main_node="/root/Audio_Out_Sockets/Audio_Out_Right",
			},
			socket = "/audio_outputs/audio_out_right",
			-- ui_name = "Audio Output Right"
		},
		-- CV Inputs
		-- Performance
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_Gate",
			},
			socket = "/cv_inputs/cv_in_gate",
			-- ui_name = "CV Input Gate"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_Note",
			},
			socket = "/cv_inputs/cv_in_note",
			-- ui_name = "CV Input Note"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_Pitch",
			},
			socket = "/cv_inputs/cv_in_pitch",
			-- ui_name = "CV Input Pitch"
			-- value = "/custom_properties/pitch_bend"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_MW",
			},
			socket = "/cv_inputs/cv_in_mw",
			-- ui_name = "CV Input MW"
			-- value = "/custom_properties/mod_wheel"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_Pressure",
			},
			socket = "/cv_inputs/cv_in_pressure",
			-- ui_name = "CV Input Pressure"
			-- value = "/custom_properties/pressure"
		},
		-- Modulation
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Modulation/CV_In_Mod1",
			},
			socket = "/cv_inputs/cv_in_mod1",
			-- ui_name = "CV Input Mod 1"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Modulation/CV_In_Mod1_Trim",
			},
			socket = "/cv_inputs/cv_in_mod1",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Modulation/CV_In_Mod2",
			},
			socket = "/cv_inputs/cv_in_mod2",
			-- ui_name = "CV Input Mod 2"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Modulation/CV_In_Mod2_Trim",
			},
			socket = "/cv_inputs/cv_in_mod2",
		},
		-- Filters
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Filters/CV_In_Cutoff",
			},
			socket = "/cv_inputs/cv_in_cutoff",
			-- ui_name = "CV Input Cutoff"
			-- value = "/custom_properties/cutoff"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Filters/CV_In_Cutoff_Trim",
			},
			socket = "/cv_inputs/cv_in_cutoff",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Filters/CV_In_Resonance",
			},
			socket = "/cv_inputs/cv_in_resonance",
			-- ui_name = "CV Input Resonance"
			-- value = "/custom_properties/resonance"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Filters/CV_In_Resonance_Trim",
			},
			socket = "/cv_inputs/cv_in_resonance",
		},
		-- LFO
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_Rate",
			},
			socket = "/cv_inputs/cv_in_lfo_rate",
			-- ui_name = "CV Input LFO Rate"
			-- value = "/custom_properties/lfo_rate_normal"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_Rate_Trim",
			},
			socket = "/cv_inputs/cv_in_lfo_rate",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_Sync",
			},
			socket = "/cv_inputs/cv_in_lfo_sync",
			-- ui_name = "CV Input LFO Sync"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_S_H_Src",
			},
			socket = "/cv_inputs/cv_in_lfo_s_h_src",
			-- ui_name = "CV Input LFO S+H Source"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_S_H_Src_Trim",
			},
			socket = "/cv_inputs/cv_in_lfo_s_h_src",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_LFO/CV_In_S_H_Trig",
			},
			socket = "/cv_inputs/cv_in_lfo_s_h_trig",
			-- ui_name = "CV Input LFO S+H Trigger"
		},
		-- OSC Wave
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC1_Wave",
			},
			socket = "/cv_inputs/cv_in_osc1_wave",
			-- ui_name = "CV Input OSC 1 Wave"
			-- value = "/custom_properties/osc1_wave"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC1_Wave_Trim",
			},
			socket = "/cv_inputs/cv_in_osc1_wave",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC2_Wave",
			},
			socket = "/cv_inputs/cv_in_osc2_wave",
			-- ui_name = "CV Input OSC 2 Wave"
			-- value = "/custom_properties/osc2_wave"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC2_Wave_Trim",
			},
			socket = "/cv_inputs/cv_in_osc2_wave",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC3_Wave",
			},
			socket = "/cv_inputs/cv_in_osc3_wave",
			-- ui_name = "CV Input OSC 3 Wave"
			-- value = "/custom_properties/osc3_wave"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_OSC_Wave/CV_In_OSC3_Wave_Trim",
			},
			socket = "/cv_inputs/cv_in_osc3_wave",
		},
		-- Envelopes
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Rel_On",
			},
			socket = "/cv_inputs/cv_in_rel_on",
			-- ui_name = "CV Input Release On"
			-- value = "/custom_properties/release_on"
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Rate",
			},
			socket = "/cv_inputs/cv_in_env_rate",
			-- ui_name = "CV Input Envelope Rate"
			-- value = "/custom_properties/filter_attack"
			-- value = "/custom_properties/filter_decay"
			-- value = "/custom_properties/filter_release"
			-- value = "/custom_properties/volume_attack"
			-- value = "/custom_properties/volume_decay"
			-- value = "/custom_properties/volume_release"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Rate_Trim",
			},
			socket = "/cv_inputs/cv_in_env_rate",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Pan",
			},
			socket = "/cv_inputs/cv_in_pan",
			-- ui_name = "CV Input Pan"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Pan_Trim",
			},
			socket = "/cv_inputs/cv_in_pan",
		},
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Vol",
			},
			socket = "/cv_inputs/cv_in_vol",
			-- ui_name = "CV Input Master Volume"
			-- value = "/custom_properties/master_volume"
		},
		jbox.cv_trim_knob{
			graphics={
				main_node="/root/CV_In_Sockets_Envelopes/CV_In_Vol_Trim",
			},
			socket = "/cv_inputs/cv_in_vol",
		},
		-- CV Outputs
		-- Performance
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_Gate",
			},
			socket = "/cv_outputs/cv_out_gate",
			-- ui_name = "CV Output Gate"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_Note",
			},
			socket = "/cv_outputs/cv_out_note",
			-- ui_name = "CV Output Note"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_Pitch",
			},
			socket = "/cv_outputs/cv_out_pitch",
			-- ui_name = "CV Output Pitch"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_MW",
			},
			socket = "/cv_outputs/cv_out_mw",
			-- ui_name = "CV Output MW"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_Pressure",
			},
			socket = "/cv_outputs/cv_out_pressure",
			-- ui_name = "CV Output Pressure"
		},
		-- Modulation
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Modulation/CV_Out_MW_Bus",
			},
			socket = "/cv_outputs/cv_out_mw_bus",
			-- ui_name = "CV Output MW Bus"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Modulation/CV_Out_On_Bus",
			},
			socket = "/cv_outputs/cv_out_on_bus",
			-- ui_name = "CV Output On Bus"
		},
		-- LFO
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_LFO/CV_Out_Tri",
			},
			socket = "/cv_outputs/cv_out_tri",
			-- ui_name = "CV Output Tri"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_LFO/CV_Out_Square",
			},
			socket = "/cv_outputs/cv_out_square",
			-- ui_name = "CV Output Square"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_LFO/CV_Out_S_H_Step",
			},
			socket = "/cv_outputs/cv_out_s_h",
			-- ui_name = "CV Output S+H"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_LFO/CV_Out_S_H_Smooth",
			},
			socket = "/cv_outputs/cv_out_s_h_filt",
			-- ui_name = "CV Output S+H Filtered"
		},
		-- Envelopes
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Envelopes/CV_Out_Filt_Env",
			},
			socket = "/cv_outputs/cv_out_filt_env",
			-- ui_name = "CV Output Filter Envelope"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Envelopes/CV_Out_Vol_Env",
			},
			socket = "/cv_outputs/cv_out_vol_env",
			-- ui_name = "CV Output Volume Envelope"
		},
		-- Sustain
		jbox.cv_input_socket{
			graphics={
				main_node="/root/CV_In_Sockets_Performance/CV_In_Sustain",
			},
			socket = "/cv_inputs/cv_in_sustain",
			-- ui_name = "CV Input Sustain"
			-- value = "/custom_properties/sustain"
		},
		jbox.cv_output_socket{
			graphics={
				main_node="/root/CV_Out_Sockets_Performance/CV_Out_Sustain",
			},
			socket = "/cv_outputs/cv_out_sustain",
			-- ui_name = "CV Output Sustain"
		},
		-- Tuning
		jbox.analog_knob{
			graphics={
				main_node="/root/KB_Stretch/OSC1_Stretch",
			},
			value="/custom_properties/osc1_stretch",
			-- ui_name = "Osc 1 Stretch"
			-- min = 0.98
			-- max = 1.02
			-- decimals = 4
			-- default = 0.5
			-- units = "semitones"
			-- midi_cc = none
			-- au_ui_type = "none"
		},
		jbox.analog_knob{
			graphics={
				main_node="/root/KB_Stretch/OSC2_Stretch",
			},
			value="/custom_properties/osc2_stretch",
			-- ui_name = "Osc 2 Stretch"
			-- min = 0.98
			-- max = 1.02
			-- decimals = 4
			-- default = 0.5
			-- units = "semitones"
			-- midi_cc = none
			-- au_ui_type = "none"
		},
		jbox.analog_knob{
			graphics={
				main_node="/root/KB_Stretch/OSC3_Stretch",
			},
			value="/custom_properties/osc3_stretch",
			-- ui_name = "Osc 3 Stretch"
			-- min = 0.98
			-- max = 1.02
			-- decimals = 4
			-- default = 0.5
			-- units = "semitones"
			-- midi_cc = none
			-- au_ui_type = "none"
		},
		jbox.analog_knob{
			graphics={
				main_node="/root/Drift/Drift_Amount",
			},
			value="/custom_properties/drift_amount",
			-- ui_name = "Drift Amount"
			-- min = 0
			-- max = 127
			-- default = 64
			-- midi_cc = none
			-- au_ui_type = "knob"
			-- decimals = 0
		},
	    jbox.sequence_fader{
			graphics={
				main_node="/root/Switches/Envelope_Switch",
				boundaries={left=-5, right=5, bottom=-7, top=7},
			},
			value = "/custom_properties/env_mod",
			-- ui_name = "Envelope Mod"
			-- default = 1
			-- ui_selector_text = "Classic"
			-- ui_selector_text = "Click Free"
			-- midi_cc = none
			-- crossfade = 20 ms
			-- au_ui_type = "none"
		},
		-- Placeholder
		jbox.placeholder{
			graphics={
				main_node="/root/Placeholder",
			},
		},
	}
}

folded_front = jbox.panel{
	graphics={ main_node="/root/Panel" },
	widgets = {
		-- Device Name
		jbox.device_name{
			graphics={
				main_node="/root/Device_Name",
			},
		},
		-- Patch Browser
		jbox.patch_browse_group{
			graphics={
				main_node="/root/Patch_Browser/Patch_Browser_Group",
			},
		},
		jbox.patch_name{
			graphics={
				main_node="/root/Patch_Browser/Patch_Display",
				--boundaries={left=-65, right=65, bottom=-3, top=3}
			},
			text_style = "Bold LCD font",
			fg_color = {0,0,0},
			loader_alt_color = {0,0,0},
			center = true,
		},
		-- Gate LED
		jbox.sequence_meter{
			graphics={
				main_node="/root/Gate_LED",
			},
			value="/custom_properties/gate_led",
		},
	}
}

folded_back = jbox.panel{
	graphics={ main_node="/root/Panel" },
	widgets = {
		-- Device Name
		jbox.device_name{
			graphics={
				main_node="/root/Device_Name",
			},
		},
	},
	cable_origin = { main_node="/root/Cable_Origin" }
}


































































