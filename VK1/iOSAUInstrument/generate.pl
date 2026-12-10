# Copyright 2016 Blamsoft, Inc.

use strict;
use warnings;
use Cwd;
use constant true => 1;
use constant false => 0;

my $hdgui_lua = "./hdgui.lua";
my $au_mm = "./VikingFramework/VikingAU.mm";
my $dspkernel_hpp = "./VikingFramework/VikingDSPKernel.hpp";
my $viewcontroller_swift = "./VikingFramework/VikingViewController.swift";

my $dir = cwd();
$dir =~ /Blamsoft\/(\w*)\/AudioUnit/;
my $directory_name = $1;

my $errors = 0;
sub error {
	print "Error: $_[0]";
	$errors++;
}

sub abort_check {
	if ($errors) {
		print "$errors errors found\n";
		exit 1;
	}
}

############################################### Parse hdgui
my @hdgui = ();

open (MYFILE, $hdgui_lua);
while (<MYFILE>) {
	chomp;
	push @hdgui, $_;
}
close MYFILE;

my $scope = 0;

my $cur_type = "";
my $cur_c_type = "";
my $cur_value_switch = "";
my $cur_property = "";
my $cur_ui_group = "";
my $cur_audio_input = "";
my $cur_audio_output = "";
my $cur_cv_input = "";
my $cur_cv_output = "";
my %properties = ();
my %value_switches = ();
my %ui_groups = ();
my %audio_inputs = ();
my %audio_outputs = ();
my %cv_inputs = ();
my %cv_outputs = ();
my @property_keys = ();
my @ui_group_keys = ();
my @audio_input_keys = ();
my @audio_output_keys = ();
my @cv_input_keys = ();
my @cv_output_keys = ();
my $lcd = false;
my %specified_ccs = ();

foreach my $line (@hdgui) {
	if ($scope eq 2) {
		if ($line =~ /jbox\.(\w*)/) {
			if ($1 eq "toggle_button") {
				$cur_type = "boolean";
				$cur_c_type = "bool";
			}
			elsif ($1 eq "momentary_button") {
				$cur_type = "boolean";
				$cur_c_type = "bool";
			}
			elsif ($1 eq "value_display") {
				$cur_type = "number";
				$cur_c_type = "int";
			}
			elsif ($1 eq "popup_button") {
				$cur_type = "number";
				$cur_c_type = "int";
			}
			elsif ($1 eq "step_button") {
				$cur_type = "number";
				$cur_c_type = "int";
			}
			elsif ($1 eq "analog_knob" 
			    or $1 eq "zero_snap_knob") {
				$cur_type = "number";
				$cur_c_type = "float";
			}
			elsif ($1 eq "float") {
				$cur_type = "number";
				$cur_c_type = "float";
			}
			elsif ($1 eq "pitch_wheel") {
				$cur_type = "number";
				$cur_c_type = "float";
			}
			elsif ($1 eq "sequence_fader") {
				$cur_type = "number";
				$cur_c_type = "int";
			}
			elsif ($1 eq "sequence_meter") {
				$cur_type = "number";
				$cur_c_type = "int";
			}
			elsif ($1 eq "device_name"
			    || $1 eq "patch_browse_group"
			    || $1 eq "patch_name"
				|| $1 eq "audio_input_socket"
				|| $1 eq "audio_output_socket"
				|| $1 eq "cv_input_socket"
				|| $1 eq "cv_trim_knob"
				|| $1 eq "cv_output_socket"
				|| $1 eq "placeholder"
			    || $1 eq "up_down_button") {
				$cur_type = $1;
			}
			else {
				error("gui object $1 is not supported\n");
			}
		}
		if ($line =~ /ui_group\s*=\s*"([\w\s]*)"/) {
			$cur_ui_group = $1;
			push @ui_group_keys, $cur_ui_group;
			@{$ui_groups{$cur_ui_group}} = ();	
		}
		if ($line =~ /-- LCD/) {
			$lcd = true;
		}
	}
	else {
		if ($line =~ /value_switch\s*=\s*"\/custom_properties\/(\w*)"/) {
			$value_switches{$1} = true;
			$cur_value_switch = $1;
		}
		if ($line =~ /value\s*=\s*"\/custom_properties\/(\w*)"/ and $scope eq 3) {
			$cur_property = $1;
			if ($cur_type =~ /cv_input/) {
				push @{$cv_inputs{$cur_cv_input}{properties}}, $cur_property;
			}
			elsif (!$properties{$cur_property}) {
				push @property_keys, $cur_property;
				push @{$ui_groups{$cur_ui_group}}, $cur_property;
				$properties{$cur_property}{type} = $cur_type;
				$properties{$cur_property}{c_type} = $cur_c_type;
				$cur_type = "";
				$cur_c_type = "";
				@{$properties{$cur_property}{ui_selector}} = ();
			}
		}
		if ($line =~ /^\s*"\/custom_properties\/(\w*)"/ and $scope eq 4) {
			$cur_property = $1;
			if (!$properties{$cur_property}) {
				push @property_keys, $cur_property;
				push @{$ui_groups{$cur_ui_group}}, $cur_property;
				$properties{$cur_property}{type} = $cur_type;
				$properties{$cur_property}{c_type} = $cur_c_type;
				$properties{$cur_property}{value_switch} = $cur_value_switch;
				@{$properties{$cur_property}{ui_selector}} = ();
			}
		}
		if ($line =~ /socket\s*=\s*"\/audio_inputs\/(\w*)"/) {
			$cur_audio_input = $1;
			if (!$audio_inputs{$cur_audio_input}) {
				push @audio_input_keys, $cur_audio_input;
				$audio_inputs{$cur_audio_input}{type} = $cur_type;
			}
		}
		if ($line =~ /socket\s*=\s*"\/audio_outputs\/(\w*)"/) {
			$cur_audio_output = $1;
			if (!$audio_outputs{$cur_audio_output}) {
				push @audio_output_keys, $cur_audio_output;
				$audio_outputs{$cur_audio_output}{type} = $cur_type;
			}
		}
		if ($line =~ /socket\s*=\s*"\/cv_inputs\/(\w*)"/) {
			$cur_cv_input = $1;
			if (!$cv_inputs{$cur_cv_input}) {
				push @cv_input_keys, $cur_cv_input;
				$cv_inputs{$cur_cv_input}{type} = $cur_type;
			}
		}
		if ($line =~ /socket\s*=\s*"\/cv_outputs\/(\w*)"/) {
			$cur_cv_output = $1;
			if (!$cv_outputs{$cur_cv_output}) {
				push @cv_output_keys, $cur_cv_output;
				$cv_outputs{$cur_cv_output}{type} = $cur_type;
			}
		}
		if ($line =~ /-- ui_name\s*=\s*"([\w\s\/+-]*)"/) {
			if (length($1) > 64) {
				error("\"$1\" is longer than 64 characters\n");
			}
			my $ui_name = $1;
			if ($cur_type =~ /audio_input/) {
				$audio_inputs{$cur_audio_input}{ui_name} = $ui_name;
			}
			elsif ($cur_type =~ /audio_output/) {
				$audio_outputs{$cur_audio_output}{ui_name} = $ui_name;
			}
			elsif ($cur_type =~ /cv_input/) {
				$cv_inputs{$cur_cv_input}{ui_name} = $ui_name;
			}
			elsif ($cur_type =~ /cv_output/) {
				$cv_outputs{$cur_cv_output}{ui_name} = $ui_name;
			}
			else {
				$properties{$cur_property}{ui_name} = $ui_name;
			}
		}
		if ($line =~ /-- short_ui_name\s*=\s*"([\w\s\/+-]*)"/) {
			if (length($1) > 8) {
				error("\"$1\" is longer than 8 characters\n");
			}
			$properties{$cur_property}{short_ui_name} = $1;
		}
		if ($line =~ /-- shortest_ui_name\s*=\s*"([\w\s\/+-]*)"/) {
			if (length($1) > 4) {
				error("\"$1\" is longer than 4 characters\n");
			}
			$properties{$cur_property}{shortest_ui_name} = $1;
		}
		if ($line =~ /-- default\s*=\s*([\w.]*)/) {
			$properties{$cur_property}{default} = $1;
		}
		if ($line =~ /-- ui_selector_text\s*=\s*"([\w\s\-\/'.+:]*)"/) {
			push @{$properties{$cur_property}{ui_selector}}, $1;
			$properties{$cur_property}{c_type} = "int";
		}
		if ($line =~ /-- min\s*=\s*([.\w-]*)/) {
			$properties{$cur_property}{min} = $1;
		}
		if ($line =~ /-- max\s*=\s*([.\w-]*)/) {
			$properties{$cur_property}{max} = $1;
			if (!$properties{$cur_property}{data_to_gui}) {
                $properties{$cur_property}{c_type} = "int";
            }
		}
		if ($line =~ /-- decimals\s*=\s*([\w-]*)/) {
			if ($1 eq 0 and !$properties{$cur_property}{data_to_gui}) {
				$properties{$cur_property}{c_type} = "int";
			}
			else {
				$properties{$cur_property}{c_type} = "float";
			}
			$properties{$cur_property}{decimals} = $1;
		}
		if ($line =~ /-- data_to_gui\s*=\s*(.*)/) {
			$properties{$cur_property}{data_to_gui} = $1;
			$properties{$cur_property}{c_type} = "float";
		}
		if ($line =~ /-- gui_to_data\s*=\s*(.*)/) {
			$properties{$cur_property}{gui_to_data} = $1;
			$properties{$cur_property}{c_type} = "float";
		}
		if ($line =~ /-- units\s*=\s*"(\w*)"/) {
			$properties{$cur_property}{units} = $1;
		}
		if ($line =~ /-- ui_type\s*=\s*(\w*)/) {
			$properties{$cur_property}{ui_type} = $1;
		}
		if ($line =~ /-- crossfade\s*=\s*([0-9.]*)\s*ms/) {
			$properties{$cur_property}{crossfade} = 1000/$1;
		}
		if ($line =~ /-- iir\s*=\s*([0-9.]*)/) {
			$properties{$cur_property}{iir} = $1;
		}
		if ($line =~ /-- rt_owner\s*=\s*true/) {
			$properties{$cur_property}{rt_owner} = true;
		}
		if ($line =~ /-- performance\s*=\s*(\w*)/) {
			$properties{$cur_property}{type} = "performance_$1";
			$properties{$cur_property}{performance} = true;
		}
		if ($line =~ /-- midi_cc\s*=\s*(\d*)/) {
			$properties{$cur_property}{midi_cc} = $1;
			$specified_ccs{$1} = true;
		}
		if ($line =~ /-- midi_cc\s*=\s*none/i) {
			$properties{$cur_property}{midi_cc} = "none";
		}
		if ($line =~ /-- au_ui_type\s*=\s*"([\w\s\/+-]*)"/) {
			$properties{$cur_property}{au_ui_type} = $1;
		}
		if ($line =~ /-- au_read_write\s*=\s*true/) {
			$properties{$cur_property}{au_read_write} = true;
		}
	}
	my @characters = split(//, $line);
	foreach my $char (@characters) {
		if ($char eq "{") {
			$scope++;
		}
		elsif ($char eq "}") {
			$scope--;
		}  
	}
}

print "Generating...\n";

my $space4 = "    ";
my $space8 = "        ";
my $space12 = "            ";
my $space16 = "                ";

############################################### AU Objective C

open (MYFILE, $au_mm);
my $header_done = false;
my $generated_section = false;
my @au_mm_header = ();
my @au_mm_footer = ();
foreach my $line (<MYFILE>) {
	if ($line =~ /%END_GENERATE%/) {
		$generated_section = false;
	}
	if (!$header_done) {
		push @au_mm_header, $line;
	}
	elsif (!$generated_section) {
		push @au_mm_footer, $line;
	}
	if ($line =~ /%GENERATE%/) {
		$header_done = true;
		$generated_section = true;
	}
}
close MYFILE;

my @au_mm_generated = ();

push @au_mm_generated, $space4."// Create AUParameters";

foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @au_mm_generated, $space4."AUParameter *$cur_property\_param = [AUParameterTree createParameterWithIdentifier:@\"$cur_property\"";
	push @au_mm_generated, $space8.'name:@"'.$properties{$cur_property}{ui_name}.'"';
	push @au_mm_generated, $space8."address:VikingDSPKernel::$cur_property\_address";
	if ($properties{$cur_property}{max}) {
		push @au_mm_generated, $space8.'min:'.$properties{$cur_property}{min};
		push @au_mm_generated, $space8.'max:'.$properties{$cur_property}{max};
	}
	elsif ($properties{$cur_property}{data_to_gui}) {
		my $data_to_gui = $properties{$cur_property}{data_to_gui};
		$data_to_gui =~ s/math\.//;
		my $data_to_gui_min = $data_to_gui;
		$data_to_gui_min =~ s/data_value/0.0/;
		my $data_to_gui_max = $data_to_gui;
		$data_to_gui_max =~ s/data_value/1.0/;
		push @au_mm_generated, $space4.'    min:'.$data_to_gui_min;
		push @au_mm_generated, $space4.'    max:'.$data_to_gui_max;
	}
	elsif ($properties{$cur_property}{type} eq "boolean") { 
		push @au_mm_generated, $space8.'min:0';
		push @au_mm_generated, $space8.'max:1'
	}
	else {
		my $steps = @{$properties{$cur_property}{ui_selector}};
		push @au_mm_generated, $space8.'min:0';
		push @au_mm_generated, $space8.'max:'.($steps-1);
	}
	if ($properties{$cur_property}{units} and $properties{$cur_property}{units} eq "Hz") {
        push @au_mm_generated, $space8.'unit:kAudioUnitParameterUnit_Hertz';
    }
	elsif (@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{c_type} eq "int") {
		push @au_mm_generated, $space8.'unit:kAudioUnitParameterUnit_Indexed';
	}
	else {
		push @au_mm_generated, $space8.'unit:kAudioUnitParameterUnit_Generic';
	}
	if ($properties{$cur_property}{units}) {
        push @au_mm_generated, $space8.'unitName:@"'.$properties{$cur_property}{units}.'"';
    }
	else {
        push @au_mm_generated, $space8.'unitName:nil';
    }
	my $extra_flags = "";
	if (true) {
		$extra_flags = " | kAudioUnitParameterFlag_IsReadable | kAudioUnitParameterFlag_IsWritable";
	}
	if ($properties{$cur_property}{data_to_gui} and $properties{$cur_property}{data_to_gui} =~ /pow/) {
        push @au_mm_generated, $space8."flags:kAudioUnitParameterFlag_DisplayLogarithmic$extra_flags";
    }
	else {
		push @au_mm_generated, $space8."flags:0$extra_flags";
	}
	if (@{$properties{$cur_property}{ui_selector}}) {
		push @au_mm_generated, $space8.'valueStrings:@[';
        foreach my $selector_text (@{$properties{$cur_property}{ui_selector}}) {
			push @au_mm_generated, $space12.'@"'.$selector_text.'",';
		}
		push @au_mm_generated, $space8.']';
    }
	else {
		push @au_mm_generated, $space8.'valueStrings:nil';
	}
    push @au_mm_generated, $space8.'dependentParameters:nil];';
}
push @au_mm_generated, "";

push @au_mm_generated, $space4."// Initialize the parameter values";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{data_to_gui}) {
		my $data_to_gui = $properties{$cur_property}{data_to_gui};
		$data_to_gui =~ s/math\.//;
		my $default = $properties{$cur_property}{default};
		if ($default) {
            $data_to_gui =~ s/data_value/$default/;
        }
        else {
			$data_to_gui =~ s/data_value/0.0/;
		}
		push @au_mm_generated, $space4."$cur_property\_param.value= $data_to_gui;";
	}
	elsif ($properties{$cur_property}{default}) {
		if ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
            push @au_mm_generated, $space4."$cur_property\_param.value = $properties{$cur_property}{min} + $properties{$cur_property}{default};";
        }
		elsif ($properties{$cur_property}{max}) {
            push @au_mm_generated, $space4."$cur_property\_param.value = $properties{$cur_property}{min} + $properties{$cur_property}{default}*($properties{$cur_property}{max} - $properties{$cur_property}{min});";
        }
		else {
			push @au_mm_generated, $space4."$cur_property\_param.value = $properties{$cur_property}{default};";
		}
	}
	else {
		push @au_mm_generated, $space4."$cur_property\_param.value= 0;";
	}
}
push @au_mm_generated, "";

push @au_mm_generated, $space4."// Set parameters";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @au_mm_generated, $space4."_kernel.setParameter(VikingDSPKernel::$cur_property\_address, $cur_property\_param.value);";
}
push @au_mm_generated, "";

push @au_mm_generated, $space4."// Create the parameter tree";
push @au_mm_generated, $space4.'_parameterTree = [AUParameterTree createTreeWithChildren:@[';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @au_mm_generated, $space8."$cur_property\_param,";
}
push @au_mm_generated, $space4.']];';
push @au_mm_generated, "";

push @au_mm_generated, $space4."// A function to provide string representations of parameter values";
push @au_mm_generated, $space4.'_parameterTree.implementorStringFromValueCallback = ^(AUParameter *param, const AUValue *__nullable valuePtr) {';
push @au_mm_generated, $space8.'AUValue value = valuePtr == nil ? param.value : *valuePtr;';
push @au_mm_generated, $space8.'switch (param.address) {';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @au_mm_generated, $space8."case VikingDSPKernel::$cur_property\_address:";
	if ($properties{$cur_property}{decimals}) {
		push @au_mm_generated, $space12."return [NSString stringWithFormat:@\"%.$properties{$cur_property}{decimals}f\", value];";
	}
	else {
		push @au_mm_generated, $space12."return [NSString stringWithFormat:@\"%.0f\", value];";
	}
}
push @au_mm_generated, $space8.'}';
push @au_mm_generated, $space8.'return [NSString stringWithFormat:@"%.0f", 0.0];';
push @au_mm_generated, $space4.'};';

open (MYFILE, ">$au_mm");
print MYFILE @au_mm_header;
foreach my $line (@au_mm_generated) {
	print MYFILE $line."\n";
}
print MYFILE @au_mm_footer;
close MYFILE;

############################################### DSP Kernel C++

open (MYFILE, $dspkernel_hpp);
$header_done = false;
$generated_section = false;
my @dspkernel_hpp_header = ();
my @dspkernel_hpp_footer = ();
foreach my $line (<MYFILE>) {
	if ($line =~ /%END_GENERATE%/) {
		$generated_section = false;
	}
	if (!$header_done) {
		push @dspkernel_hpp_header, $line;
	}
	elsif (!$generated_section) {
		push @dspkernel_hpp_footer, $line;
	}
	if ($line =~ /%GENERATE%/) {
		$header_done = true;
		$generated_section = true;
	}
}
close MYFILE;

my @dspkernel_hpp_generated = ();

# addresses
push @dspkernel_hpp_generated, $space4."enum {";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @dspkernel_hpp_generated, $space8."$cur_property\_address,";
}
push @dspkernel_hpp_generated, $space4."};";
push @dspkernel_hpp_generated, "";

# ParameterRampers and ints
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{c_type} eq "float" or $properties{$cur_property}{data_to_gui}) {
		push @dspkernel_hpp_generated, $space4."ParameterRamper $cur_property\_ramper = 0.0;";
	}
	else {
		push @dspkernel_hpp_generated, $space4."int $cur_property\_value;";
	}
	if ($properties{$cur_property}{data_to_gui}) {
		push @dspkernel_hpp_generated, $space4."float $cur_property\_value_prev;";
	}
}
push @dspkernel_hpp_generated, $space4.'';

# Constructor
push @dspkernel_hpp_generated, $space4."VikingDSPKernel() {";
push @dspkernel_hpp_generated, $space8.'properties = new data_t();';
push @dspkernel_hpp_generated, $space8.'properties_prev = new data_t();';
push @dspkernel_hpp_generated, $space8.'outputs = new outputs_t();';
push @dspkernel_hpp_generated, $space8.'outputs_prev = new outputs_t();';
push @dspkernel_hpp_generated, $space8.'state = new dsp_t(properties, outputs);';
push @dspkernel_hpp_generated, $space8.'state_prev = new dsp_t(properties_prev, outputs_prev);';
push @dspkernel_hpp_generated, $space8.'outputl = new float[4096];';
push @dspkernel_hpp_generated, $space8.'outputl_prev = new float[4096];';
push @dspkernel_hpp_generated, $space8.'outputr = new float[4096];';
push @dspkernel_hpp_generated, $space8.'outputr_prev = new float[4096];';
push @dspkernel_hpp_generated, $space8.'properties->pitch_bend_with_cv = 0.5f;';
push @dspkernel_hpp_generated, $space8.'properties_prev->pitch_bend_with_cv = 0.5f;';
push @dspkernel_hpp_generated, $space8.'cross_fader = 1.0f;';
push @dspkernel_hpp_generated, $space8.'';
push @dspkernel_hpp_generated, $space8.'// Initialization';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{data_to_gui}) {
		my $data_to_gui = $properties{$cur_property}{data_to_gui};
		$data_to_gui =~ s/math\.//;
		my $default = $properties{$cur_property}{default};
		if ($default) {
            $data_to_gui =~ s/data_value/$default/;
        }
        else {
			$data_to_gui =~ s/data_value/0.0/;
		}
		push @dspkernel_hpp_generated, $space8."$cur_property\_ramper = $data_to_gui;";
		if ($default) {
			push @dspkernel_hpp_generated, $space8."$cur_property\_value_prev = $default;";
		}
		else {
			push @dspkernel_hpp_generated, $space8."$cur_property\_value_prev = 0.0;";
		}
	}
	elsif ((@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{type} eq "boolean" or $properties{$cur_property}{c_type} eq "int")) {
		if ($properties{$cur_property}{default}) {
			push @dspkernel_hpp_generated, $space8."$cur_property\_value = $properties{$cur_property}{default};";
		}
		else {
			push @dspkernel_hpp_generated, $space8."$cur_property\_value = 0;";
		}
	}
	else {
		if ($properties{$cur_property}{default}) {
			push @dspkernel_hpp_generated, $space8."$cur_property\_ramper = $properties{$cur_property}{default};";
		}
		else {
			push @dspkernel_hpp_generated, $space8."$cur_property\_ramper = 0.0;";
		}
	}
}
push @dspkernel_hpp_generated, $space4.'}';
push @dspkernel_hpp_generated, $space4.'';

# Destructor
push @dspkernel_hpp_generated, $space4."~VikingDSPKernel() {";
push @dspkernel_hpp_generated, $space8.'delete properties;';
push @dspkernel_hpp_generated, $space8.'delete properties_prev;';
push @dspkernel_hpp_generated, $space8.'delete outputs;';
push @dspkernel_hpp_generated, $space8.'delete outputs_prev;';
push @dspkernel_hpp_generated, $space8.'delete state;';
push @dspkernel_hpp_generated, $space8.'delete state_prev;';
push @dspkernel_hpp_generated, $space8.'delete[] outputl;';
push @dspkernel_hpp_generated, $space8.'delete[] outputl_prev;';
push @dspkernel_hpp_generated, $space8.'delete[] outputr;';
push @dspkernel_hpp_generated, $space8.'delete[] outputr_prev;';
push @dspkernel_hpp_generated, $space4.'}';
push @dspkernel_hpp_generated, $space4.'';

# setParameter
push @dspkernel_hpp_generated, $space4."void setParameter(AUParameterAddress address, AUValue value) {";
push @dspkernel_hpp_generated, $space8.'switch (address) {';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @dspkernel_hpp_generated, $space12."case $cur_property\_address:";
	if (@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{type} eq "boolean" or $properties{$cur_property}{c_type} eq "int") {
		push @dspkernel_hpp_generated, $space16."$cur_property\_value = value;";
	}
	elsif ($properties{$cur_property}{data_to_gui} or $properties{$cur_property}{max}) {
		push @dspkernel_hpp_generated, $space16."$cur_property\_ramper.set(value);";
	}
	else {
		error("$cur_property not handled for setParameter");
	}
	push @dspkernel_hpp_generated, $space16."break;";
}
push @dspkernel_hpp_generated, $space8.'}';
push @dspkernel_hpp_generated, $space4.'}';
push @dspkernel_hpp_generated, $space4.'';

# getParameter
push @dspkernel_hpp_generated, $space4."AUValue getParameter(AUParameterAddress address) {";
push @dspkernel_hpp_generated, $space8.'switch (address) {';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @dspkernel_hpp_generated, $space12."case $cur_property\_address:";
	if (@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{type} eq "boolean" or $properties{$cur_property}{c_type} eq "int") {
		push @dspkernel_hpp_generated, $space16."return $cur_property\_value;";
	}
	elsif ($properties{$cur_property}{data_to_gui} or $properties{$cur_property}{max}) {
		push @dspkernel_hpp_generated, $space16."return $cur_property\_ramper.goal();";
	}
	else {
		error("$cur_property not handled for getParameter");
	}
}
push @dspkernel_hpp_generated, $space8.'}';
push @dspkernel_hpp_generated, $space8.'return 0.0;';
push @dspkernel_hpp_generated, $space4.'}';
push @dspkernel_hpp_generated, $space4.'';

# startRamp
push @dspkernel_hpp_generated, $space4."void startRamp(AUParameterAddress address, AUValue value, AUAudioFrameCount duration) override {";
push @dspkernel_hpp_generated, $space8.'switch (address) {';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @dspkernel_hpp_generated, $space12."case $cur_property\_address:";
	if (@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{type} eq "boolean" or $properties{$cur_property}{c_type} eq "int") {
		push @dspkernel_hpp_generated, $space16."$cur_property\_value = value;";
	}
	elsif ($properties{$cur_property}{data_to_gui} or $properties{$cur_property}{max}) {
		push @dspkernel_hpp_generated, $space16."$cur_property\_ramper.startRamp(value, duration);";
	}
	else {
		error("$cur_property not handled for getParameter");
	}
	push @dspkernel_hpp_generated, $space16."break;";
}
push @dspkernel_hpp_generated, $space8.'}';
push @dspkernel_hpp_generated, $space4.'}';
push @dspkernel_hpp_generated, $space4.'';

open (MYFILE, ">$dspkernel_hpp");
print MYFILE @dspkernel_hpp_header;
foreach my $line (@dspkernel_hpp_generated) {
	print MYFILE $line."\n";
}
print MYFILE @dspkernel_hpp_footer;
close MYFILE;

############################################### DSP Kernel Properties

open (MYFILE, $dspkernel_hpp);
$header_done = false;
$generated_section = false;
@dspkernel_hpp_header = ();
@dspkernel_hpp_footer = ();
foreach my $line (<MYFILE>) {
	if ($line =~ /%END_GENERATE_PROPERTY_UPDATES%/) {
		$generated_section = false;
	}
	if (!$header_done) {
		push @dspkernel_hpp_header, $line;
	}
	elsif (!$generated_section) {
		push @dspkernel_hpp_footer, $line;
	}
	if ($line =~ /%GENERATE_PROPERTY_UPDATES%/) {
		$header_done = true;
		$generated_section = true;
	}
}
close MYFILE;

@dspkernel_hpp_generated = ();

# Detect CV Modified Properties
my %cv_applied = ();
foreach my $cv_input (@cv_input_keys) {
	foreach my $cur_property (@{$cv_inputs{$cv_input}{properties}}) {
		$cv_applied{$cur_property} = true;
	}
}

foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	my $with_cv = "";
	if ($cv_applied{$cur_property}) {
        $with_cv = "_with_cv";
    }
    
	if (@{$properties{$cur_property}{ui_selector}} or $properties{$cur_property}{type} eq "boolean" or $properties{$cur_property}{c_type} eq "int") {
		if ($properties{$cur_property}{min}) {
			push @dspkernel_hpp_generated, $space12."properties->$cur_property$with_cv = $cur_property\_value - $properties{$cur_property}{min};";
			if (!@{$properties{$cur_property}{ui_selector}} and $properties{$cur_property}{type} ne "boolean") {
				push @dspkernel_hpp_generated, $space12."properties->$cur_property\_value = $cur_property\_value - $properties{$cur_property}{min};";
			}
        }
		else {
			push @dspkernel_hpp_generated, $space12."properties->$cur_property$with_cv = $cur_property\_value;";
			if (!@{$properties{$cur_property}{ui_selector}} and $properties{$cur_property}{type} ne "boolean") {
				push @dspkernel_hpp_generated, $space12."properties->$cur_property\_value = $cur_property\_value;";
			}
		}
	}
	elsif ($properties{$cur_property}{gui_to_data}) {
		my $gui_to_data = $properties{$cur_property}{gui_to_data};
		$gui_to_data =~ s/math\.//g;
		if ($properties{$cur_property}{iir}) {
			$gui_to_data =~ s/gui_value/$cur_property\_value/;
			push @dspkernel_hpp_generated, $space12."float $cur_property\_value = $cur_property\_ramper.getStep();";
			push @dspkernel_hpp_generated, $space12."if ($cur_property\_value != $cur_property\_value_prev) {";
			push @dspkernel_hpp_generated, $space12."    properties->$cur_property$with_cv = $gui_to_data ;";
			push @dspkernel_hpp_generated, $space12."    $cur_property\_value_prev = $cur_property\_value;";
			push @dspkernel_hpp_generated, $space12."}";
        }
        else {
			$gui_to_data =~ s/gui_value/properties->$cur_property\_value/;
			push @dspkernel_hpp_generated, $space12."properties->$cur_property\_value = $cur_property\_ramper.getStep();";
			push @dspkernel_hpp_generated, $space12."if (properties->$cur_property\_value != $cur_property\_value_prev) {";
			push @dspkernel_hpp_generated, $space12."    properties->$cur_property$with_cv = $gui_to_data ;";
			push @dspkernel_hpp_generated, $space12."    $cur_property\_value_prev = properties->$cur_property\_value;";
			push @dspkernel_hpp_generated, $space12."}";
		}
	}
	elsif ($properties{$cur_property}{max}) {
		if ($properties{$cur_property}{iir}) {
			push @dspkernel_hpp_generated, $space12."float $cur_property\_value = $cur_property\_ramper.getStep();";
			push @dspkernel_hpp_generated, $space12."properties->$cur_property$with_cv = ($cur_property\_value - $properties{$cur_property}{min})/($properties{$cur_property}{max} - $properties{$cur_property}{min});";
		}
		else {
			push @dspkernel_hpp_generated, $space12."properties->$cur_property\_value = $cur_property\_ramper.getStep();";
			push @dspkernel_hpp_generated, $space12."properties->$cur_property$with_cv = (properties->$cur_property\_value - $properties{$cur_property}{min})/($properties{$cur_property}{max} - $properties{$cur_property}{min});";
		}
	}
	else {
		error("$cur_property not handled for property updates");
	}
}

open (MYFILE, ">$dspkernel_hpp");
print MYFILE @dspkernel_hpp_header;
foreach my $line (@dspkernel_hpp_generated) {
	print MYFILE $line."\n";
}
print MYFILE @dspkernel_hpp_footer;
close MYFILE;

############################################### View Controller Swift

open (MYFILE, $viewcontroller_swift);
$header_done = false;
$generated_section = false;
my @viewcontroller_swift_header = ();
my @viewcontroller_swift_footer = ();
foreach my $line (<MYFILE>) {
	if ($line =~ /%END_GENERATE%/) {
		$generated_section = false;
	}
	if (!$header_done) {
		push @viewcontroller_swift_header, $line;
	}
	elsif (!$generated_section) {
		push @viewcontroller_swift_footer, $line;
	}
	if ($line =~ /%GENERATE%/) {
		$header_done = true;
		$generated_section = true;
	}
}
close MYFILE;

my @viewcontroller_swift_generated = ();

# Parameter variables
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @viewcontroller_swift_generated, $space4."var $cur_property\_parameter: AUParameter?";
}
push @viewcontroller_swift_generated, "";

# connectViewWithAU
push @viewcontroller_swift_generated, $space4."func connectViewWithAU() {";
push @viewcontroller_swift_generated, $space4."    guard let paramTree = audioUnit?.parameterTree else { return }";
push @viewcontroller_swift_generated, $space4."";
push @viewcontroller_swift_generated, $space4."    if (parameterObserverToken == nil) {";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	push @viewcontroller_swift_generated, $space12."$cur_property\_parameter = paramTree.value(forKey: \"$cur_property\") as? AUParameter";
}
push @viewcontroller_swift_generated, $space4."";
push @viewcontroller_swift_generated, $space4."        parameterObserverToken = paramTree.token(byAddingParameterObserver: parameterObserver)";
push @viewcontroller_swift_generated, $space4."    }";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "none" and !$properties{$cur_property}{value_switch}) {
		next;
	}
	push @viewcontroller_swift_generated, $space8."parameterObserver($cur_property\_parameter!.address, value: $cur_property\_parameter!.value)";
}
push @viewcontroller_swift_generated, $space4.'}';
push @viewcontroller_swift_generated, "";

# parameterObserver
push @viewcontroller_swift_generated, $space4."func parameterObserver (_ address: AUParameterAddress, value: AUValue) -> Void {";
push @viewcontroller_swift_generated, $space4."    DispatchQueue.main.async {";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type}) {
		push @viewcontroller_swift_generated, $space12."if address == self.$cur_property\_parameter!.address {";
		if ($properties{$cur_property}{value_switch}) {
			push @viewcontroller_swift_generated, $space16."self.$properties{$cur_property}{value_switch}\_value_switch()";
		}
		if ($properties{$cur_property}{au_ui_type} eq "none") {
			#if (!$properties{$cur_property}{value_switch}) {
			#	push @viewcontroller_swift_generated, $space16."self.view.setNeedsLayout()";
			#}
		}
		elsif ($properties{$cur_property}{gui_to_data}) {
			my $gui_to_data = $properties{$cur_property}{gui_to_data};
			$gui_to_data =~ s/math\.//g;
			$gui_to_data =~ s/gui_value/value/;
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", value)";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.knobValue = $gui_to_data";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.setNeedsDisplay()";
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "popup") {
			push @viewcontroller_swift_generated, $space16."let names: [String] = [";
			foreach my $selector_text (@{$properties{$cur_property}{ui_selector}}) {
				push @viewcontroller_swift_generated, $space16.'    "'.$selector_text.'",';
			}
			push @viewcontroller_swift_generated, $space16."]";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_popup.displayText = names[Int(value)]";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_popup.setNeedsDisplay()";
		}
		elsif (($properties{$cur_property}{au_ui_type} eq "knob" or $properties{$cur_property}{au_ui_type} eq "slider") and @{$properties{$cur_property}{ui_selector}}) {
		    # stepped knob or slider with names
			push @viewcontroller_swift_generated, $space16."let names: [String] = [";
			my $num_choices = @{$properties{$cur_property}{ui_selector}};
			foreach my $selector_text (@{$properties{$cur_property}{ui_selector}}) {
				push @viewcontroller_swift_generated, $space16.'    "'.$selector_text.'",';
			}
			push @viewcontroller_swift_generated, $space16."]";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.displayText = names[Int(value)]";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.integerValue = Int(value)";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.knobValue = value/$num_choices";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.setNeedsDisplay()";
		}
		elsif (($properties{$cur_property}{au_ui_type} eq "knob" or $properties{$cur_property}{au_ui_type} eq "slider") and $properties{$cur_property}{c_type} eq "int") {
		    # stepped knob or slider without names
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.displayText = String(format: \"%d\", Int(value))";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.integerValue = Int(value)";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.knobValue = value/($properties{$cur_property}{max} - $properties{$cur_property}{min})";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.setNeedsDisplay()";
		}
		elsif ($properties{$cur_property}{max}) {
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", value)";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.knobValue = (value - $properties{$cur_property}{min})/($properties{$cur_property}{max} - $properties{$cur_property}{min})";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_$properties{$cur_property}{au_ui_type}.setNeedsDisplay()";
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "button") {
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_button.pushed = value > 0";
			push @viewcontroller_swift_generated, $space16."self.$cur_property\_button.setNeedsDisplay()";
		}
		else {
			error("$cur_property has au_ui_type $properties{$cur_property}{au_ui_type}\n");
		}
		push @viewcontroller_swift_generated, $space12."}";
	}
	else {
		error("$cur_property has no au_ui_type\n");
	}
}
push @viewcontroller_swift_generated, $space4."        self.custom_parameter_observer(address, value: value)";
push @viewcontroller_swift_generated, $space4."    }";
push @viewcontroller_swift_generated, $space4.'}';
push @viewcontroller_swift_generated, "";

# popup change handlers
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "popup") {
    	push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_change(_ sender: DropdownBox) {";
        push @viewcontroller_swift_generated, $space8.'let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!';
        push @viewcontroller_swift_generated, $space8.'let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")';
        push @viewcontroller_swift_generated, $space8.'let appExtensionBundle = Bundle(url: pluginURL)';
        push @viewcontroller_swift_generated, $space8."let storyboard = UIStoryboard(name: \"$cur_property\_menu\", bundle: appExtensionBundle)";
        push @viewcontroller_swift_generated, $space8.'let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController';
        push @viewcontroller_swift_generated, $space8.'menuViewController.delegate = self';
        push @viewcontroller_swift_generated, $space8."menuViewController.section = \"$cur_property\"";
        push @viewcontroller_swift_generated, $space8.'menuViewController.modalPresentationStyle = .popover';
        push @viewcontroller_swift_generated, $space8.'let tableView: UITableView = menuViewController.view as! UITableView';
        push @viewcontroller_swift_generated, $space8.'let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)';
        push @viewcontroller_swift_generated, $space8.'let width: CGFloat = 150.0';
        push @viewcontroller_swift_generated, $space8.'let height: CGFloat = rect.height';
        push @viewcontroller_swift_generated, $space8.'menuViewController.preferredContentSize = CGSize(width: width, height: height)';
        push @viewcontroller_swift_generated, $space8.'let popoverMenuViewController = menuViewController.popoverPresentationController';
        push @viewcontroller_swift_generated, $space8.'popoverMenuViewController?.permittedArrowDirections = .any';
        push @viewcontroller_swift_generated, $space8.'popoverMenuViewController?.delegate = self';
        push @viewcontroller_swift_generated, $space8.'popoverMenuViewController?.sourceView = view';
        push @viewcontroller_swift_generated, $space8.'popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)';
        push @viewcontroller_swift_generated, $space8.'present(menuViewController, animated: true, completion: nil)';
    	push @viewcontroller_swift_generated, $space4.'}';
		push @viewcontroller_swift_generated, $space4."";
	}
}


# button changed handlers
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "button") {
        push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_changed(_ sender: Button) {";
		push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
		push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
		push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)";
		if ($value_switches{$cur_property}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_value_switch()";
		}
		push @viewcontroller_swift_generated, $space4."}";
		push @viewcontroller_swift_generated, "";
	}
}

# knob/slider changed handlers
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "knob" or $properties{$cur_property}{au_ui_type} eq "slider") {
		# changed
		if ($properties{$cur_property}{au_ui_type} eq "knob") {
            push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_changed(_ sender: CircularSlider) {";
        }
		elsif ($properties{$cur_property}{au_ui_type} eq "slider") {
			push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_changed(_ sender: LinearSlider) {";
		}
		if ($properties{$cur_property}{data_to_gui}) {
			my $data_to_gui = $properties{$cur_property}{data_to_gui};
			$data_to_gui =~ s/math\.//g;
			$data_to_gui =~ s/data_value/sender.knobValue/;
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($data_to_gui, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", $cur_property\_parameter!.value)";
			push @viewcontroller_swift_generated, $space8."if (sender.displayText == String(format: \"%.$properties{$cur_property}{decimals}f\", -0.0)) {";
			push @viewcontroller_swift_generated, $space8."    sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", 0.0)";
			push @viewcontroller_swift_generated, $space8."}";
		}
		elsif ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%d\", sender.integerValue)";
		}
		elsif ($properties{$cur_property}{max}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + sender.knobValue*($properties{$cur_property}{max} - $properties{$cur_property}{min}), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", $cur_property\_parameter!.value)";
			push @viewcontroller_swift_generated, $space8."if (sender.displayText == String(format: \"%.$properties{$cur_property}{decimals}f\", -0.0)) {";
			push @viewcontroller_swift_generated, $space8."    sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", 0.0)";
			push @viewcontroller_swift_generated, $space8."}";
		}
		elsif (@{$properties{$cur_property}{ui_selector}}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."let names: [String] = [";
			foreach my $selector_text (@{$properties{$cur_property}{ui_selector}}) {
				push @viewcontroller_swift_generated, $space8.'    "'.$selector_text.'",';
			}
			push @viewcontroller_swift_generated, $space8."]";
			push @viewcontroller_swift_generated, $space8."sender.displayText = names[sender.integerValue]";
		}
		push @viewcontroller_swift_generated, $space4."}";
		push @viewcontroller_swift_generated, "";

		# did begin
		if ($properties{$cur_property}{au_ui_type} eq "knob") {
            push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_did_begin(_ sender: CircularSlider) {";
        }
		elsif ($properties{$cur_property}{au_ui_type} eq "slider") {
			push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_did_begin(_ sender: LinearSlider) {";
		}
		if ($properties{$cur_property}{data_to_gui}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
		}
		elsif ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
		}
		elsif ($properties{$cur_property}{max}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
		}
		elsif (@{$properties{$cur_property}{ui_selector}}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
		}
		push @viewcontroller_swift_generated, $space4."}";
		push @viewcontroller_swift_generated, "";

		# did end
		if ($properties{$cur_property}{au_ui_type} eq "knob") {
            push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_did_end(_ sender: CircularSlider) {";
        }
		elsif ($properties{$cur_property}{au_ui_type} eq "slider") {
			push @viewcontroller_swift_generated, $space4."\@IBAction func $cur_property\_did_end(_ sender: LinearSlider) {";
		}
		if ($properties{$cur_property}{data_to_gui}) {
			my $data_to_gui = $properties{$cur_property}{data_to_gui};
			$data_to_gui =~ s/math\.//g;
			$data_to_gui =~ s/data_value/sender.knobValue/;
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($data_to_gui, originator: nil, atHostTime: 0, eventType: .release)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", $cur_property\_parameter!.value)";
			push @viewcontroller_swift_generated, $space8."if (sender.displayText == String(format: \"%.$properties{$cur_property}{decimals}f\", -0.0)) {";
			push @viewcontroller_swift_generated, $space8."    sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", 0.0)";
			push @viewcontroller_swift_generated, $space8."}";
		}
		elsif ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%d\", sender.integerValue)";
		}
		elsif ($properties{$cur_property}{max}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + sender.knobValue*($properties{$cur_property}{max} - $properties{$cur_property}{min}), originator: nil, atHostTime: 0, eventType: .release)";
			push @viewcontroller_swift_generated, $space8."sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", $cur_property\_parameter!.value)";
			push @viewcontroller_swift_generated, $space8."if (sender.displayText == String(format: \"%.$properties{$cur_property}{decimals}f\", -0.0)) {";
			push @viewcontroller_swift_generated, $space8."    sender.displayText = String(format: \"%.$properties{$cur_property}{decimals}f\", 0.0)";
			push @viewcontroller_swift_generated, $space8."}";
		}
		elsif (@{$properties{$cur_property}{ui_selector}}) {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)";
			push @viewcontroller_swift_generated, $space8."let names: [String] = [";
			foreach my $selector_text (@{$properties{$cur_property}{ui_selector}}) {
				push @viewcontroller_swift_generated, $space8.'    "'.$selector_text.'",';
			}
			push @viewcontroller_swift_generated, $space8."]";
			push @viewcontroller_swift_generated, $space8."sender.displayText = names[sender.integerValue]";
		}
		push @viewcontroller_swift_generated, $space4."}";
		push @viewcontroller_swift_generated, "";
	}
}

# knob/slider double tapped gesture recognizers
push @viewcontroller_swift_generated, $space4."func add_double_tap_gesture_recognizers() {";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "knob" or $properties{$cur_property}{au_ui_type} eq "slider") {
		push @viewcontroller_swift_generated, $space8."let $cur_property\_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.$cur_property\_double_tapped))";
        push @viewcontroller_swift_generated, $space8."$cur_property\_gesture_recognizer.numberOfTapsRequired = 2";
        push @viewcontroller_swift_generated, $space8.$cur_property."_".$properties{$cur_property}{au_ui_type}.".addGestureRecognizer($cur_property\_gesture_recognizer)";
		push @viewcontroller_swift_generated, "";
	}
}
push @viewcontroller_swift_generated, $space4."}";
push @viewcontroller_swift_generated, "";

# knob/slider double tapped
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type} eq "knob" or $properties{$cur_property}{au_ui_type} eq "slider") {
		push @viewcontroller_swift_generated, $space4."\@objc func $cur_property\_double_tapped() {";
		if ($properties{$cur_property}{data_to_gui}) {
			my $data_to_gui = $properties{$cur_property}{data_to_gui};
			$data_to_gui =~ s/math\.//;
			my $default = $properties{$cur_property}{default};
			if ($default) {
				$data_to_gui =~ s/data_value/$default/;
			}
			else {
				$data_to_gui =~ s/data_value/0.0/;
			}
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($data_to_gui, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($data_to_gui, originator: nil, atHostTime: 0, eventType: .release)";
		}
		elsif ($properties{$cur_property}{default}) {
			if ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + $properties{$cur_property}{default}, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + $properties{$cur_property}{default}, originator: nil, atHostTime: 0, eventType: .release)";
			}
			elsif ($properties{$cur_property}{max}) {
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + $properties{$cur_property}{default}*($properties{$cur_property}{max} - $properties{$cur_property}{min}), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{min} + $properties{$cur_property}{default}*($properties{$cur_property}{max} - $properties{$cur_property}{min}), originator: nil, atHostTime: 0, eventType: .release)";
			}
			else {
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{default}, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
				push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($properties{$cur_property}{default}, originator: nil, atHostTime: 0, eventType: .release)";
			}
		}
		else {
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."$cur_property\_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)";
		}
		push @viewcontroller_swift_generated, $space4."    parameterObserver($cur_property\_parameter!.address, value: $cur_property\_parameter!.value)";
		push @viewcontroller_swift_generated, $space4."    print(\"$cur_property\_double_tapped\")";
		push @viewcontroller_swift_generated, $space4."}";
		push @viewcontroller_swift_generated, "";
	}
}

# didTapMenu
push @viewcontroller_swift_generated, $space4."func didTapMenu(_ section: String, name: String, row: Int) {";
push @viewcontroller_swift_generated, $space4.'    print("menu: \(section), \(name), \(row)")';
push @viewcontroller_swift_generated, $space4.'    dismiss(animated: true, completion: nil)';
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type}) {
		if ($properties{$cur_property}{au_ui_type} eq "popup") {
			push @viewcontroller_swift_generated, $space8."if (section == \"$cur_property\") {";
			push @viewcontroller_swift_generated, $space8."    $cur_property\_parameter?.setValue($cur_property\_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)";
			push @viewcontroller_swift_generated, $space8."    $cur_property\_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)";
			push @viewcontroller_swift_generated, $space8."    $cur_property\_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)";
            push @viewcontroller_swift_generated, $space8."    $cur_property\_popup.displayText = name";
            push @viewcontroller_swift_generated, $space8."    $cur_property\_popup.setNeedsDisplay()";
			if ($value_switches{$cur_property}) {
				push @viewcontroller_swift_generated, $space8."    $cur_property\_value_switch()"#;
			}
			push @viewcontroller_swift_generated, $space8."}";
		}
	}
	else {
		error("$cur_property has no au_ui_type\n");
	}
}
push @viewcontroller_swift_generated, $space4."    custom_did_tap_menu(section, name: name, row: row)";
push @viewcontroller_swift_generated, $space4."}";
push @viewcontroller_swift_generated, "";

# UI variables
push @viewcontroller_swift_generated, $space4."// UI Elements";
foreach my $cur_property (@property_keys) {
	if ($cur_property =~ /builtin_/) {
		next;
	}
	if ($properties{$cur_property}{rt_owner}) {
		next;
	}
	if ($properties{$cur_property}{performance}) {
		next;
	}
	if ($properties{$cur_property}{au_ui_type}) {
		if ($properties{$cur_property}{au_ui_type} eq "slider") {
			push @viewcontroller_swift_generated, $space4."\@IBOutlet weak var $cur_property\_slider: LinearSlider!";	
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "knob") {
			push @viewcontroller_swift_generated, $space4."\@IBOutlet weak var $cur_property\_knob: CircularSlider!";
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "popup") {
			push @viewcontroller_swift_generated, $space4."\@IBOutlet weak var $cur_property\_popup: DropdownBox!";
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "button") {
			push @viewcontroller_swift_generated, $space4."\@IBOutlet weak var $cur_property\_button: Button!";
		}
		elsif ($properties{$cur_property}{au_ui_type} eq "none") {
			next;
		}
		else {
			error("$cur_property has au_ui_type $properties{$cur_property}{au_ui_type}\n");
		}
	}
	else {
		error("$cur_property has no au_ui_type\n");
	}
}
push @viewcontroller_swift_generated, "";

open (MYFILE, ">$viewcontroller_swift");
print MYFILE @viewcontroller_swift_header;
foreach my $line (@viewcontroller_swift_generated) {
	print MYFILE $line."\n";
}
print MYFILE @viewcontroller_swift_footer;
close MYFILE;
