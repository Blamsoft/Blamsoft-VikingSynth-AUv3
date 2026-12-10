use strict;
use warnings;
use Cwd;
use File::Find;
use XML::Simple qw(:strict);
use Data::Dumper;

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

my $space4 = "    ";
my $space8 = "        ";
my $space12 = "            ";
my $space16 = "                ";

print "Finding repatch files...\n";
############################################### AU Objective C

open (MYFILE, $au_mm);
my $header_done = false;
my $generated_section = false;
my @au_mm_header = ();
my @au_mm_footer = ();
foreach my $line (<MYFILE>) {
	if ($line =~ /%END_GENERATE_PRESETS%/) {
		$generated_section = false;
	}
	if (!$header_done) {
		push @au_mm_header, $line;
	}
	elsif (!$generated_section) {
		push @au_mm_footer, $line;
	}
	if ($line =~ /%GENERATE_PRESETS%/) {
		$header_done = true;
		$generated_section = true;
	}
}
close MYFILE;

my @au_mm_generated = ();

# Preset List
push @au_mm_generated, "// Preset List";
push @au_mm_generated, "- (NSArray <AUAudioUnitPreset *> *)factoryPresets {";
push @au_mm_generated, "    AUAudioUnitPreset *preset_0 = [[AUAudioUnitPreset alloc] init];";
push @au_mm_generated, "    preset_0.name = @\"Default\";";
push @au_mm_generated, "    preset_0.number = 0;";
my $preset_num = 1;

sub preprocess {
    return sort @_;
}

find({preprocess => \&preprocess, wanted => \&generate_preset_list}, "../RackExtension/Resources/Public");

sub generate_preset_list {
	unless (/\.repatch/i) {
		return;
	}
	my $dir = $File::Find::dir;
	$dir =~ /\/([\w\s]+)$/;
	my $category = $1;
	$_ =~ /^([\w\s']+)\.repatch$/;
	my $name = $1;
	$category =~ s/ by eXode//;
	if ($category eq "Synthwave") {
		$name =~ /^(\w\w) ([\w\s]*) EX$/;
		if ($1 eq "BA") {
			$name = $2." Bass EX";
		}
		elsif ($1 eq "LD") {
			$name = $2." Lead EX";
		}
		elsif ($1 eq "SY") {
			$name = $2." Synth EX";
		}
	}
	print "Generate preset list: $category - $name\n";
	push @au_mm_generated, "    AUAudioUnitPreset *preset_$preset_num = [[AUAudioUnitPreset alloc] init];";
	push @au_mm_generated, "    preset_$preset_num.name = @\"$category - $name\";";
	push @au_mm_generated, "    preset_$preset_num.number = $preset_num;";
	$preset_num++;
}

push @au_mm_generated, "    return @[";
for (my $i = 0; $i < $preset_num; $i++) {
	push @au_mm_generated, "        preset_$i,";	
}
push @au_mm_generated, "    ];";
push @au_mm_generated, "}";
push @au_mm_generated, "";

# Presets
push @au_mm_generated, "// Presets";
push @au_mm_generated, "- (void)setCurrentPreset:(AUAudioUnitPreset *)currentPreset {";
push @au_mm_generated, "    [super setCurrentPreset:currentPreset];";
push @au_mm_generated, "    NSLog(@\"Preset: %d, %@\", (int)currentPreset.number, currentPreset.name);";

# Default
push @au_mm_generated, "    if (currentPreset.number == 0) {";
push @au_mm_generated, "        for (AUParameter *param in _parameterTree.allParameters) {";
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
		push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$data_to_gui]; }";
	}
	elsif ($properties{$cur_property}{default}) {
		if ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
			push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$properties{$cur_property}{min} + $properties{$cur_property}{default}]; }";
        }
		elsif ($properties{$cur_property}{max}) {
            push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$properties{$cur_property}{min} + $properties{$cur_property}{default}*($properties{$cur_property}{max} - $properties{$cur_property}{min})]; }";
        }
		else {
			push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$properties{$cur_property}{default}]; }";
		}
	}
	else {
		push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:0]; }";
	}
}
push @au_mm_generated, "        }";
push @au_mm_generated, "    }";

$preset_num = 1;

find({preprocess => \&preprocess, wanted => \&generate_presets}, "../RackExtension/Resources/Public");

sub generate_presets {
	unless (/\.repatch/i) {
		return;
	}
	my $dir = $File::Find::dir;
	$dir =~ /\/([\w\s]+)$/;
	my $category = $1;
	$_ =~ /^([\w\s']+)\.repatch$/;
	my $name = $1;
	$category =~ s/ by eXode//;
	print "Generate preset: $category: $name\n";
	my $xml = XMLin($_, ForceArray => 1, KeyAttr => { Properties => 'deviceProductID', Object => 'name'}, NormaliseSpace => 2);
	my $properties = $xml->{Properties}->{'com.blamsoft.Viking'}->{Object}->{custom_properties}->{Value};
	#print Dumper($properties);
	push @au_mm_generated, "    if (currentPreset.number == $preset_num) {";
	push @au_mm_generated, "        for (AUParameter *param in _parameterTree.allParameters) {";
	my $mw_pgm_source = "";
	my $on_pgm_source = "";
	my $mw_pgm_destination = "";
	my $on_pgm_destination = "";
	my $mw_pgm_shaping = "";
	my $on_pgm_shaping = "";
	my $release_on = "";
	my $env_mod_found = false;
	for my $property_ref (@{$properties}) {
		my $cur_property = $property_ref->{property};       
		my $value = $property_ref->{content};
		if ($cur_property eq "mw_pgm_source") {
            $mw_pgm_source = $value;
        }
		if ($cur_property eq "on_pgm_source") {
            $on_pgm_source = $value;
        }
		if ($cur_property eq "mw_pgm_dest") {
            $mw_pgm_destination = $value;
        }
		if ($cur_property eq "on_pgm_dest") {
            $on_pgm_destination = $value;
        }
		if ($cur_property eq "mw_pgm_shaping") {
            $mw_pgm_shaping = $value;
        }
		if ($cur_property eq "on_pgm_shaping") {
            $on_pgm_shaping = $value;
        }
		if ($cur_property eq "release_on") {
            $release_on = $value;
        }
		if ($cur_property eq "env_mod") {
            $env_mod_found = true;
        }
	}
	for my $property (@property_keys) {
		for my $property_ref (@{$properties}) {
			my $cur_property = $property_ref->{property};
			if ($cur_property ne $property) {
				next;
			}     
			my $value = $property_ref->{content};
			if ($cur_property eq "mw_pgm_source") {
				next;
			}
			if ($cur_property eq "on_pgm_source") {
				next;
			}
			if ($cur_property eq "mw_pgm_dest") {
				next;
			}
			if ($cur_property eq "on_pgm_dest") {
				next;
			}
			if ($cur_property eq "mw_pgm_shaping") {
				next;
			}
			if ($cur_property eq "on_pgm_shaping") {
				next;
			}
			if ($cur_property eq "mw_source") {
				if ($value == 5) {
					$value += $mw_pgm_source;
				}
				if ($value > 4) {
					$value--;
				}     
			}
			if ($cur_property eq "on_source") {
				if ($value == 5) {
					$value += $on_pgm_source;
				}
				if ($value > 4) {
					$value--;
				}
			}
			if ($cur_property eq "mw_destination") {
				if ($value == 5) {
					$value += $mw_pgm_destination;
				}
				if ($value > 9) {
					$value--;
				}  
			}
			if ($cur_property eq "on_destination") {
				if ($value == 5) {
					$value += $on_pgm_destination;
				}
				if ($value > 9) {
					$value--;
				}  
			}
			if ($cur_property eq "mw_shaping") {
				if ($value == 3) {
					$value += $mw_pgm_shaping;
				}
				if ($value > 23) {
					$value--;
				}
				if ($value > 9) {
					$value -= 2;
				} 
			}
			if ($cur_property eq "on_shaping") {
				if ($value == 3) {
					$value += $on_pgm_shaping;
				}
				if ($value > 9) {
					$value -= 2;
				} 
			}
			if ($cur_property eq "volume_release") {
				if ($release_on eq "false") {
					$value = 0;
				}
			}
			if ($cur_property eq "filter_release") {
				if ($release_on eq "false") {
					$value = 0;
				}
			}
			if ($cur_property eq "release_on") {
				$value = "true";
			}
			if ($cur_property eq "resonance") {
				$value /= 0.9;
			}
			if ($properties{$cur_property}{data_to_gui}) {
				my $data_to_gui = $properties{$cur_property}{data_to_gui};
				$data_to_gui =~ s/math\.//;
				$data_to_gui =~ s/data_value/$value/;
				push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$data_to_gui]; }";
			}
			else {
				if ($properties{$cur_property}{max} and $properties{$cur_property}{c_type} eq "int") {
					push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$properties{$cur_property}{min} + $value]; }";
				}
				elsif ($properties{$cur_property}{max}) {
					push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$properties{$cur_property}{min} + $value*($properties{$cur_property}{max} - $properties{$cur_property}{min})]; }";
				}
				else {
					push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"$cur_property\"]) { [param setValue:$value]; }";
				}
			}
		}
	}
	if (!$env_mod_found) {
        push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"env_mod\"]) { [param setValue:1]; }";
    }
	push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"osc2_freq_semitones\"]) { [param setValue:0]; }";
	push @au_mm_generated, $space12."if ([param.identifier isEqual: @\"osc3_freq_semitones\"]) { [param setValue:0]; }";
    
	push @au_mm_generated, "        }";
	push @au_mm_generated, "    }";
	$preset_num++;
}

push @au_mm_generated, "}";
push @au_mm_generated, "";

open (MYFILE, ">$au_mm");
print MYFILE @au_mm_header;
foreach my $line (@au_mm_generated) {
	print MYFILE $line."\n";
}
print MYFILE @au_mm_footer;
close MYFILE;

