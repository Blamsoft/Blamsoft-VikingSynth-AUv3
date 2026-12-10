/*
	Copyright (C) 2015 Apple Inc. All Rights Reserved.
	See LICENSE.txt for this sample’s licensing information
	
	Abstract:
	View controller for the Viking audio unit. This is the app extension's principal class, responsible for creating both the audio unit and its view.
*/

import UIKit
import CoreAudioKit
// FIXME: comparison operators with optionals were removed from the Swift Standard Libary.
// Consider refactoring the code to use the non-optional operators.
fileprivate func < <T : Comparable>(lhs: T?, rhs: T?) -> Bool {
  switch (lhs, rhs) {
  case let (l?, r?):
    return l < r
  case (nil, _?):
    return true
  default:
    return false
  }
}

// FIXME: comparison operators with optionals were removed from the Swift Standard Libary.
// Consider refactoring the code to use the non-optional operators.
fileprivate func > <T : Comparable>(lhs: T?, rhs: T?) -> Bool {
  switch (lhs, rhs) {
  case let (l?, r?):
    return l > r
  default:
    return rhs < lhs
  }
}


open class VikingViewController: AUViewController, AUAudioUnitFactory, UIPopoverPresentationControllerDelegate, FilterViewDelegate, MenuTableViewControllerDelegate {
    
    enum Mode {
        case mod
        case osc
        case mix
        case filt
        case env
        case glob
    }
    
    var mode:Mode = Mode.osc
    
    func buttonsSetNeedsDisplay() {
        modButton.setNeedsDisplay()
        oscButton.setNeedsDisplay()
        mixButton.setNeedsDisplay()
        filtButton.setNeedsDisplay()
        envButton.setNeedsDisplay()
        globButton.setNeedsDisplay()
    }
    
    @IBAction func ModButtonPushed(_ sender: Button) {
        modButton.pushed = true
        oscButton.pushed = false
        mixButton.pushed = false
        filtButton.pushed = false
        envButton.pushed = false
        globButton.pushed = false
        buttonsSetNeedsDisplay()
        mode = Mode.mod
        showModeControls()
    }
    
    @IBAction func OscButtonPushed(_ sender: Button) {
        modButton.pushed = false
        oscButton.pushed = true
        mixButton.pushed = false
        filtButton.pushed = false
        envButton.pushed = false
        globButton.pushed = false
        buttonsSetNeedsDisplay()
        mode = Mode.osc
        showModeControls()
    }
    
    @IBAction func MixButtonPushed(_ sender: Button) {
        modButton.pushed = false
        oscButton.pushed = false
        mixButton.pushed = true
        filtButton.pushed = false
        envButton.pushed = false
        globButton.pushed = false
        buttonsSetNeedsDisplay()
        mode = Mode.mix
        showModeControls()
    }
    
    @IBAction func FiltButtonPushed(_ sender: Button) {
        modButton.pushed = false
        oscButton.pushed = false
        mixButton.pushed = false
        filtButton.pushed = true
        envButton.pushed = false
        globButton.pushed = false
        buttonsSetNeedsDisplay()
        mode = Mode.filt
        showModeControls()
    }
    
    @IBAction func EnvButtonPushed(_ sender: Button) {
        modButton.pushed = false
        oscButton.pushed = false
        mixButton.pushed = false
        filtButton.pushed = false
        envButton.pushed = true
        globButton.pushed = false
        buttonsSetNeedsDisplay()
        mode = Mode.env
        showModeControls()
    }
    
    @IBAction func GlobButtonPushed(_ sender: Button) {
        modButton.pushed = false
        oscButton.pushed = false
        mixButton.pushed = false
        filtButton.pushed = false
        envButton.pushed = false
        globButton.pushed = true
        buttonsSetNeedsDisplay()
        mode = Mode.glob
        showModeControls()
    }
    
    func showModeControls() {
        
        // Mod Controls
        lfo_sync_popup.isHidden = true
        lfoRateKnob.isHidden = true
        mw_source_popup.isHidden = true
        mw_destination_popup.isHidden = true
        mw_shaping_popup.isHidden = true
        mw_amount_knob.isHidden = true
        on_source_popup.isHidden = true
        on_destination_popup.isHidden = true
        on_shaping_popup.isHidden = true
        on_amount_knob.isHidden = true
        modVikingLogo.isHidden = true
        modBlamsoftLogo.isHidden = true
        modLFOMWDivider.isHidden = true
        modMWOnDivider.isHidden = true
        lfoLabel.isHidden = true
        mwBusLabel.isHidden = true
        onBusLabel.isHidden = true
        
        // Osc Controls
        osc1Label.isHidden = true
        osc1_octave_slider.isHidden = true
        osc1_wave_knob.isHidden = true
        osc12Divider.isHidden = true
        osc2Label.isHidden = true
        osc2_octave_slider.isHidden = true
        osc2_wave_knob.isHidden = true
        osc2_freq_semitones_button.isHidden = true
        osc2_freq_sensitivity_button.isHidden = true
        osc2FrequencyKnob.isHidden = true
        osc23Divider.isHidden = true
        osc3Label.isHidden = true
        osc3_octave_slider.isHidden = true
        osc3_wave_knob.isHidden = true
        osc3_freq_semitones_button.isHidden = true
        osc3_freq_sensitivity_button.isHidden = true
        osc3FrequencyKnob.isHidden = true
        oscButtonsDivider.isHidden = true
        one_two_sync_button.isHidden = true
        three_one_fm_button.isHidden = true
        three_kb_control_button.isHidden = true
        three_frequency_button.isHidden = true
        oscVikingLogo.isHidden = true
        
        // Mix Controls
        mixOsc1Label.isHidden = true
        mixOsc2Label.isHidden = true
        mixOsc3Label.isHidden = true
        mixNoiseLabel.isHidden = true
        osc1_on_button.isHidden = true
        osc1_mix_knob.isHidden = true
        osc2_on_button.isHidden = true
        osc2_mix_knob.isHidden = true
        osc3_on_button.isHidden = true
        osc3_mix_knob.isHidden = true
        noise_on_button.isHidden = true
        noise_mix_knob.isHidden = true
        mixBlamsoftLogo.isHidden = true
        mixOsc12Divider.isHidden = true
        mixOsc23Divider.isHidden = true
        mixOsc3NoiseDivider.isHidden = true
        
        // Filter Controls
        resonance_slider.isHidden = true
        cutoff_knob.isHidden  = true
        kb_cont_amount_slider.isHidden  = true
        spacing_knob.isHidden  = true
        mode_popup.isHidden  = true
        filter_circuit_popup.isHidden = true
        hp_poles_popup.isHidden  = true
        lp_poles_popup.isHidden  = true
        filtBodeView.isHidden = true
        filtBlamsoftLogo.isHidden = true
        
        // Envelope Controls
        filter_attack_knob.isHidden = true
        filter_decay_knob.isHidden = true
        filter_sustain_knob.isHidden = true
        filter_release_knob.isHidden = true
        filter_amount_knob.isHidden = true
        volume_attack_knob.isHidden = true
        volume_decay_knob.isHidden = true
        volume_sustain_knob.isHidden = true
        volume_release_knob.isHidden = true
        envVikingLogo.isHidden = true
        envBlamsoftLogo.isHidden = true
        envFiltAmpDivider.isHidden = true
        envFilterLabel.isHidden = true
        envAmpLabel.isHidden = true
        
        // Global Controls
        fine_tune_slider.isHidden = true
        glide_rate_knob.isHidden = true
        pitch_range_slider.isHidden = true
        drift_amount_knob.isHidden = true
        gate_popup.isHidden = true
        kb_mode_popup.isHidden = true
        noise_circuit_popup.isHidden = true
        master_volume_knob.isHidden = true
        globTuningLabel.isHidden = true
        globKeyboardLabel.isHidden = true
        globNoiseLabel.isHidden = true
        globOutputLabel.isHidden = true
        globTuningKBDivider.isHidden = true
        globKBNoiseOutputDivider.isHidden = true
        globNoiseOutputDivider.isHidden = true
        globVikingLogo.isHidden = true
        globBlamsoftLogo.isHidden = true
        
        if (mode == Mode.mod) {
            lfo_sync_popup.isHidden = false
            lfoRateKnob.isHidden = false
            mw_source_popup.isHidden = false
            mw_destination_popup.isHidden = false
            mw_shaping_popup.isHidden = false
            mw_amount_knob.isHidden = false
            on_source_popup.isHidden = false
            on_destination_popup.isHidden = false
            on_shaping_popup.isHidden = false
            on_amount_knob.isHidden = false
            modVikingLogo.isHidden = false
            modBlamsoftLogo.isHidden = false
            modLFOMWDivider.isHidden = false
            modMWOnDivider.isHidden = false
            lfoLabel.isHidden = false
            mwBusLabel.isHidden = false
            onBusLabel.isHidden = false
        }
        
        if (mode == Mode.osc) {
            osc1Label.isHidden = false
            osc1_octave_slider.isHidden = false
            osc1_wave_knob.isHidden = false
            osc12Divider.isHidden = false
            osc2Label.isHidden = false
            osc2_octave_slider.isHidden = false
            osc2_wave_knob.isHidden = false
            osc2_freq_semitones_button.isHidden = false
            osc2_freq_sensitivity_button.isHidden = false
            osc2FrequencyKnob.isHidden = false
            osc23Divider.isHidden = false
            osc3Label.isHidden = false
            osc3_octave_slider.isHidden = false
            osc3_wave_knob.isHidden = false
            osc3_freq_semitones_button.isHidden = false
            osc3_freq_sensitivity_button.isHidden = false
            osc3FrequencyKnob.isHidden = false
            oscButtonsDivider.isHidden = false
            one_two_sync_button.isHidden = false
            three_one_fm_button.isHidden = false
            three_kb_control_button.isHidden = false
            three_frequency_button.isHidden = false
            oscVikingLogo.isHidden = false
        }
        
        if (mode == Mode.mix) {
            mixOsc1Label.isHidden = false
            mixOsc2Label.isHidden = false
            mixOsc3Label.isHidden = false
            mixNoiseLabel.isHidden = false
            osc1_on_button.isHidden = false
            osc1_mix_knob.isHidden = false
            osc2_on_button.isHidden = false
            osc2_mix_knob.isHidden = false
            osc3_on_button.isHidden = false
            osc3_mix_knob.isHidden = false
            noise_on_button.isHidden = false
            noise_mix_knob.isHidden = false
            mixBlamsoftLogo.isHidden = false
            mixOsc12Divider.isHidden = false
            mixOsc23Divider.isHidden = false
            mixOsc3NoiseDivider.isHidden = false
        }
        
        if (mode == Mode.filt) {
            resonance_slider.isHidden = false
            cutoff_knob.isHidden  = false
            kb_cont_amount_slider.isHidden  = false
            spacing_knob.isHidden  = false
            mode_popup.isHidden  = false
            filter_circuit_popup.isHidden  = false
            hp_poles_popup.isHidden  = false
            lp_poles_popup.isHidden  = false
            filtBodeView.isHidden = false
            filtBlamsoftLogo.isHidden = false
        }
        
        if (mode == Mode.env) {
            filter_attack_knob.isHidden = false
            filter_decay_knob.isHidden = false
            filter_sustain_knob.isHidden = false
            filter_release_knob.isHidden = false
            filter_amount_knob.isHidden = false
            volume_attack_knob.isHidden = false
            volume_decay_knob.isHidden = false
            volume_sustain_knob.isHidden = false
            volume_release_knob.isHidden = false
            envVikingLogo.isHidden = false
            envBlamsoftLogo.isHidden = false
            envFiltAmpDivider.isHidden = false
            envFilterLabel.isHidden = false
            envAmpLabel.isHidden = false
        }
        
        if (mode == Mode.glob) {
            fine_tune_slider.isHidden = false
            glide_rate_knob.isHidden = false
            pitch_range_slider.isHidden = false
            drift_amount_knob.isHidden = false
            gate_popup.isHidden = false
            kb_mode_popup.isHidden = false
            noise_circuit_popup.isHidden = false
            master_volume_knob.isHidden = false
            globTuningLabel.isHidden = false
            globKeyboardLabel.isHidden = false
            globNoiseLabel.isHidden = false
            globOutputLabel.isHidden = false
            globTuningKBDivider.isHidden = false
            globKBNoiseOutputDivider.isHidden = false
            globNoiseOutputDivider.isHidden = false
            globVikingLogo.isHidden = false
            globBlamsoftLogo.isHidden = false
        }
        
    }
    
    override open func viewWillAppear(_ animated: Bool) {
        viewDidLayoutSubviews()
    }
    
    override open func viewDidLayoutSubviews() {
        // Mode Buttons
        let offset1 = 0.5*(1.0 - 7.0/6.7)*view.frame.size.height
        let offset2 = 0.5*modButton.frame.size.height
        modButton.frame.size.width = view.frame.width/9.5
        modButton.frame.size.height = 0.5*modButton.frame.size.width
        modButton.frame.origin.x = 0.004*view.frame.width
        modButton.frame.origin.y = offset1 + 1*view.frame.size.height/6.7 - offset2
        
        oscButton.frame.size.width = view.frame.width/9.5
        oscButton.frame.size.height = 0.5*modButton.frame.size.width
        oscButton.frame.origin.x = 0.004*view.frame.width
        oscButton.frame.origin.y = offset1 + 2*view.frame.size.height/6.7 - offset2
        
        mixButton.frame.size.width = view.frame.width/9.5
        mixButton.frame.size.height = 0.5*modButton.frame.size.width
        mixButton.frame.origin.x = 0.004*view.frame.width
        mixButton.frame.origin.y = offset1 + 3*view.frame.size.height/6.7 - offset2
        
        filtButton.frame.size.width = view.frame.width/9.5
        filtButton.frame.size.height = 0.5*modButton.frame.size.width
        filtButton.frame.origin.x = 0.004*view.frame.width
        filtButton.frame.origin.y = offset1 + 4*view.frame.size.height/6.7 - offset2
        
        envButton.frame.size.width = view.frame.width/9.5
        envButton.frame.size.height = 0.5*modButton.frame.size.width
        envButton.frame.origin.x = 0.004*view.frame.width
        envButton.frame.origin.y = offset1 + 5*view.frame.size.height/6.7 - offset2
        
        globButton.frame.size.width = view.frame.width/9.5
        globButton.frame.size.height = 0.5*modButton.frame.size.width
        globButton.frame.origin.x = 0.004*view.frame.width
        globButton.frame.origin.y = offset1 + 6*view.frame.size.height/6.7 - offset2
        
        // Mode Divider
        modeDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        modeDivider.frame.size.height = 0.9*view.frame.size.height
        modeDivider.frame.origin.x = globButton.frame.origin.x + globButton.frame.size.width + 0.002*view.frame.width
        modeDivider.frame.origin.y = (view.frame.size.height - modeDivider.frame.size.height)/2
        
        // ************** Modulation Page
        
        // LFO Label
        lfoLabel.frame.size.width = view.frame.width/6
        lfoLabel.frame.size.height = 0.15*lfoLabel.frame.size.width
        lfoLabel.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        lfoLabel.frame.origin.y = 0.05*view.frame.size.height
        lfoLabel.font = UIFont(name: "Avenir", size: lfoLabel.frame.size.width/7)
        
        // LFO Controls
        lfo_sync_popup.frame.size.width = view.frame.width/7.5
        lfo_sync_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        lfo_sync_popup.frame.origin.x = 0.211*view.frame.width - lfo_sync_popup.frame.size.width/2
        lfo_sync_popup.frame.origin.y = view.frame.size.height/2 - lfo_sync_popup.frame.size.height/2 - 0.22*view.frame.size.height
        
        lfoRateKnob.frame.size.width = view.frame.width/7.5
        lfoRateKnob.frame.size.height = 1.6*lfoRateKnob.frame.size.width
        lfoRateKnob.frame.origin.x = 0.211*view.frame.width - lfoRateKnob.frame.size.width/2
        lfoRateKnob.frame.origin.y = view.frame.size.height/2 - lfoRateKnob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // LFO MW Divider
        modLFOMWDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        modLFOMWDivider.frame.size.height = 0.9*view.frame.size.height
        modLFOMWDivider.frame.origin.x = modeDivider.frame.origin.x + 0.2*view.frame.width
        modLFOMWDivider.frame.origin.y = (view.frame.size.height - modLFOMWDivider.frame.size.height)/2
        
        // Mod Wheel Bus Label
        mwBusLabel.frame.size.width = 2*view.frame.width/6
        mwBusLabel.frame.size.height = 0.15*mwBusLabel.frame.size.width/2
        mwBusLabel.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.01*view.frame.width
        mwBusLabel.frame.origin.y = 0.05*view.frame.size.height
        mwBusLabel.font = UIFont(name: "Avenir", size: mwBusLabel.frame.size.width/7/2)
        
        // MW Bus Controls
        mw_source_popup.frame.size.width = view.frame.width/7.5
        mw_source_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        mw_source_popup.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.095*view.frame.width - 1.0*mw_source_popup.frame.size.width/2
        mw_source_popup.frame.origin.y = 0.5*view.frame.height - mw_source_popup.frame.size.height/2 - 0.25*view.frame.height
        
        mw_destination_popup.frame.size.width = view.frame.width/7.5
        mw_destination_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        mw_destination_popup.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.095*view.frame.width - 1.0*mw_destination_popup.frame.size.width/2
        mw_destination_popup.frame.origin.y = mw_source_popup.frame.origin.y + 0.25*view.frame.height
        
        mw_shaping_popup.frame.size.width = view.frame.width/7.5
        mw_shaping_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        mw_shaping_popup.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.095*view.frame.width - 1.0*mw_shaping_popup.frame.size.width/2
        mw_shaping_popup.frame.origin.y = mw_destination_popup.frame.origin.y + 0.25*view.frame.height
        
        mw_amount_knob.frame.size.width = view.frame.width/7.5
        mw_amount_knob.frame.size.height = 1.6*mw_amount_knob.frame.size.width
        mw_amount_knob.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.095*view.frame.width + 1.2*mw_amount_knob.frame.size.width/2
        mw_amount_knob.frame.origin.y = view.frame.size.height/2 - mw_amount_knob.frame.size.height/2 + 0.2*view.frame.size.height

        // MW On Divider
        modMWOnDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        modMWOnDivider.frame.size.height = 0.9*view.frame.size.height
        modMWOnDivider.frame.origin.x = modLFOMWDivider.frame.origin.x + 0.33*view.frame.width
        modMWOnDivider.frame.origin.y = (view.frame.size.height - modMWOnDivider.frame.size.height)/2
        
        // On Bus Label
        onBusLabel.frame.size.width = 2*view.frame.width/6
        onBusLabel.frame.size.height = 0.15*onBusLabel.frame.size.width/2
        onBusLabel.frame.origin.x = modMWOnDivider.frame.origin.x + 0.01*view.frame.width
        onBusLabel.frame.origin.y = 0.05*view.frame.size.height
        onBusLabel.font = UIFont(name: "Avenir", size: onBusLabel.frame.size.width/7/2)
        
        // On Bus Controls
        on_source_popup.frame.size.width = view.frame.width/7.5
        on_source_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        on_source_popup.frame.origin.x = modMWOnDivider.frame.origin.x + 0.095*view.frame.width - 1.0*on_source_popup.frame.size.width/2
        on_source_popup.frame.origin.y = 0.5*view.frame.height - on_source_popup.frame.size.height/2 - 0.25*view.frame.height
        
        on_destination_popup.frame.size.width = view.frame.width/7.5
        on_destination_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        on_destination_popup.frame.origin.x = modMWOnDivider.frame.origin.x + 0.095*view.frame.width - 1.0*on_destination_popup.frame.size.width/2
        on_destination_popup.frame.origin.y = on_source_popup.frame.origin.y + 0.25*view.frame.height
        
        on_shaping_popup.frame.size.width = view.frame.width/7.5
        on_shaping_popup.frame.size.height = 0.65*lfo_sync_popup.frame.size.width
        on_shaping_popup.frame.origin.x = modMWOnDivider.frame.origin.x + 0.095*view.frame.width - 1.0*on_shaping_popup.frame.size.width/2
        on_shaping_popup.frame.origin.y = on_destination_popup.frame.origin.y + 0.25*view.frame.height
        
        on_amount_knob.frame.size.width = view.frame.width/7.5
        on_amount_knob.frame.size.height = 1.6*on_amount_knob.frame.size.width
        on_amount_knob.frame.origin.x = modMWOnDivider.frame.origin.x + 0.095*view.frame.width + 1.2*on_amount_knob.frame.size.width/2
        on_amount_knob.frame.origin.y = view.frame.size.height/2 - on_amount_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Viking Logo
        modVikingLogo.frame.size.width = 0.09*view.frame.width
        modVikingLogo.frame.size.height = oscVikingLogo.frame.size.width
        let offset3 = modMWOnDivider.frame.origin.x + 0.095*view.frame.width
        let offset4 = 2.2*on_amount_knob.frame.size.width/2 - modVikingLogo.frame.size.width/2
        modVikingLogo.frame.origin.x = offset3 + offset4
        modVikingLogo.frame.origin.y = 1*view.frame.size.height/7 - 0.2*view.frame.size.height/6
        
        // Blamsoft Logo
        modBlamsoftLogo.frame.size.width = 0.02*view.frame.width
        modBlamsoftLogo.frame.size.height = 10*modBlamsoftLogo.frame.size.width
        modBlamsoftLogo.frame.origin.x = 0.97*view.frame.width
        modBlamsoftLogo.frame.origin.y = 1*view.frame.size.height/2 - modBlamsoftLogo.frame.size.height/2
       
        // ************** Oscillator Page
        
        // Osc 1 Label
        osc1Label.frame.size.width = view.frame.width/6
        osc1Label.frame.size.height = 0.15*osc1Label.frame.size.width
        osc1Label.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        osc1Label.frame.origin.y = 0.05*view.frame.size.height
        let osc1LabelFont = UIFont(name: "Avenir", size: osc1Label.frame.size.width/7)
        osc1Label.font = osc1LabelFont
        
        // Osc 1 Controls
        osc1_octave_slider.frame.size.width = view.frame.width/7.5
        osc1_octave_slider.frame.size.height = 0.85*osc1_octave_slider.frame.size.width
        osc1_octave_slider.frame.origin.x = 0.198*view.frame.width - osc1_octave_slider.frame.size.width/2
        osc1_octave_slider.frame.origin.y = view.frame.size.height/2 - osc1_octave_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        osc1_wave_knob.frame.size.width = view.frame.width/7.5
        osc1_wave_knob.frame.size.height = 1.6*osc1_wave_knob.frame.size.width
        osc1_wave_knob.frame.origin.x = 0.198*view.frame.width - osc1_wave_knob.frame.size.width/2
        osc1_wave_knob.frame.origin.y = view.frame.size.height/2 - osc1_wave_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc 1-2 Divider
        osc12Divider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        osc12Divider.frame.size.height = 0.9*view.frame.size.height
        osc12Divider.frame.origin.x = 0.282*view.frame.width
        osc12Divider.frame.origin.y = (view.frame.size.height - osc12Divider.frame.size.height)/2
        
        // Osc 2 Label
        osc2Label.frame.size.width = view.frame.width/6
        osc2Label.frame.size.height = 0.15*osc2Label.frame.size.width
        osc2Label.frame.origin.x = osc12Divider.frame.origin.x + 0.01*view.frame.width
        osc2Label.frame.origin.y = 0.05*view.frame.size.height
        let osc2LabelFont = UIFont(name: "Avenir", size: osc2Label.frame.size.width/7)
        osc2Label.font = osc2LabelFont
        
        // Osc 2 Controls
        osc2_octave_slider.frame.size.width = view.frame.width/7.5
        osc2_octave_slider.frame.size.height = 0.85*osc1_octave_slider.frame.size.width
        osc2_octave_slider.frame.origin.x = 0.36*view.frame.width - 1.02*osc1_octave_slider.frame.size.width/2
        osc2_octave_slider.frame.origin.y = view.frame.size.height/2 - osc1_octave_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        osc2_wave_knob.frame.size.width = view.frame.width/7.5
        osc2_wave_knob.frame.size.height = 1.6*osc2_wave_knob.frame.size.width
        osc2_wave_knob.frame.origin.x = 0.36*view.frame.width - 1.02*osc1_octave_slider.frame.size.width/2
        osc2_wave_knob.frame.origin.y = view.frame.size.height/2 - osc2_wave_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        osc2_freq_semitones_button.frame.size.width = 0.08*view.frame.width
        osc2_freq_semitones_button.frame.size.height = 0.8*oscButton.frame.size.height
        
        let view_frame_width = view.frame.width
        let osc2_octave_slider_frame_size_width = osc2_octave_slider.frame.size.width
        
        osc2_freq_semitones_button.frame.size.width = 0.08*view.frame.width
        osc2_freq_semitones_button.frame.size.height = 0.8*oscButton.frame.size.height
        let osc2_freq_semitones_button_frame_size_width = osc2_freq_semitones_button.frame.size.width
        osc2_freq_semitones_button.frame.origin.x = 0.361*view_frame_width + (2.02/2)*osc2_octave_slider_frame_size_width - osc2_freq_semitones_button_frame_size_width/2
        osc2_freq_semitones_button.frame.origin.y = osc2_octave_slider.frame.origin.y + osc2_octave_slider.frame.size.height/2 - osc2_freq_semitones_button.frame.size.height/2 - 0.195*osc2_octave_slider.frame.size.height
        
        osc2_freq_sensitivity_button.frame.size.width = 0.08*view.frame.width
        osc2_freq_sensitivity_button.frame.size.height = 0.8*oscButton.frame.size.height
        let osc2_freq_sensitivity_button_frame_size_width = osc2_freq_sensitivity_button.frame.size.width
        osc2_freq_sensitivity_button.frame.origin.x = 0.361*view_frame_width + (2.02/2)*osc2_octave_slider_frame_size_width - osc2_freq_sensitivity_button_frame_size_width/2
        osc2_freq_sensitivity_button.frame.origin.y = osc2_octave_slider.frame.origin.y + osc2_octave_slider.frame.size.height/2 - osc2_freq_semitones_button.frame.size.height/2 + 0.195*osc2_octave_slider.frame.size.height
        
        osc2FrequencyKnob.frame.size.width = view.frame.width/7.5
        osc2FrequencyKnob.frame.size.height = 1.6*osc2FrequencyKnob.frame.size.width
        osc2FrequencyKnob.frame.origin.x = 0.361*view.frame.width + 1.02*osc2FrequencyKnob.frame.size.width/2
        osc2FrequencyKnob.frame.origin.y = view.frame.size.height/2 - osc2FrequencyKnob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc 2-3 Divider
        osc23Divider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        osc23Divider.frame.size.height = 0.89*view.frame.size.height
        osc23Divider.frame.origin.x = 0.57*view.frame.width
        osc23Divider.frame.origin.y = (view.frame.size.height - osc23Divider.frame.size.height)/2
        
        // Osc 3 Label
        osc3Label.frame.size.width = view.frame.width/6
        osc3Label.frame.size.height = 0.15*osc3Label.frame.size.width
        osc3Label.frame.origin.x = osc23Divider.frame.origin.x + 0.01*view.frame.width
        osc3Label.frame.origin.y = 0.05*view.frame.size.height
        let osc3LabelFont = UIFont(name: "Avenir", size: osc3Label.frame.size.width/7)
        osc3Label.font = osc3LabelFont
        
        // Osc 3 Controls
        osc3_octave_slider.frame.size.width = view.frame.width/7.5
        osc3_octave_slider.frame.size.height = 0.85*osc3_octave_slider.frame.size.width
        osc3_octave_slider.frame.origin.x = 0.647*view.frame.width - 1.02*osc3_octave_slider.frame.size.width/2
        osc3_octave_slider.frame.origin.y = view.frame.size.height/2 - osc3_octave_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        osc3_wave_knob.frame.size.width = view.frame.width/7.5
        osc3_wave_knob.frame.size.height = 1.6*osc3_wave_knob.frame.size.width
        osc3_wave_knob.frame.origin.x = 0.647*view.frame.width - 1.02*osc3_octave_slider.frame.size.width/2
        osc3_wave_knob.frame.origin.y = view.frame.size.height/2 - osc3_wave_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        let osc3_octave_slider_frame_size_width = osc3_octave_slider.frame.size.width
        
        osc3_freq_semitones_button.frame.size.width = 0.08*view.frame.width
        osc3_freq_semitones_button.frame.size.height = 0.8*oscButton.frame.size.height
        let osc3_freq_semitones_button_frame_size_width = osc3_freq_semitones_button.frame.size.width
        osc3_freq_semitones_button.frame.origin.x = 0.648*view_frame_width + (2.02/2)*osc3_octave_slider_frame_size_width - osc3_freq_semitones_button_frame_size_width/2
        osc3_freq_semitones_button.frame.origin.y = osc3_octave_slider.frame.origin.y + osc3_octave_slider.frame.size.height/2 - osc3_freq_semitones_button.frame.size.height/2 - 0.195*osc3_octave_slider.frame.size.height
        
        osc3_freq_sensitivity_button.frame.size.width = 0.08*view.frame.width
        osc3_freq_sensitivity_button.frame.size.height = 0.8*oscButton.frame.size.height
        let osc3_freq_sensitivity_button_frame_size_width = osc3_freq_sensitivity_button.frame.size.width
        osc3_freq_sensitivity_button.frame.origin.x = 0.648*view_frame_width + (2.02/2)*osc3_octave_slider_frame_size_width - osc3_freq_sensitivity_button_frame_size_width/2
        osc3_freq_sensitivity_button.frame.origin.y = osc3_octave_slider.frame.origin.y + osc3_octave_slider.frame.size.height/2 - osc3_freq_semitones_button.frame.size.height/2 + 0.195*osc3_octave_slider.frame.size.height
        
        osc3FrequencyKnob.frame.size.width = view.frame.width/7.5
        osc3FrequencyKnob.frame.size.height = 1.6*osc3FrequencyKnob.frame.size.width
        osc3FrequencyKnob.frame.origin.x = 0.648*view.frame.width + 1.02*osc3_octave_slider.frame.size.width/2
        osc3FrequencyKnob.frame.origin.y = view.frame.size.height/2 - osc3FrequencyKnob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc Buttons
        one_two_sync_button.frame.size.width = view.frame.width/7.5
        one_two_sync_button.frame.size.height = 0.8*oscButton.frame.size.height
        one_two_sync_button.frame.origin.x = view.frame.width - one_two_sync_button.frame.size.width - 0.006*view.frame.width
        one_two_sync_button.frame.origin.y = 3*view.frame.size.height/7 - 0.5*view.frame.size.height/6
        
        three_one_fm_button.frame.size.width = view.frame.width/7.5
        three_one_fm_button.frame.size.height = 0.8*oscButton.frame.size.height
        three_one_fm_button.frame.origin.x = view.frame.width - three_one_fm_button.frame.size.width - 0.006*view.frame.width
        three_one_fm_button.frame.origin.y = 4*view.frame.size.height/7 - 0.5*view.frame.size.height/6
        
        three_kb_control_button.frame.size.width = view.frame.width/7.5
        three_kb_control_button.frame.size.height = 0.8*oscButton.frame.size.height
        three_kb_control_button.frame.origin.x = view.frame.width - three_kb_control_button.frame.size.width - 0.006*view.frame.width
        three_kb_control_button.frame.origin.y = 5*view.frame.size.height/7 - 0.5*view.frame.size.height/6
        
        three_frequency_button.frame.size.width = view.frame.width/7.5
        three_frequency_button.frame.size.height = 0.8*oscButton.frame.size.height
        three_frequency_button.frame.origin.x = view.frame.width - three_frequency_button.frame.size.width - 0.006*view.frame.width
        three_frequency_button.frame.origin.y = 6*view.frame.size.height/7 - 0.5*view.frame.size.height/6
        
        // Buttons Divider
        oscButtonsDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        oscButtonsDivider.frame.size.height = 0.9*view.frame.size.height
        oscButtonsDivider.frame.origin.x = three_frequency_button.frame.origin.x - 0.002*view.frame.width
        oscButtonsDivider.frame.origin.y = (view.frame.size.height - oscButtonsDivider.frame.size.height)/2
        
        // Viking Logo
        oscVikingLogo.frame.size.width = 0.09*view.frame.width
        oscVikingLogo.frame.size.height = oscVikingLogo.frame.size.width
        oscVikingLogo.frame.origin.x = three_kb_control_button.frame.origin.x + three_kb_control_button.frame.width/2 - oscVikingLogo.frame.size.width/2
        oscVikingLogo.frame.origin.y = 1*view.frame.size.height/7 - 0.5*view.frame.size.height/6
        
        // ************** Mix Page
        
        // Osc 1 Label
        mixOsc1Label.frame.size.width = view.frame.width/6
        mixOsc1Label.frame.size.height = 0.15*mixOsc1Label.frame.size.width
        mixOsc1Label.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        mixOsc1Label.frame.origin.y = 0.05*view.frame.size.height
        mixOsc1Label.font = UIFont(name: "Avenir", size: mixOsc1Label.frame.size.width/7)
        
        // Osc 1 Controls
        osc1_on_button.frame.size.width = 0.08*view.frame.width
        osc1_on_button.frame.size.height = three_frequency_button.frame.size.height
        osc1_on_button.frame.origin.x = modeDivider.frame.origin.x - osc1_on_button.frame.size.width/2 + 0.107*view.frame.width
        osc1_on_button.frame.origin.y = 3*view.frame.size.height/7 - 1.0*view.frame.size.height/6
        
        osc1_mix_knob.frame.size.width = view.frame.width/7.5
        osc1_mix_knob.frame.size.height = 1.6*osc1_mix_knob.frame.size.width
        osc1_mix_knob.frame.origin.x = modeDivider.frame.origin.x - osc1_mix_knob.frame.size.width/2 + 0.107*view.frame.width
        osc1_mix_knob.frame.origin.y = view.frame.size.height/2 - osc1_mix_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc 1-2 Divider
        mixOsc12Divider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        mixOsc12Divider.frame.size.height = 0.9*view.frame.size.height
        mixOsc12Divider.frame.origin.x = modeDivider.frame.origin.x + 0.215*view.frame.width
        mixOsc12Divider.frame.origin.y = (view.frame.size.height - mixOsc12Divider.frame.size.height)/2
        
        // Osc 2 Label
        mixOsc2Label.frame.size.width = view.frame.width/6
        mixOsc2Label.frame.size.height = 0.15*mixOsc2Label.frame.size.width
        mixOsc2Label.frame.origin.x = mixOsc12Divider.frame.origin.x + 0.01*view.frame.width
        mixOsc2Label.frame.origin.y = 0.05*view.frame.size.height
        mixOsc2Label.font = UIFont(name: "Avenir", size: mixOsc2Label.frame.size.width/7)
        
        // Osc 2 Controls
        osc2_on_button.frame.size.width = 0.08*view.frame.width
        osc2_on_button.frame.size.height = three_frequency_button.frame.size.height
        osc2_on_button.frame.origin.x = mixOsc12Divider.frame.origin.x - osc2_on_button.frame.size.width/2 + 0.107*view.frame.width
        osc2_on_button.frame.origin.y = 3*view.frame.size.height/7 - 1.0*view.frame.size.height/6
        
        osc2_mix_knob.frame.size.width = view.frame.width/7.5
        osc2_mix_knob.frame.size.height = 1.6*osc2_mix_knob.frame.size.width
        osc2_mix_knob.frame.origin.x = mixOsc12Divider.frame.origin.x - osc2_mix_knob.frame.size.width/2 + 0.107*view.frame.width
        osc2_mix_knob.frame.origin.y = view.frame.size.height/2 - osc2_mix_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc 2-3 Divider
        mixOsc23Divider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        mixOsc23Divider.frame.size.height = 0.9*view.frame.size.height
        mixOsc23Divider.frame.origin.x = mixOsc12Divider.frame.origin.x + 0.215*view.frame.width
        mixOsc23Divider.frame.origin.y = (view.frame.size.height - mixOsc23Divider.frame.size.height)/2
        
        // Osc 3 Label
        mixOsc3Label.frame.size.width = view.frame.width/6
        mixOsc3Label.frame.size.height = 0.15*mixOsc3Label.frame.size.width
        mixOsc3Label.frame.origin.x = mixOsc23Divider.frame.origin.x + 0.01*view.frame.width
        mixOsc3Label.frame.origin.y = 0.05*view.frame.size.height
        mixOsc3Label.font = UIFont(name: "Avenir", size: mixOsc3Label.frame.size.width/7)
        
        // Osc 3 Controls
        osc3_on_button.frame.size.width = 0.08*view.frame.width
        osc3_on_button.frame.size.height = three_frequency_button.frame.size.height
        osc3_on_button.frame.origin.x = mixOsc23Divider.frame.origin.x - osc3_on_button.frame.size.width/2 + 0.107*view.frame.width
        osc3_on_button.frame.origin.y = 3*view.frame.size.height/7 - 1.0*view.frame.size.height/6
        
        osc3_mix_knob.frame.size.width = view.frame.width/7.5
        osc3_mix_knob.frame.size.height = 1.6*osc2_mix_knob.frame.size.width
        osc3_mix_knob.frame.origin.x = mixOsc23Divider.frame.origin.x - osc3_mix_knob.frame.size.width/2 + 0.107*view.frame.width
        osc3_mix_knob.frame.origin.y = view.frame.size.height/2 - osc2_mix_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Osc 3-Noise Divider
        mixOsc3NoiseDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        mixOsc3NoiseDivider.frame.size.height = 0.9*view.frame.size.height
        mixOsc3NoiseDivider.frame.origin.x = mixOsc23Divider.frame.origin.x + 0.215*view.frame.width
        mixOsc3NoiseDivider.frame.origin.y = (view.frame.size.height - mixOsc3NoiseDivider.frame.size.height)/2
        
        // Noise Label
        mixNoiseLabel.frame.size.width = view.frame.width/6
        mixNoiseLabel.frame.size.height = 0.15*mixNoiseLabel.frame.size.width
        mixNoiseLabel.frame.origin.x = mixOsc3NoiseDivider.frame.origin.x + 0.01*view.frame.width
        mixNoiseLabel.frame.origin.y = 0.05*view.frame.size.height
        mixNoiseLabel.font = UIFont(name: "Avenir", size: mixNoiseLabel.frame.size.width/7)
        
        // Noise Controls
        noise_on_button.frame.size.width = 0.08*view.frame.width
        noise_on_button.frame.size.height = three_frequency_button.frame.size.height
        noise_on_button.frame.origin.x = mixOsc3NoiseDivider.frame.origin.x - noise_on_button.frame.size.width/2 + 0.107*view.frame.width
        noise_on_button.frame.origin.y = 3*view.frame.size.height/7 - 1.0*view.frame.size.height/6
        
        noise_mix_knob.frame.size.width = view.frame.width/7.5
        noise_mix_knob.frame.size.height = 1.6*osc2_mix_knob.frame.size.width
        noise_mix_knob.frame.origin.x = mixOsc3NoiseDivider.frame.origin.x - noise_mix_knob.frame.size.width/2 + 0.107*view.frame.width
        noise_mix_knob.frame.origin.y = view.frame.size.height/2 - noise_mix_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Blamsoft Logo
        mixBlamsoftLogo.frame.size.width = 0.02*view.frame.width
        mixBlamsoftLogo.frame.size.height = 10*mixBlamsoftLogo.frame.size.width
        mixBlamsoftLogo.frame.origin.x = 0.97*view.frame.width
        mixBlamsoftLogo.frame.origin.y = 1*view.frame.size.height/2 - mixBlamsoftLogo.frame.size.height/2
        
        // ************** Filter Page
    
        // Knobs and Sliders
        resonance_slider.frame.size.width = view.frame.width/7.5
        resonance_slider.frame.size.height = 0.85*resonance_slider.frame.size.width
        resonance_slider.frame.origin.x = 0.192*view.frame.width - resonance_slider.frame.size.width/2
        resonance_slider.frame.origin.y = view.frame.size.height/2 - resonance_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        cutoff_knob.frame.size.width = view.frame.width/7.5
        cutoff_knob.frame.size.height = 1.6*cutoff_knob.frame.size.width
        cutoff_knob.frame.origin.x = 0.192*view.frame.width - cutoff_knob.frame.size.width/2
        cutoff_knob.frame.origin.y = view.frame.size.height/2 - cutoff_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        kb_cont_amount_slider.frame.size.width = view.frame.width/7.5
        kb_cont_amount_slider.frame.size.height = 0.85*kb_cont_amount_slider.frame.size.width
        kb_cont_amount_slider.frame.origin.x = 0.32*view.frame.width - kb_cont_amount_slider.frame.size.width/2
        kb_cont_amount_slider.frame.origin.y = view.frame.size.height/2 - kb_cont_amount_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        spacing_knob.frame.size.width = view.frame.width/7.5
        spacing_knob.frame.size.height = 1.6*cutoff_knob.frame.size.width
        spacing_knob.frame.origin.x = 0.32*view.frame.width - spacing_knob.frame.size.width/2
        spacing_knob.frame.origin.y = view.frame.size.height/2 - spacing_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        mode_popup.frame.size.width = view.frame.width/7.5
        mode_popup.frame.size.height = 0.65*mode_popup.frame.size.width
        mode_popup.frame.origin.x = 0.455*view.frame.width - 1.02*mode_popup.frame.size.width/2
        mode_popup.frame.origin.y = 0.5*view.frame.height - mode_popup.frame.size.height/2 - 0.3*view.frame.height
        
        filter_circuit_popup.frame.size.width = view.frame.width/7.5
        filter_circuit_popup.frame.size.height = 0.65*filter_circuit_popup.frame.size.width
        filter_circuit_popup.frame.origin.x = 0.455*view.frame.width - 1.02*filter_circuit_popup.frame.size.width/2
        filter_circuit_popup.frame.origin.y = mode_popup.frame.origin.y + 0.2*view.frame.height
        
        hp_poles_popup.frame.size.width = view.frame.width/7.5
        hp_poles_popup.frame.size.height = 0.65*hp_poles_popup.frame.size.width
        hp_poles_popup.frame.origin.x = 0.455*view.frame.width - 1.02*hp_poles_popup.frame.size.width/2
        hp_poles_popup.frame.origin.y = filter_circuit_popup.frame.origin.y + 0.2*view.frame.height
        
        lp_poles_popup.frame.size.width = view.frame.width/7.5
        lp_poles_popup.frame.size.height = 0.65*lp_poles_popup.frame.size.width
        lp_poles_popup.frame.origin.x = 0.455*view.frame.width - 1.02*lp_poles_popup.frame.size.width/2
        lp_poles_popup.frame.origin.y = hp_poles_popup.frame.origin.y + 0.2*view.frame.height
        
        filtBodeView.frame.size.width = 0.45*view.frame.width
        filtBodeView.frame.size.height = 0.75*view.frame.height
        filtBodeView.frame.origin.x = 0.515*view.frame.width
        filtBodeView.frame.origin.y = view.frame.height/2 - 0.48*filtBodeView.frame.size.height
        
        // Blamsoft Logo
        filtBlamsoftLogo.frame.size.width = 0.02*view.frame.width
        filtBlamsoftLogo.frame.size.height = 10*filtBlamsoftLogo.frame.size.width
        filtBlamsoftLogo.frame.origin.x = 0.97*view.frame.width
        filtBlamsoftLogo.frame.origin.y = 1*view.frame.size.height/2 - 0.5*filtBlamsoftLogo.frame.size.height
        
        // ************** Envelope Page
        
        // Divider
        envFiltAmpDivider.frame.size.width = 0.84*view.frame.size.width
        envFiltAmpDivider.frame.size.height = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        envFiltAmpDivider.frame.origin.x = modeDivider.frame.origin.x
        envFiltAmpDivider.frame.origin.y = view.frame.size.height/2
        
        // Filter
        envFilterLabel.frame.size.width = view.frame.width/6
        envFilterLabel.frame.size.height = 0.15*envFilterLabel.frame.size.width
        envFilterLabel.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        envFilterLabel.frame.origin.y = 0.05*view.frame.size.height
        envFilterLabel.font = UIFont(name: "Avenir", size: envFilterLabel.frame.size.width/7)
        
        filter_attack_knob.frame.size.width = view.frame.width/7.5
        filter_attack_knob.frame.size.height = 1.6*filter_attack_knob.frame.size.width
        filter_attack_knob.frame.origin.x = 0.22*view.frame.width - filter_attack_knob.frame.size.width/2
        filter_attack_knob.frame.origin.y = view.frame.size.height/2 - filter_attack_knob.frame.size.height/2 - 0.205*view.frame.size.height
        
        filter_decay_knob.frame.size.width = view.frame.width/7.5
        filter_decay_knob.frame.size.height = 1.6*filter_decay_knob.frame.size.width
        filter_decay_knob.frame.origin.x = filter_attack_knob.frame.origin.x + 0.155*view.frame.width
        filter_decay_knob.frame.origin.y = view.frame.size.height/2 - filter_decay_knob.frame.size.height/2 - 0.205*view.frame.size.height
        
        filter_sustain_knob.frame.size.width = view.frame.width/7.5
        filter_sustain_knob.frame.size.height = 1.6*filter_sustain_knob.frame.size.width
        filter_sustain_knob.frame.origin.x = filter_decay_knob.frame.origin.x + 0.155*view.frame.width
        filter_sustain_knob.frame.origin.y = view.frame.size.height/2 - filter_sustain_knob.frame.size.height/2 - 0.205*view.frame.size.height
        
        filter_release_knob.frame.size.width = view.frame.width/7.5
        filter_release_knob.frame.size.height = 1.6*filter_release_knob.frame.size.width
        filter_release_knob.frame.origin.x = filter_sustain_knob.frame.origin.x + 0.155*view.frame.width
        filter_release_knob.frame.origin.y = view.frame.size.height/2 - filter_release_knob.frame.size.height/2 - 0.205*view.frame.size.height
        
        filter_amount_knob.frame.size.width = view.frame.width/7.5
        filter_amount_knob.frame.size.height = 1.6*filter_amount_knob.frame.size.width
        filter_amount_knob.frame.origin.x = filter_release_knob.frame.origin.x + 0.155*view.frame.width
        filter_amount_knob.frame.origin.y = view.frame.size.height/2 - filter_amount_knob.frame.size.height/2 - 0.205*view.frame.size.height
        
        // Amp
        envAmpLabel.frame.size.width = view.frame.width/6
        envAmpLabel.frame.size.height = 0.15*envAmpLabel.frame.size.width
        envAmpLabel.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        envAmpLabel.frame.origin.y = 0.51*view.frame.size.height
        envAmpLabel.font = UIFont(name: "Avenir", size: envAmpLabel.frame.size.width/7)
        
        volume_attack_knob.frame.size.width = view.frame.width/7.5
        volume_attack_knob.frame.size.height = 1.6*volume_attack_knob.frame.size.width
        volume_attack_knob.frame.origin.x = filter_attack_knob.frame.origin.x + 0.155*view.frame.width/2
        volume_attack_knob.frame.origin.y = view.frame.size.height/2 - volume_attack_knob.frame.size.height/2 + 0.205*view.frame.size.height
        
        volume_decay_knob.frame.size.width = view.frame.width/7.5
        volume_decay_knob.frame.size.height = 1.6*volume_decay_knob.frame.size.width
        volume_decay_knob.frame.origin.x = volume_attack_knob.frame.origin.x + 0.155*view.frame.width
        volume_decay_knob.frame.origin.y = view.frame.size.height/2 - volume_decay_knob.frame.size.height/2 + 0.205*view.frame.size.height
        
        volume_sustain_knob.frame.size.width = view.frame.width/7.5
        volume_sustain_knob.frame.size.height = 1.6*volume_sustain_knob.frame.size.width
        volume_sustain_knob.frame.origin.x = volume_decay_knob.frame.origin.x + 0.155*view.frame.width
        volume_sustain_knob.frame.origin.y = view.frame.size.height/2 - volume_sustain_knob.frame.size.height/2 + 0.205*view.frame.size.height
        
        volume_release_knob.frame.size.width = view.frame.width/7.5
        volume_release_knob.frame.size.height = 1.6*volume_release_knob.frame.size.width
        volume_release_knob.frame.origin.x = volume_sustain_knob.frame.origin.x + 0.155*view.frame.width
        volume_release_knob.frame.origin.y = view.frame.size.height/2 - volume_release_knob.frame.size.height/2 + 0.205*view.frame.size.height
        
        // Blamsoft Logo
        envBlamsoftLogo.frame.size.width = 0.02*view.frame.width
        envBlamsoftLogo.frame.size.height = 10*envBlamsoftLogo.frame.size.width
        envBlamsoftLogo.frame.origin.x = 0.97*view.frame.width
        envBlamsoftLogo.frame.origin.y = 1*view.frame.size.height/2 - envBlamsoftLogo.frame.size.height/2
        
        // Viking Logo
        envVikingLogo.frame.size.width = 0.09*view.frame.width
        envVikingLogo.frame.size.height = envVikingLogo.frame.size.width
        envVikingLogo.frame.origin.x = volume_release_knob.frame.origin.x + 0.142*view.frame.width
        envVikingLogo.frame.origin.y = view.frame.size.height/2 - envVikingLogo.frame.size.height/2 + 0.18*view.frame.size.height
        
        // ************** Global Page
        
        // Tuning Label
        globTuningLabel.frame.size.width = view.frame.width/6
        globTuningLabel.frame.size.height = 0.2*globTuningLabel.frame.size.width
        globTuningLabel.frame.origin.x = modeDivider.frame.origin.x + 0.01*view.frame.width
        globTuningLabel.frame.origin.y = 0.05*view.frame.size.height
        globTuningLabel.font = UIFont(name: "Avenir", size: globTuningLabel.frame.size.width/7)
        
        // Tuning/Keyboard Divider
        globTuningKBDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        globTuningKBDivider.frame.size.height = 0.9*view.frame.size.height
        globTuningKBDivider.frame.origin.x = modeDivider.frame.origin.x + 0.37*view.frame.width
        globTuningKBDivider.frame.origin.y = (view.frame.size.height - globTuningKBDivider.frame.size.height)/2
        
        // Keyboard/Noise Divider
        globKBNoiseOutputDivider.frame.size.width = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        globKBNoiseOutputDivider.frame.size.height = 0.9*view.frame.size.height
        globKBNoiseOutputDivider.frame.origin.x = modeDivider.frame.origin.x + 0.6*view.frame.width
        globKBNoiseOutputDivider.frame.origin.y = (view.frame.size.height - globKBNoiseOutputDivider.frame.size.height)/2
        
        // Knobs and Sliders
        fine_tune_slider.frame.size.width = view.frame.width/7.5
        fine_tune_slider.frame.size.height = 0.85*fine_tune_slider.frame.size.width
        fine_tune_slider.frame.origin.x = modeDivider.frame.origin.x + 0.3*(globTuningKBDivider.frame.origin.x - modeDivider.frame.origin.x) - fine_tune_slider.frame.size.width/2
        fine_tune_slider.frame.origin.y = view.frame.size.height/2 - fine_tune_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        glide_rate_knob.frame.size.width = view.frame.width/7.5
        glide_rate_knob.frame.size.height = 1.6*glide_rate_knob.frame.size.width
        glide_rate_knob.frame.origin.x = modeDivider.frame.origin.x + 0.3*(globTuningKBDivider.frame.origin.x - modeDivider.frame.origin.x) - glide_rate_knob.frame.size.width/2
        glide_rate_knob.frame.origin.y = view.frame.size.height/2 - glide_rate_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        pitch_range_slider.frame.size.width = view.frame.width/7.5
        pitch_range_slider.frame.size.height = 0.85*pitch_range_slider.frame.size.width
        pitch_range_slider.frame.origin.x = modeDivider.frame.origin.x + 0.7*(globTuningKBDivider.frame.origin.x - modeDivider.frame.origin.x) - pitch_range_slider.frame.size.width/2
        pitch_range_slider.frame.origin.y = view.frame.size.height/2 - pitch_range_slider.frame.size.height/2 - 0.22*view.frame.size.height
        
        drift_amount_knob.frame.size.width = view.frame.width/7.5
        drift_amount_knob.frame.size.height = 1.6*drift_amount_knob.frame.size.width
        drift_amount_knob.frame.origin.x = modeDivider.frame.origin.x + 0.7*(globTuningKBDivider.frame.origin.x - modeDivider.frame.origin.x) - drift_amount_knob.frame.size.width/2
        drift_amount_knob.frame.origin.y = view.frame.size.height/2 - drift_amount_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Keyboard Label
        globKeyboardLabel.frame.size.width = view.frame.width/6
        globKeyboardLabel.frame.size.height = 0.2*globKeyboardLabel.frame.size.width
        globKeyboardLabel.frame.origin.x = globTuningKBDivider.frame.origin.x + 0.01*view.frame.width
        globKeyboardLabel.frame.origin.y = 0.05*view.frame.size.height
        globKeyboardLabel.font = UIFont(name: "Avenir", size: globKeyboardLabel.frame.size.width/7)
        
        // Keyboard Controls
        gate_popup.frame.size.width = view.frame.width/7.5
        gate_popup.frame.size.height = 0.65*gate_popup.frame.size.width
        gate_popup.frame.origin.x = globTuningKBDivider.frame.origin.x + (globKBNoiseOutputDivider.frame.origin.x - globTuningKBDivider.frame.origin.x)/2 - gate_popup.frame.size.width/2
        gate_popup.frame.origin.y = 0.5*view.frame.height - gate_popup.frame.size.height/2 - 0.25*view.frame.height
        
        kb_mode_popup.frame.size.width = view.frame.width/7.5
        kb_mode_popup.frame.size.height = 0.65*kb_mode_popup.frame.size.width
        kb_mode_popup.frame.origin.x = globTuningKBDivider.frame.origin.x + (globKBNoiseOutputDivider.frame.origin.x - globTuningKBDivider.frame.origin.x)/2 - kb_mode_popup.frame.size.width/2
        kb_mode_popup.frame.origin.y = gate_popup.frame.origin.y + 0.25*view.frame.height
        
        // Viking Logo
        globVikingLogo.frame.size.width = 0.09*view.frame.width
        globVikingLogo.frame.size.height = envVikingLogo.frame.size.width
        globVikingLogo.frame.origin.x = globTuningKBDivider.frame.origin.x + (globKBNoiseOutputDivider.frame.origin.x - globTuningKBDivider.frame.origin.x)/2 - envVikingLogo.frame.size.width/2
        globVikingLogo.frame.origin.y = kb_mode_popup.frame.origin.y + 0.22*view.frame.height
        
        // Noise Label
        globNoiseLabel.frame.size.width = view.frame.width/6
        globNoiseLabel.frame.size.height = 0.2*globNoiseLabel.frame.size.width
        globNoiseLabel.frame.origin.x = globKBNoiseOutputDivider.frame.origin.x + 0.01*view.frame.width
        globNoiseLabel.frame.origin.y = 0.05*view.frame.size.height
        globNoiseLabel.font = UIFont(name: "Avenir", size: globNoiseLabel.frame.size.width/7)
        
        // Noise Dropdown
        noise_circuit_popup.frame.size.width = view.frame.width/7.5
        noise_circuit_popup.frame.size.height = 0.65*noise_circuit_popup.frame.size.width
        noise_circuit_popup.frame.origin.x = 0.84*view.frame.width - noise_circuit_popup.frame.size.width/2
        noise_circuit_popup.frame.origin.y = 0.5*view.frame.height - noise_circuit_popup.frame.size.height/2 - 0.25*view.frame.height
        
        // Divider
        globNoiseOutputDivider.frame.size.width = 0.24*view.frame.size.width
        globNoiseOutputDivider.frame.size.height = CGFloat(max(1, Int(2*view.frame.size.width/1024)))
        globNoiseOutputDivider.frame.origin.x = globKBNoiseOutputDivider.frame.origin.x
        globNoiseOutputDivider.frame.origin.y = 0.4*view.frame.size.height
        
        // Output Label
        globOutputLabel.frame.size.width = view.frame.width/6
        globOutputLabel.frame.size.height = 0.2*globOutputLabel.frame.size.width
        globOutputLabel.frame.origin.x = globKBNoiseOutputDivider.frame.origin.x + 0.01*view.frame.width
        globOutputLabel.frame.origin.y = 0.405*view.frame.size.height
        globOutputLabel.font = UIFont(name: "Avenir", size: globOutputLabel.frame.size.width/7)
        
        // Volume Knob
        master_volume_knob.frame.size.width = view.frame.width/7.5
        master_volume_knob.frame.size.height = 1.6*master_volume_knob.frame.size.width
        master_volume_knob.frame.origin.x = 0.84*view.frame.width - master_volume_knob.frame.size.width/2
        master_volume_knob.frame.origin.y = view.frame.size.height/2 - master_volume_knob.frame.size.height/2 + 0.2*view.frame.size.height
        
        // Blamsoft Logo
        globBlamsoftLogo.frame.size.width = 0.02*view.frame.width
        globBlamsoftLogo.frame.size.height = 10*globBlamsoftLogo.frame.size.width
        globBlamsoftLogo.frame.origin.x = 0.97*view.frame.width
        globBlamsoftLogo.frame.origin.y = 1*view.frame.size.height/2 - globBlamsoftLogo.frame.size.height/2
        
        showModeControls()
        
        guard audioUnit != nil else { return }
        connectViewWithAU()
    }
    
    /*
		When this view controller is instantiated within the VikingApp, its
        audio unit is created independently, and passed to the view controller here.
	*/
    open var audioUnit: AUv3Viking? {
        didSet {
			/*
				We may be on a dispatch worker queue processing an XPC request at 
                this time, and quite possibly the main queue is busy creating the 
                view. To be thread-safe, dispatch onto the main queue.
				
				It's also possible that we are already on the main queue, so to
                protect against deadlock in that case, dispatch asynchronously.
			*/
			DispatchQueue.main.async {
				if self.isViewLoaded {
					self.connectViewWithAU()
				}
			}
        }
    }
    
	/*
		This implements the required `NSExtensionRequestHandling` protocol method.
		Note that this may become unnecessary in the future, if `AUViewController`
        implements the override.
	*/
	open override func beginRequest(with context: NSExtensionContext) { }
	
	/*
		This implements the required `AUAudioUnitFactory` protocol method.
		When this view controller is instantiated in an extension process, it 
        creates its audio unit.
	*/
	open func createAudioUnit(with componentDescription: AudioComponentDescription) throws -> AUAudioUnit {
        
        audioUnit = try AUv3Viking(componentDescription: componentDescription, options: [])

        return audioUnit!
	}
	open override func viewDidLoad() {
		super.viewDidLoad()
    
        filtBodeView.delegate = self
        
        add_double_tap_gesture_recognizers()
        custom_add_double_tap_gesture_recognizers()
		
        //guard audioUnit != nil else { return }
        //connectViewWithAU()
        
    }
    
    var parameterObserverToken: AUParameterObserverToken?

    // %GENERATE%
    var pitch_range_parameter: AUParameter?
    var lfo_rate_normal_parameter: AUParameter?
    var lfo_rate_synced_parameter: AUParameter?
    var lfo_sync_parameter: AUParameter?
    var fine_tune_parameter: AUParameter?
    var glide_rate_parameter: AUParameter?
    var mw_source_parameter: AUParameter?
    var mw_destination_parameter: AUParameter?
    var mw_shaping_parameter: AUParameter?
    var mw_amount_parameter: AUParameter?
    var on_source_parameter: AUParameter?
    var on_destination_parameter: AUParameter?
    var on_shaping_parameter: AUParameter?
    var on_amount_parameter: AUParameter?
    var osc1_octave_parameter: AUParameter?
    var osc1_wave_parameter: AUParameter?
    var one_two_sync_parameter: AUParameter?
    var osc2_freq_normal_parameter: AUParameter?
    var osc2_freq_sensitive_parameter: AUParameter?
    var osc2_octave_parameter: AUParameter?
    var osc2_wave_parameter: AUParameter?
    var osc3_freq_normal_parameter: AUParameter?
    var osc3_freq_sensitive_parameter: AUParameter?
    var osc3_octave_parameter: AUParameter?
    var osc3_wave_parameter: AUParameter?
    var three_one_fm_parameter: AUParameter?
    var three_kb_control_parameter: AUParameter?
    var three_frequency_parameter: AUParameter?
    var osc1_mix_parameter: AUParameter?
    var osc1_on_parameter: AUParameter?
    var osc2_mix_parameter: AUParameter?
    var osc2_on_parameter: AUParameter?
    var osc3_mix_parameter: AUParameter?
    var osc3_on_parameter: AUParameter?
    var noise_mix_parameter: AUParameter?
    var noise_on_parameter: AUParameter?
    var cutoff_parameter: AUParameter?
    var spacing_parameter: AUParameter?
    var resonance_parameter: AUParameter?
    var kb_cont_amount_parameter: AUParameter?
    var mode_parameter: AUParameter?
    var filter_attack_parameter: AUParameter?
    var filter_decay_parameter: AUParameter?
    var filter_sustain_parameter: AUParameter?
    var filter_release_parameter: AUParameter?
    var filter_amount_parameter: AUParameter?
    var volume_attack_parameter: AUParameter?
    var volume_decay_parameter: AUParameter?
    var volume_sustain_parameter: AUParameter?
    var volume_release_parameter: AUParameter?
    var master_volume_parameter: AUParameter?
    var lp_poles_parameter: AUParameter?
    var hp_poles_parameter: AUParameter?
    var filter_circuit_parameter: AUParameter?
    var noise_circuit_parameter: AUParameter?
    var gate_parameter: AUParameter?
    var kb_mode_parameter: AUParameter?
    var osc2_freq_sensitivity_parameter: AUParameter?
    var osc3_freq_sensitivity_parameter: AUParameter?
    var osc2_freq_semitones_parameter: AUParameter?
    var osc3_freq_semitones_parameter: AUParameter?
    var glide_on_parameter: AUParameter?
    var release_on_parameter: AUParameter?
    var osc1_stretch_parameter: AUParameter?
    var osc2_stretch_parameter: AUParameter?
    var osc3_stretch_parameter: AUParameter?
    var drift_amount_parameter: AUParameter?
    var env_mod_parameter: AUParameter?

    func connectViewWithAU() {
        guard let paramTree = audioUnit?.parameterTree else { return }
    
        if (parameterObserverToken == nil) {
            pitch_range_parameter = paramTree.value(forKey: "pitch_range") as? AUParameter
            lfo_rate_normal_parameter = paramTree.value(forKey: "lfo_rate_normal") as? AUParameter
            lfo_rate_synced_parameter = paramTree.value(forKey: "lfo_rate_synced") as? AUParameter
            lfo_sync_parameter = paramTree.value(forKey: "lfo_sync") as? AUParameter
            fine_tune_parameter = paramTree.value(forKey: "fine_tune") as? AUParameter
            glide_rate_parameter = paramTree.value(forKey: "glide_rate") as? AUParameter
            mw_source_parameter = paramTree.value(forKey: "mw_source") as? AUParameter
            mw_destination_parameter = paramTree.value(forKey: "mw_destination") as? AUParameter
            mw_shaping_parameter = paramTree.value(forKey: "mw_shaping") as? AUParameter
            mw_amount_parameter = paramTree.value(forKey: "mw_amount") as? AUParameter
            on_source_parameter = paramTree.value(forKey: "on_source") as? AUParameter
            on_destination_parameter = paramTree.value(forKey: "on_destination") as? AUParameter
            on_shaping_parameter = paramTree.value(forKey: "on_shaping") as? AUParameter
            on_amount_parameter = paramTree.value(forKey: "on_amount") as? AUParameter
            osc1_octave_parameter = paramTree.value(forKey: "osc1_octave") as? AUParameter
            osc1_wave_parameter = paramTree.value(forKey: "osc1_wave") as? AUParameter
            one_two_sync_parameter = paramTree.value(forKey: "one_two_sync") as? AUParameter
            osc2_freq_normal_parameter = paramTree.value(forKey: "osc2_freq_normal") as? AUParameter
            osc2_freq_sensitive_parameter = paramTree.value(forKey: "osc2_freq_sensitive") as? AUParameter
            osc2_octave_parameter = paramTree.value(forKey: "osc2_octave") as? AUParameter
            osc2_wave_parameter = paramTree.value(forKey: "osc2_wave") as? AUParameter
            osc3_freq_normal_parameter = paramTree.value(forKey: "osc3_freq_normal") as? AUParameter
            osc3_freq_sensitive_parameter = paramTree.value(forKey: "osc3_freq_sensitive") as? AUParameter
            osc3_octave_parameter = paramTree.value(forKey: "osc3_octave") as? AUParameter
            osc3_wave_parameter = paramTree.value(forKey: "osc3_wave") as? AUParameter
            three_one_fm_parameter = paramTree.value(forKey: "three_one_fm") as? AUParameter
            three_kb_control_parameter = paramTree.value(forKey: "three_kb_control") as? AUParameter
            three_frequency_parameter = paramTree.value(forKey: "three_frequency") as? AUParameter
            osc1_mix_parameter = paramTree.value(forKey: "osc1_mix") as? AUParameter
            osc1_on_parameter = paramTree.value(forKey: "osc1_on") as? AUParameter
            osc2_mix_parameter = paramTree.value(forKey: "osc2_mix") as? AUParameter
            osc2_on_parameter = paramTree.value(forKey: "osc2_on") as? AUParameter
            osc3_mix_parameter = paramTree.value(forKey: "osc3_mix") as? AUParameter
            osc3_on_parameter = paramTree.value(forKey: "osc3_on") as? AUParameter
            noise_mix_parameter = paramTree.value(forKey: "noise_mix") as? AUParameter
            noise_on_parameter = paramTree.value(forKey: "noise_on") as? AUParameter
            cutoff_parameter = paramTree.value(forKey: "cutoff") as? AUParameter
            spacing_parameter = paramTree.value(forKey: "spacing") as? AUParameter
            resonance_parameter = paramTree.value(forKey: "resonance") as? AUParameter
            kb_cont_amount_parameter = paramTree.value(forKey: "kb_cont_amount") as? AUParameter
            mode_parameter = paramTree.value(forKey: "mode") as? AUParameter
            filter_attack_parameter = paramTree.value(forKey: "filter_attack") as? AUParameter
            filter_decay_parameter = paramTree.value(forKey: "filter_decay") as? AUParameter
            filter_sustain_parameter = paramTree.value(forKey: "filter_sustain") as? AUParameter
            filter_release_parameter = paramTree.value(forKey: "filter_release") as? AUParameter
            filter_amount_parameter = paramTree.value(forKey: "filter_amount") as? AUParameter
            volume_attack_parameter = paramTree.value(forKey: "volume_attack") as? AUParameter
            volume_decay_parameter = paramTree.value(forKey: "volume_decay") as? AUParameter
            volume_sustain_parameter = paramTree.value(forKey: "volume_sustain") as? AUParameter
            volume_release_parameter = paramTree.value(forKey: "volume_release") as? AUParameter
            master_volume_parameter = paramTree.value(forKey: "master_volume") as? AUParameter
            lp_poles_parameter = paramTree.value(forKey: "lp_poles") as? AUParameter
            hp_poles_parameter = paramTree.value(forKey: "hp_poles") as? AUParameter
            filter_circuit_parameter = paramTree.value(forKey: "filter_circuit") as? AUParameter
            noise_circuit_parameter = paramTree.value(forKey: "noise_circuit") as? AUParameter
            gate_parameter = paramTree.value(forKey: "gate") as? AUParameter
            kb_mode_parameter = paramTree.value(forKey: "kb_mode") as? AUParameter
            osc2_freq_sensitivity_parameter = paramTree.value(forKey: "osc2_freq_sensitivity") as? AUParameter
            osc3_freq_sensitivity_parameter = paramTree.value(forKey: "osc3_freq_sensitivity") as? AUParameter
            osc2_freq_semitones_parameter = paramTree.value(forKey: "osc2_freq_semitones") as? AUParameter
            osc3_freq_semitones_parameter = paramTree.value(forKey: "osc3_freq_semitones") as? AUParameter
            glide_on_parameter = paramTree.value(forKey: "glide_on") as? AUParameter
            release_on_parameter = paramTree.value(forKey: "release_on") as? AUParameter
            osc1_stretch_parameter = paramTree.value(forKey: "osc1_stretch") as? AUParameter
            osc2_stretch_parameter = paramTree.value(forKey: "osc2_stretch") as? AUParameter
            osc3_stretch_parameter = paramTree.value(forKey: "osc3_stretch") as? AUParameter
            drift_amount_parameter = paramTree.value(forKey: "drift_amount") as? AUParameter
            env_mod_parameter = paramTree.value(forKey: "env_mod") as? AUParameter
    
            parameterObserverToken = paramTree.token(byAddingParameterObserver: parameterObserver)
        }
        parameterObserver(pitch_range_parameter!.address, value: pitch_range_parameter!.value)
        parameterObserver(lfo_rate_normal_parameter!.address, value: lfo_rate_normal_parameter!.value)
        parameterObserver(lfo_rate_synced_parameter!.address, value: lfo_rate_synced_parameter!.value)
        parameterObserver(lfo_sync_parameter!.address, value: lfo_sync_parameter!.value)
        parameterObserver(fine_tune_parameter!.address, value: fine_tune_parameter!.value)
        parameterObserver(glide_rate_parameter!.address, value: glide_rate_parameter!.value)
        parameterObserver(mw_source_parameter!.address, value: mw_source_parameter!.value)
        parameterObserver(mw_destination_parameter!.address, value: mw_destination_parameter!.value)
        parameterObserver(mw_shaping_parameter!.address, value: mw_shaping_parameter!.value)
        parameterObserver(mw_amount_parameter!.address, value: mw_amount_parameter!.value)
        parameterObserver(on_source_parameter!.address, value: on_source_parameter!.value)
        parameterObserver(on_destination_parameter!.address, value: on_destination_parameter!.value)
        parameterObserver(on_shaping_parameter!.address, value: on_shaping_parameter!.value)
        parameterObserver(on_amount_parameter!.address, value: on_amount_parameter!.value)
        parameterObserver(osc1_octave_parameter!.address, value: osc1_octave_parameter!.value)
        parameterObserver(osc1_wave_parameter!.address, value: osc1_wave_parameter!.value)
        parameterObserver(one_two_sync_parameter!.address, value: one_two_sync_parameter!.value)
        parameterObserver(osc2_freq_normal_parameter!.address, value: osc2_freq_normal_parameter!.value)
        parameterObserver(osc2_freq_sensitive_parameter!.address, value: osc2_freq_sensitive_parameter!.value)
        parameterObserver(osc2_octave_parameter!.address, value: osc2_octave_parameter!.value)
        parameterObserver(osc2_wave_parameter!.address, value: osc2_wave_parameter!.value)
        parameterObserver(osc3_freq_normal_parameter!.address, value: osc3_freq_normal_parameter!.value)
        parameterObserver(osc3_freq_sensitive_parameter!.address, value: osc3_freq_sensitive_parameter!.value)
        parameterObserver(osc3_octave_parameter!.address, value: osc3_octave_parameter!.value)
        parameterObserver(osc3_wave_parameter!.address, value: osc3_wave_parameter!.value)
        parameterObserver(three_one_fm_parameter!.address, value: three_one_fm_parameter!.value)
        parameterObserver(three_kb_control_parameter!.address, value: three_kb_control_parameter!.value)
        parameterObserver(three_frequency_parameter!.address, value: three_frequency_parameter!.value)
        parameterObserver(osc1_mix_parameter!.address, value: osc1_mix_parameter!.value)
        parameterObserver(osc1_on_parameter!.address, value: osc1_on_parameter!.value)
        parameterObserver(osc2_mix_parameter!.address, value: osc2_mix_parameter!.value)
        parameterObserver(osc2_on_parameter!.address, value: osc2_on_parameter!.value)
        parameterObserver(osc3_mix_parameter!.address, value: osc3_mix_parameter!.value)
        parameterObserver(osc3_on_parameter!.address, value: osc3_on_parameter!.value)
        parameterObserver(noise_mix_parameter!.address, value: noise_mix_parameter!.value)
        parameterObserver(noise_on_parameter!.address, value: noise_on_parameter!.value)
        parameterObserver(cutoff_parameter!.address, value: cutoff_parameter!.value)
        parameterObserver(spacing_parameter!.address, value: spacing_parameter!.value)
        parameterObserver(resonance_parameter!.address, value: resonance_parameter!.value)
        parameterObserver(kb_cont_amount_parameter!.address, value: kb_cont_amount_parameter!.value)
        parameterObserver(mode_parameter!.address, value: mode_parameter!.value)
        parameterObserver(filter_attack_parameter!.address, value: filter_attack_parameter!.value)
        parameterObserver(filter_decay_parameter!.address, value: filter_decay_parameter!.value)
        parameterObserver(filter_sustain_parameter!.address, value: filter_sustain_parameter!.value)
        parameterObserver(filter_release_parameter!.address, value: filter_release_parameter!.value)
        parameterObserver(filter_amount_parameter!.address, value: filter_amount_parameter!.value)
        parameterObserver(volume_attack_parameter!.address, value: volume_attack_parameter!.value)
        parameterObserver(volume_decay_parameter!.address, value: volume_decay_parameter!.value)
        parameterObserver(volume_sustain_parameter!.address, value: volume_sustain_parameter!.value)
        parameterObserver(volume_release_parameter!.address, value: volume_release_parameter!.value)
        parameterObserver(master_volume_parameter!.address, value: master_volume_parameter!.value)
        parameterObserver(lp_poles_parameter!.address, value: lp_poles_parameter!.value)
        parameterObserver(hp_poles_parameter!.address, value: hp_poles_parameter!.value)
        parameterObserver(filter_circuit_parameter!.address, value: filter_circuit_parameter!.value)
        parameterObserver(noise_circuit_parameter!.address, value: noise_circuit_parameter!.value)
        parameterObserver(gate_parameter!.address, value: gate_parameter!.value)
        parameterObserver(kb_mode_parameter!.address, value: kb_mode_parameter!.value)
        parameterObserver(osc2_freq_sensitivity_parameter!.address, value: osc2_freq_sensitivity_parameter!.value)
        parameterObserver(osc3_freq_sensitivity_parameter!.address, value: osc3_freq_sensitivity_parameter!.value)
        parameterObserver(osc2_freq_semitones_parameter!.address, value: osc2_freq_semitones_parameter!.value)
        parameterObserver(osc3_freq_semitones_parameter!.address, value: osc3_freq_semitones_parameter!.value)
        parameterObserver(drift_amount_parameter!.address, value: drift_amount_parameter!.value)
    }

    func parameterObserver (_ address: AUParameterAddress, value: AUValue) -> Void {
        DispatchQueue.main.async {
            if address == self.pitch_range_parameter!.address {
                self.pitch_range_slider.displayText = String(format: "%d", Int(value))
                self.pitch_range_slider.integerValue = Int(value)
                self.pitch_range_slider.knobValue = value/(24 - 1)
                self.pitch_range_slider.setNeedsDisplay()
            }
            if address == self.lfo_rate_normal_parameter!.address {
                self.lfo_sync_value_switch()
            }
            if address == self.lfo_rate_synced_parameter!.address {
                self.lfo_sync_value_switch()
            }
            if address == self.lfo_sync_parameter!.address {
                let names: [String] = [
                    "Free",
                    "Gate",
                    "KB",
                    "Sync",
                ]
                self.lfo_sync_popup.displayText = names[Int(value)]
                self.lfo_sync_popup.setNeedsDisplay()
            }
            if address == self.fine_tune_parameter!.address {
                self.fine_tune_slider.displayText = String(format: "%.2f", value)
                self.fine_tune_slider.knobValue = (value - -3)/(3 - -3)
                self.fine_tune_slider.setNeedsDisplay()
            }
            if address == self.glide_rate_parameter!.address {
                self.glide_rate_knob.displayText = String(format: "%.1f", value)
                self.glide_rate_knob.knobValue = (value - 0)/(10 - 0)
                self.glide_rate_knob.setNeedsDisplay()
            }
            if address == self.mw_source_parameter!.address {
                let names: [String] = [
                    "Triangle",
                    "Square",
                    "Osc 3",
                    "S+H",
                    "Off",
                    "Constant",
                    "-Constant",
                    "Noise",
                    "Filt Env",
                    "-Filt Env",
                    "S - Filt Env",
                    "Filt Env - S",
                    "Vol Env",
                    "-Vol Env",
                    "S - Vol Env",
                    "Vol Env - S",
                    "S+H Filt",
                    "Osc 1",
                    "Osc 2",
                ]
                self.mw_source_popup.displayText = names[Int(value)]
                self.mw_source_popup.setNeedsDisplay()
            }
            if address == self.mw_destination_parameter!.address {
                let names: [String] = [
                    "Pitch",
                    "Osc 2",
                    "Osc 3",
                    "Filt",
                    "Wave",
                    "LFO Rate",
                    "Resonance",
                    "Spacing",
                    "Pan",
                    "Osc 1 Amt",
                    "Osc 2 Amt",
                    "Osc 3 Amt",
                    "Noise Amt",
                    "Master Vol",
                ]
                self.mw_destination_popup.displayText = names[Int(value)]
                self.mw_destination_popup.setNeedsDisplay()
            }
            if address == self.mw_shaping_parameter!.address {
                let names: [String] = [
                    "Filt. Env",
                    "Velocity",
                    "Pressure",
                    "Off",
                    "Constant",
                    "PW",
                    "MW",
                    "Note",
                    "LFO Rate",
                    "Glide",
                    "MW Amt",
                    "On Amt",
                    "On Bus",
                    "1 Octave",
                    "1 Wave",
                    "2 Freq",
                    "2 Octave",
                    "2 Wave",
                    "3 Freq",
                    "3 Octave",
                    "3 Wave",
                    "Osc 1 Amt",
                    "Osc 2 Amt",
                    "Osc 3 Amt",
                    "Noise Amt",
                    "Cutoff",
                    "Spacing",
                    "Resonance",
                    "KB Amt",
                    "Filt Att",
                    "Filt Dec",
                    "Filt Sus",
                    "Filt Rel",
                    "Filt Amt",
                    "Vol Att",
                    "Vol Dec",
                    "Vol Sus",
                    "Vol Rel",
                    "Master Vol",
                ]
                self.mw_shaping_popup.displayText = names[Int(value)]
                self.mw_shaping_popup.setNeedsDisplay()
            }
            if address == self.mw_amount_parameter!.address {
                self.mw_amount_knob.displayText = String(format: "%.1f", value)
                self.mw_amount_knob.knobValue = (value - 0)/(10 - 0)
                self.mw_amount_knob.setNeedsDisplay()
            }
            if address == self.on_source_parameter!.address {
                let names: [String] = [
                    "Triangle",
                    "Square",
                    "Osc 3",
                    "S+H",
                    "Off",
                    "Constant",
                    "-Constant",
                    "Noise",
                    "Filt Env",
                    "-Filt Env",
                    "S - Filt Env",
                    "Filt Env - S",
                    "Vol Env",
                    "-Vol Env",
                    "S - Vol Env",
                    "Vol Env - S",
                    "S+H Filt",
                    "Osc 1",
                    "Osc 2",
                ]
                self.on_source_popup.displayText = names[Int(value)]
                self.on_source_popup.setNeedsDisplay()
            }
            if address == self.on_destination_parameter!.address {
                let names: [String] = [
                    "Pitch",
                    "Osc 2",
                    "Osc 3",
                    "Filt",
                    "Wave",
                    "LFO Rate",
                    "Resonance",
                    "Spacing",
                    "Pan",
                    "Osc 1 Amt",
                    "Osc 2 Amt",
                    "Osc 3 Amt",
                    "Noise Amt",
                    "Master Vol",
                ]
                self.on_destination_popup.displayText = names[Int(value)]
                self.on_destination_popup.setNeedsDisplay()
            }
            if address == self.on_shaping_parameter!.address {
                let names: [String] = [
                    "Filt. Env",
                    "Velocity",
                    "Pressure",
                    "Off",
                    "Constant",
                    "PW",
                    "MW",
                    "Note",
                    "LFO Rate",
                    "Glide",
                    "MW Amt",
                    "MW Bus",
                    "On Amt",
                    "1 Octave",
                    "1 Wave",
                    "2 Freq",
                    "2 Octave",
                    "2 Wave",
                    "3 Freq",
                    "3 Octave",
                    "3 Wave",
                    "Osc 1 Amt",
                    "Osc 2 Amt",
                    "Osc 3 Amt",
                    "Noise Amt",
                    "Cutoff",
                    "Spacing",
                    "Resonance",
                    "KB Amt",
                    "Filt Att",
                    "Filt Dec",
                    "Filt Sus",
                    "Filt Rel",
                    "Filt Amt",
                    "Vol Att",
                    "Vol Dec",
                    "Vol Sus",
                    "Vol Rel",
                    "Master Vol",
                ]
                self.on_shaping_popup.displayText = names[Int(value)]
                self.on_shaping_popup.setNeedsDisplay()
            }
            if address == self.on_amount_parameter!.address {
                self.on_amount_knob.displayText = String(format: "%.1f", value)
                self.on_amount_knob.knobValue = (value - 0)/(10 - 0)
                self.on_amount_knob.setNeedsDisplay()
            }
            if address == self.osc1_octave_parameter!.address {
                let names: [String] = [
                    "32'",
                    "16'",
                    "8'",
                    "4'",
                    "2'",
                    "1'",
                ]
                self.osc1_octave_slider.displayText = names[Int(value)]
                self.osc1_octave_slider.integerValue = Int(value)
                self.osc1_octave_slider.knobValue = value/6
                self.osc1_octave_slider.setNeedsDisplay()
            }
            if address == self.osc1_wave_parameter!.address {
                self.osc1_wave_knob.displayText = String(format: "%.1f", value)
                self.osc1_wave_knob.knobValue = (value - 0)/(10 - 0)
                self.osc1_wave_knob.setNeedsDisplay()
            }
            if address == self.one_two_sync_parameter!.address {
                self.one_two_sync_button.pushed = value > 0
                self.one_two_sync_button.setNeedsDisplay()
            }
            if address == self.osc2_freq_normal_parameter!.address {
                self.osc2_freq_sensitivity_value_switch()
            }
            if address == self.osc2_freq_sensitive_parameter!.address {
                self.osc2_freq_sensitivity_value_switch()
            }
            if address == self.osc2_octave_parameter!.address {
                let names: [String] = [
                    "32'",
                    "16'",
                    "8'",
                    "4'",
                    "2'",
                    "1'",
                ]
                self.osc2_octave_slider.displayText = names[Int(value)]
                self.osc2_octave_slider.integerValue = Int(value)
                self.osc2_octave_slider.knobValue = value/6
                self.osc2_octave_slider.setNeedsDisplay()
            }
            if address == self.osc2_wave_parameter!.address {
                self.osc2_wave_knob.displayText = String(format: "%.1f", value)
                self.osc2_wave_knob.knobValue = (value - 0)/(10 - 0)
                self.osc2_wave_knob.setNeedsDisplay()
            }
            if address == self.osc3_freq_normal_parameter!.address {
                self.osc3_freq_sensitivity_value_switch()
            }
            if address == self.osc3_freq_sensitive_parameter!.address {
                self.osc3_freq_sensitivity_value_switch()
            }
            if address == self.osc3_octave_parameter!.address {
                let names: [String] = [
                    "32'",
                    "16'",
                    "8'",
                    "4'",
                    "2'",
                    "1'",
                ]
                self.osc3_octave_slider.displayText = names[Int(value)]
                self.osc3_octave_slider.integerValue = Int(value)
                self.osc3_octave_slider.knobValue = value/6
                self.osc3_octave_slider.setNeedsDisplay()
            }
            if address == self.osc3_wave_parameter!.address {
                self.osc3_wave_knob.displayText = String(format: "%.1f", value)
                self.osc3_wave_knob.knobValue = (value - 0)/(10 - 0)
                self.osc3_wave_knob.setNeedsDisplay()
            }
            if address == self.three_one_fm_parameter!.address {
                self.three_one_fm_button.pushed = value > 0
                self.three_one_fm_button.setNeedsDisplay()
            }
            if address == self.three_kb_control_parameter!.address {
                self.three_kb_control_button.pushed = value > 0
                self.three_kb_control_button.setNeedsDisplay()
            }
            if address == self.three_frequency_parameter!.address {
                self.three_frequency_button.pushed = value > 0
                self.three_frequency_button.setNeedsDisplay()
            }
            if address == self.osc1_mix_parameter!.address {
                self.osc1_mix_knob.displayText = String(format: "%.1f", value)
                self.osc1_mix_knob.knobValue = (value - 0)/(10 - 0)
                self.osc1_mix_knob.setNeedsDisplay()
            }
            if address == self.osc1_on_parameter!.address {
                self.osc1_on_button.pushed = value > 0
                self.osc1_on_button.setNeedsDisplay()
            }
            if address == self.osc2_mix_parameter!.address {
                self.osc2_mix_knob.displayText = String(format: "%.1f", value)
                self.osc2_mix_knob.knobValue = (value - 0)/(10 - 0)
                self.osc2_mix_knob.setNeedsDisplay()
            }
            if address == self.osc2_on_parameter!.address {
                self.osc2_on_button.pushed = value > 0
                self.osc2_on_button.setNeedsDisplay()
            }
            if address == self.osc3_mix_parameter!.address {
                self.osc3_mix_knob.displayText = String(format: "%.1f", value)
                self.osc3_mix_knob.knobValue = (value - 0)/(10 - 0)
                self.osc3_mix_knob.setNeedsDisplay()
            }
            if address == self.osc3_on_parameter!.address {
                self.osc3_on_button.pushed = value > 0
                self.osc3_on_button.setNeedsDisplay()
            }
            if address == self.noise_mix_parameter!.address {
                self.noise_mix_knob.displayText = String(format: "%.1f", value)
                self.noise_mix_knob.knobValue = (value - 0)/(10 - 0)
                self.noise_mix_knob.setNeedsDisplay()
            }
            if address == self.noise_on_parameter!.address {
                self.noise_on_button.pushed = value > 0
                self.noise_on_button.setNeedsDisplay()
            }
            if address == self.cutoff_parameter!.address {
                self.cutoff_knob.displayText = String(format: "%.0f", value)
                self.cutoff_knob.knobValue = log10(value/20)/log10(2)/9.2288186904958808771943778029266
                self.cutoff_knob.setNeedsDisplay()
            }
            if address == self.spacing_parameter!.address {
                self.spacing_knob.displayText = String(format: "%.1f", value)
                self.spacing_knob.knobValue = (value - -3)/(3 - -3)
                self.spacing_knob.setNeedsDisplay()
            }
            if address == self.resonance_parameter!.address {
                self.resonance_slider.displayText = String(format: "%.1f", value)
                self.resonance_slider.knobValue = (value - 0)/(10 - 0)
                self.resonance_slider.setNeedsDisplay()
            }
            if address == self.kb_cont_amount_parameter!.address {
                self.kb_cont_amount_slider.displayText = String(format: "%.1f", value)
                self.kb_cont_amount_slider.knobValue = (value - 0)/(10 - 0)
                self.kb_cont_amount_slider.setNeedsDisplay()
            }
            if address == self.mode_parameter!.address {
                let names: [String] = [
                    "Dual LP",
                    "HP/LP",
                ]
                self.mode_popup.displayText = names[Int(value)]
                self.mode_popup.setNeedsDisplay()
            }
            if address == self.filter_attack_parameter!.address {
                self.filter_attack_knob.displayText = String(format: "%.3f", value)
                self.filter_attack_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.filter_attack_knob.setNeedsDisplay()
            }
            if address == self.filter_decay_parameter!.address {
                self.filter_decay_knob.displayText = String(format: "%.3f", value)
                self.filter_decay_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.filter_decay_knob.setNeedsDisplay()
            }
            if address == self.filter_sustain_parameter!.address {
                self.filter_sustain_knob.displayText = String(format: "%.1f", value)
                self.filter_sustain_knob.knobValue = (value - 0)/(10 - 0)
                self.filter_sustain_knob.setNeedsDisplay()
            }
            if address == self.filter_release_parameter!.address {
                self.filter_release_knob.displayText = String(format: "%.3f", value)
                self.filter_release_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.filter_release_knob.setNeedsDisplay()
            }
            if address == self.filter_amount_parameter!.address {
                self.filter_amount_knob.displayText = String(format: "%.1f", value)
                self.filter_amount_knob.knobValue = (value - -5)/(5 - -5)
                self.filter_amount_knob.setNeedsDisplay()
            }
            if address == self.volume_attack_parameter!.address {
                self.volume_attack_knob.displayText = String(format: "%.3f", value)
                self.volume_attack_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.volume_attack_knob.setNeedsDisplay()
            }
            if address == self.volume_decay_parameter!.address {
                self.volume_decay_knob.displayText = String(format: "%.3f", value)
                self.volume_decay_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.volume_decay_knob.setNeedsDisplay()
            }
            if address == self.volume_sustain_parameter!.address {
                self.volume_sustain_knob.displayText = String(format: "%.1f", value)
                self.volume_sustain_knob.knobValue = (value - 0)/(10 - 0)
                self.volume_sustain_knob.setNeedsDisplay()
            }
            if address == self.volume_release_parameter!.address {
                self.volume_release_knob.displayText = String(format: "%.3f", value)
                self.volume_release_knob.knobValue = 0.25*(log10(value) + 3.0)
                self.volume_release_knob.setNeedsDisplay()
            }
            if address == self.master_volume_parameter!.address {
                self.master_volume_knob.displayText = String(format: "%.1f", value)
                self.master_volume_knob.knobValue = (value - 0)/(10 - 0)
                self.master_volume_knob.setNeedsDisplay()
            }
            if address == self.lp_poles_parameter!.address {
                let names: [String] = [
                    "1",
                    "2",
                    "3",
                    "4",
                ]
                self.lp_poles_popup.displayText = names[Int(value)]
                self.lp_poles_popup.setNeedsDisplay()
            }
            if address == self.hp_poles_parameter!.address {
                let names: [String] = [
                    "1",
                    "2",
                    "3",
                    "4",
                ]
                self.hp_poles_popup.displayText = names[Int(value)]
                self.hp_poles_popup.setNeedsDisplay()
            }
            if address == self.filter_circuit_parameter!.address {
                let names: [String] = [
                    "Linear",
                    "Nonlinear",
                    "Bypass",
                    "Drive I",
                    "Drive II",
                    "Drive III",
                ]
                self.filter_circuit_popup.displayText = names[Int(value)]
                self.filter_circuit_popup.setNeedsDisplay()
            }
            if address == self.noise_circuit_parameter!.address {
                let names: [String] = [
                    "Classic",
                    "White",
                    "Pink",
                ]
                self.noise_circuit_popup.displayText = names[Int(value)]
                self.noise_circuit_popup.setNeedsDisplay()
            }
            if address == self.gate_parameter!.address {
                let names: [String] = [
                    "Legato",
                    "On",
                    "Retrigger",
                ]
                self.gate_popup.displayText = names[Int(value)]
                self.gate_popup.setNeedsDisplay()
            }
            if address == self.kb_mode_parameter!.address {
                let names: [String] = [
                    "Last",
                    "Lowest",
                    "Highest",
                    "Single",
                ]
                self.kb_mode_popup.displayText = names[Int(value)]
                self.kb_mode_popup.setNeedsDisplay()
            }
            if address == self.osc2_freq_sensitivity_parameter!.address {
                self.osc2_freq_sensitivity_button.pushed = value > 0
                self.osc2_freq_sensitivity_button.setNeedsDisplay()
            }
            if address == self.osc3_freq_sensitivity_parameter!.address {
                self.osc3_freq_sensitivity_button.pushed = value > 0
                self.osc3_freq_sensitivity_button.setNeedsDisplay()
            }
            if address == self.osc2_freq_semitones_parameter!.address {
                self.osc2_freq_semitones_button.pushed = value > 0
                self.osc2_freq_semitones_button.setNeedsDisplay()
            }
            if address == self.osc3_freq_semitones_parameter!.address {
                self.osc3_freq_semitones_button.pushed = value > 0
                self.osc3_freq_semitones_button.setNeedsDisplay()
            }
            if address == self.glide_on_parameter!.address {
            }
            if address == self.release_on_parameter!.address {
            }
            if address == self.osc1_stretch_parameter!.address {
            }
            if address == self.osc2_stretch_parameter!.address {
            }
            if address == self.osc3_stretch_parameter!.address {
            }
            if address == self.drift_amount_parameter!.address {
                self.drift_amount_knob.displayText = String(format: "%d", Int(value))
                self.drift_amount_knob.integerValue = Int(value)
                self.drift_amount_knob.knobValue = value/(127 - 0)
                self.drift_amount_knob.setNeedsDisplay()
            }
            if address == self.env_mod_parameter!.address {
            }
            self.custom_parameter_observer(address, value: value)
        }
    }

    @IBAction func lfo_sync_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "lfo_sync_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "lfo_sync"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func mw_source_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "mw_source_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "mw_source"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func mw_destination_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "mw_destination_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "mw_destination"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func mw_shaping_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "mw_shaping_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "mw_shaping"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func on_source_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "on_source_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "on_source"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func on_destination_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "on_destination_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "on_destination"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func on_shaping_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "on_shaping_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "on_shaping"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func mode_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "mode_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "mode"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func lp_poles_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "lp_poles_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "lp_poles"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func hp_poles_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "hp_poles_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "hp_poles"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func filter_circuit_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "filter_circuit_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "filter_circuit"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func noise_circuit_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "noise_circuit_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "noise_circuit"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func gate_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "gate_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "gate"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func kb_mode_change(_ sender: DropdownBox) {
        let builtInPlugInsURL = Bundle.main.builtInPlugInsURL!
        let pluginURL = builtInPlugInsURL.appendingPathComponent("VikingAppExtension.appex")
        let appExtensionBundle = Bundle(url: pluginURL)
        let storyboard = UIStoryboard(name: "kb_mode_menu", bundle: appExtensionBundle)
        let menuViewController: MenuTableViewController = storyboard.instantiateViewController(withIdentifier: "MenuViewController") as! MenuTableViewController
        menuViewController.delegate = self
        menuViewController.section = "kb_mode"
        menuViewController.modalPresentationStyle = .popover
        let tableView: UITableView = menuViewController.view as! UITableView
        let rect: CGRect = tableView.rect(forSection: tableView.numberOfSections-1)
        let width: CGFloat = 150.0
        let height: CGFloat = rect.height
        menuViewController.preferredContentSize = CGSize(width: width, height: height)
        let popoverMenuViewController = menuViewController.popoverPresentationController
        popoverMenuViewController?.permittedArrowDirections = .any
        popoverMenuViewController?.delegate = self
        popoverMenuViewController?.sourceView = view
        popoverMenuViewController?.sourceRect = CGRect(x: sender.frame.origin.x + sender.frame.size.width/2, y: sender.frame.origin.y + sender.frame.size.height/2, width: 1, height: 1)
        present(menuViewController, animated: true, completion: nil)
    }
    
    @IBAction func one_two_sync_changed(_ sender: Button) {
        one_two_sync_parameter?.setValue(one_two_sync_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        one_two_sync_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        one_two_sync_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func three_one_fm_changed(_ sender: Button) {
        three_one_fm_parameter?.setValue(three_one_fm_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        three_one_fm_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        three_one_fm_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func three_kb_control_changed(_ sender: Button) {
        three_kb_control_parameter?.setValue(three_kb_control_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        three_kb_control_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        three_kb_control_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func three_frequency_changed(_ sender: Button) {
        three_frequency_parameter?.setValue(three_frequency_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        three_frequency_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        three_frequency_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func osc1_on_changed(_ sender: Button) {
        osc1_on_parameter?.setValue(osc1_on_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc1_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc1_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func osc2_on_changed(_ sender: Button) {
        osc2_on_parameter?.setValue(osc2_on_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func osc3_on_changed(_ sender: Button) {
        osc3_on_parameter?.setValue(osc3_on_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func noise_on_changed(_ sender: Button) {
        noise_on_parameter?.setValue(noise_on_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        noise_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        noise_on_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func osc2_freq_sensitivity_changed(_ sender: Button) {
        osc2_freq_sensitivity_parameter?.setValue(osc2_freq_sensitivity_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_freq_sensitivity_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_freq_sensitivity_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
        osc2_freq_sensitivity_value_switch()
    }

    @IBAction func osc3_freq_sensitivity_changed(_ sender: Button) {
        osc3_freq_sensitivity_parameter?.setValue(osc3_freq_sensitivity_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_freq_sensitivity_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_freq_sensitivity_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
        osc3_freq_sensitivity_value_switch()
    }

    @IBAction func osc2_freq_semitones_changed(_ sender: Button) {
        osc2_freq_semitones_parameter?.setValue(osc2_freq_semitones_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_freq_semitones_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_freq_semitones_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func osc3_freq_semitones_changed(_ sender: Button) {
        osc3_freq_semitones_parameter?.setValue(osc3_freq_semitones_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_freq_semitones_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_freq_semitones_parameter?.setValue(Float(sender.pushed ? 1.0 : 0.0), originator: nil, atHostTime: 0, eventType: .release)
    }

    @IBAction func pitch_range_changed(_ sender: LinearSlider) {
        pitch_range_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%d", sender.integerValue)
    }

    @IBAction func pitch_range_did_begin(_ sender: LinearSlider) {
        pitch_range_parameter?.setValue(pitch_range_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func pitch_range_did_end(_ sender: LinearSlider) {
        pitch_range_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%d", sender.integerValue)
    }

    @IBAction func fine_tune_changed(_ sender: LinearSlider) {
        fine_tune_parameter?.setValue(-3 + sender.knobValue*(3 - -3), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.2f", fine_tune_parameter!.value)
        if (sender.displayText == String(format: "%.2f", -0.0)) {
            sender.displayText = String(format: "%.2f", 0.0)
        }
    }

    @IBAction func fine_tune_did_begin(_ sender: LinearSlider) {
        fine_tune_parameter?.setValue(fine_tune_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func fine_tune_did_end(_ sender: LinearSlider) {
        fine_tune_parameter?.setValue(-3 + sender.knobValue*(3 - -3), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.2f", fine_tune_parameter!.value)
        if (sender.displayText == String(format: "%.2f", -0.0)) {
            sender.displayText = String(format: "%.2f", 0.0)
        }
    }

    @IBAction func glide_rate_changed(_ sender: CircularSlider) {
        glide_rate_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", glide_rate_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func glide_rate_did_begin(_ sender: CircularSlider) {
        glide_rate_parameter?.setValue(glide_rate_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func glide_rate_did_end(_ sender: CircularSlider) {
        glide_rate_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", glide_rate_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func mw_amount_changed(_ sender: CircularSlider) {
        mw_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", mw_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func mw_amount_did_begin(_ sender: CircularSlider) {
        mw_amount_parameter?.setValue(mw_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func mw_amount_did_end(_ sender: CircularSlider) {
        mw_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", mw_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func on_amount_changed(_ sender: CircularSlider) {
        on_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", on_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func on_amount_did_begin(_ sender: CircularSlider) {
        on_amount_parameter?.setValue(on_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func on_amount_did_end(_ sender: CircularSlider) {
        on_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", on_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc1_octave_changed(_ sender: LinearSlider) {
        osc1_octave_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc1_octave_did_begin(_ sender: LinearSlider) {
        osc1_octave_parameter?.setValue(osc1_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc1_octave_did_end(_ sender: LinearSlider) {
        osc1_octave_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc1_wave_changed(_ sender: CircularSlider) {
        osc1_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc1_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc1_wave_did_begin(_ sender: CircularSlider) {
        osc1_wave_parameter?.setValue(osc1_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc1_wave_did_end(_ sender: CircularSlider) {
        osc1_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc1_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc2_octave_changed(_ sender: LinearSlider) {
        osc2_octave_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc2_octave_did_begin(_ sender: LinearSlider) {
        osc2_octave_parameter?.setValue(osc2_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc2_octave_did_end(_ sender: LinearSlider) {
        osc2_octave_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc2_wave_changed(_ sender: CircularSlider) {
        osc2_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc2_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc2_wave_did_begin(_ sender: CircularSlider) {
        osc2_wave_parameter?.setValue(osc2_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc2_wave_did_end(_ sender: CircularSlider) {
        osc2_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc2_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc3_octave_changed(_ sender: LinearSlider) {
        osc3_octave_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc3_octave_did_begin(_ sender: LinearSlider) {
        osc3_octave_parameter?.setValue(osc3_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc3_octave_did_end(_ sender: LinearSlider) {
        osc3_octave_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
        let names: [String] = [
            "32'",
            "16'",
            "8'",
            "4'",
            "2'",
            "1'",
        ]
        sender.displayText = names[sender.integerValue]
    }

    @IBAction func osc3_wave_changed(_ sender: CircularSlider) {
        osc3_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc3_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc3_wave_did_begin(_ sender: CircularSlider) {
        osc3_wave_parameter?.setValue(osc3_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc3_wave_did_end(_ sender: CircularSlider) {
        osc3_wave_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc3_wave_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc1_mix_changed(_ sender: CircularSlider) {
        osc1_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc1_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc1_mix_did_begin(_ sender: CircularSlider) {
        osc1_mix_parameter?.setValue(osc1_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc1_mix_did_end(_ sender: CircularSlider) {
        osc1_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc1_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc2_mix_changed(_ sender: CircularSlider) {
        osc2_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc2_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc2_mix_did_begin(_ sender: CircularSlider) {
        osc2_mix_parameter?.setValue(osc2_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc2_mix_did_end(_ sender: CircularSlider) {
        osc2_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc2_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc3_mix_changed(_ sender: CircularSlider) {
        osc3_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", osc3_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func osc3_mix_did_begin(_ sender: CircularSlider) {
        osc3_mix_parameter?.setValue(osc3_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func osc3_mix_did_end(_ sender: CircularSlider) {
        osc3_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", osc3_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func noise_mix_changed(_ sender: CircularSlider) {
        noise_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", noise_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func noise_mix_did_begin(_ sender: CircularSlider) {
        noise_mix_parameter?.setValue(noise_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func noise_mix_did_end(_ sender: CircularSlider) {
        noise_mix_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", noise_mix_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func cutoff_changed(_ sender: CircularSlider) {
        cutoff_parameter?.setValue(20*pow(2, 9.2288186904958808771943778029266*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.0f", cutoff_parameter!.value)
        if (sender.displayText == String(format: "%.0f", -0.0)) {
            sender.displayText = String(format: "%.0f", 0.0)
        }
        self.filtBodeView.frequency = cutoff_parameter!.value // Autogen HACK (caution: will not be generated by generate.pl)
    }

    @IBAction func cutoff_did_begin(_ sender: CircularSlider) {
        cutoff_parameter?.setValue(cutoff_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func cutoff_did_end(_ sender: CircularSlider) {
        cutoff_parameter?.setValue(20*pow(2, 9.2288186904958808771943778029266*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.0f", cutoff_parameter!.value)
        if (sender.displayText == String(format: "%.0f", -0.0)) {
            sender.displayText = String(format: "%.0f", 0.0)
        }
        self.filtBodeView.frequency = cutoff_parameter!.value // Autogen HACK (caution: will not be generated by generate.pl)
    }

    @IBAction func spacing_changed(_ sender: CircularSlider) {
        spacing_parameter?.setValue(-3 + sender.knobValue*(3 - -3), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", spacing_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func spacing_did_begin(_ sender: CircularSlider) {
        spacing_parameter?.setValue(spacing_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func spacing_did_end(_ sender: CircularSlider) {
        spacing_parameter?.setValue(-3 + sender.knobValue*(3 - -3), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", spacing_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func resonance_changed(_ sender: LinearSlider) {
        resonance_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", resonance_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
        self.filtBodeView.resonance = resonance_parameter!.value // HACK
        self.filtBodeView.setNeedsDisplay()
    }

    @IBAction func resonance_did_begin(_ sender: LinearSlider) {
        resonance_parameter?.setValue(resonance_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func resonance_did_end(_ sender: LinearSlider) {
        resonance_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", resonance_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
        self.filtBodeView.resonance = resonance_parameter!.value // HACK
        self.filtBodeView.setNeedsDisplay()
    }

    @IBAction func kb_cont_amount_changed(_ sender: LinearSlider) {
        kb_cont_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", kb_cont_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func kb_cont_amount_did_begin(_ sender: LinearSlider) {
        kb_cont_amount_parameter?.setValue(kb_cont_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func kb_cont_amount_did_end(_ sender: LinearSlider) {
        kb_cont_amount_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", kb_cont_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func filter_attack_changed(_ sender: CircularSlider) {
        filter_attack_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", filter_attack_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_attack_did_begin(_ sender: CircularSlider) {
        filter_attack_parameter?.setValue(filter_attack_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func filter_attack_did_end(_ sender: CircularSlider) {
        filter_attack_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", filter_attack_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_decay_changed(_ sender: CircularSlider) {
        filter_decay_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", filter_decay_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_decay_did_begin(_ sender: CircularSlider) {
        filter_decay_parameter?.setValue(filter_decay_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func filter_decay_did_end(_ sender: CircularSlider) {
        filter_decay_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", filter_decay_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_sustain_changed(_ sender: CircularSlider) {
        filter_sustain_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", filter_sustain_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func filter_sustain_did_begin(_ sender: CircularSlider) {
        filter_sustain_parameter?.setValue(filter_sustain_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func filter_sustain_did_end(_ sender: CircularSlider) {
        filter_sustain_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", filter_sustain_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func filter_release_changed(_ sender: CircularSlider) {
        filter_release_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", filter_release_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_release_did_begin(_ sender: CircularSlider) {
        filter_release_parameter?.setValue(filter_release_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func filter_release_did_end(_ sender: CircularSlider) {
        filter_release_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", filter_release_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func filter_amount_changed(_ sender: CircularSlider) {
        filter_amount_parameter?.setValue(-5 + sender.knobValue*(5 - -5), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", filter_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func filter_amount_did_begin(_ sender: CircularSlider) {
        filter_amount_parameter?.setValue(filter_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func filter_amount_did_end(_ sender: CircularSlider) {
        filter_amount_parameter?.setValue(-5 + sender.knobValue*(5 - -5), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", filter_amount_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func volume_attack_changed(_ sender: CircularSlider) {
        volume_attack_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", volume_attack_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func volume_attack_did_begin(_ sender: CircularSlider) {
        volume_attack_parameter?.setValue(volume_attack_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func volume_attack_did_end(_ sender: CircularSlider) {
        volume_attack_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", volume_attack_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func volume_decay_changed(_ sender: CircularSlider) {
        volume_decay_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", volume_decay_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func volume_decay_did_begin(_ sender: CircularSlider) {
        volume_decay_parameter?.setValue(volume_decay_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func volume_decay_did_end(_ sender: CircularSlider) {
        volume_decay_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", volume_decay_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func volume_sustain_changed(_ sender: CircularSlider) {
        volume_sustain_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", volume_sustain_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func volume_sustain_did_begin(_ sender: CircularSlider) {
        volume_sustain_parameter?.setValue(volume_sustain_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func volume_sustain_did_end(_ sender: CircularSlider) {
        volume_sustain_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", volume_sustain_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func volume_release_changed(_ sender: CircularSlider) {
        volume_release_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.3f", volume_release_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func volume_release_did_begin(_ sender: CircularSlider) {
        volume_release_parameter?.setValue(volume_release_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func volume_release_did_end(_ sender: CircularSlider) {
        volume_release_parameter?.setValue(pow(10, -3.0 + 4.0*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.3f", volume_release_parameter!.value)
        if (sender.displayText == String(format: "%.3f", -0.0)) {
            sender.displayText = String(format: "%.3f", 0.0)
        }
    }

    @IBAction func master_volume_changed(_ sender: CircularSlider) {
        master_volume_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%.1f", master_volume_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func master_volume_did_begin(_ sender: CircularSlider) {
        master_volume_parameter?.setValue(master_volume_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func master_volume_did_end(_ sender: CircularSlider) {
        master_volume_parameter?.setValue(0 + sender.knobValue*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%.1f", master_volume_parameter!.value)
        if (sender.displayText == String(format: "%.1f", -0.0)) {
            sender.displayText = String(format: "%.1f", 0.0)
        }
    }

    @IBAction func drift_amount_changed(_ sender: CircularSlider) {
        drift_amount_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        sender.displayText = String(format: "%d", sender.integerValue)
    }

    @IBAction func drift_amount_did_begin(_ sender: CircularSlider) {
        drift_amount_parameter?.setValue(drift_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }

    @IBAction func drift_amount_did_end(_ sender: CircularSlider) {
        drift_amount_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
        sender.displayText = String(format: "%d", sender.integerValue)
    }

    func add_double_tap_gesture_recognizers() {
        let pitch_range_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.pitch_range_double_tapped))
        pitch_range_gesture_recognizer.numberOfTapsRequired = 2
        pitch_range_slider.addGestureRecognizer(pitch_range_gesture_recognizer)

        let fine_tune_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.fine_tune_double_tapped))
        fine_tune_gesture_recognizer.numberOfTapsRequired = 2
        fine_tune_slider.addGestureRecognizer(fine_tune_gesture_recognizer)

        let glide_rate_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.glide_rate_double_tapped))
        glide_rate_gesture_recognizer.numberOfTapsRequired = 2
        glide_rate_knob.addGestureRecognizer(glide_rate_gesture_recognizer)

        let mw_amount_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.mw_amount_double_tapped))
        mw_amount_gesture_recognizer.numberOfTapsRequired = 2
        mw_amount_knob.addGestureRecognizer(mw_amount_gesture_recognizer)

        let on_amount_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.on_amount_double_tapped))
        on_amount_gesture_recognizer.numberOfTapsRequired = 2
        on_amount_knob.addGestureRecognizer(on_amount_gesture_recognizer)

        let osc1_octave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc1_octave_double_tapped))
        osc1_octave_gesture_recognizer.numberOfTapsRequired = 2
        osc1_octave_slider.addGestureRecognizer(osc1_octave_gesture_recognizer)

        let osc1_wave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc1_wave_double_tapped))
        osc1_wave_gesture_recognizer.numberOfTapsRequired = 2
        osc1_wave_knob.addGestureRecognizer(osc1_wave_gesture_recognizer)

        let osc2_octave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc2_octave_double_tapped))
        osc2_octave_gesture_recognizer.numberOfTapsRequired = 2
        osc2_octave_slider.addGestureRecognizer(osc2_octave_gesture_recognizer)

        let osc2_wave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc2_wave_double_tapped))
        osc2_wave_gesture_recognizer.numberOfTapsRequired = 2
        osc2_wave_knob.addGestureRecognizer(osc2_wave_gesture_recognizer)

        let osc3_octave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc3_octave_double_tapped))
        osc3_octave_gesture_recognizer.numberOfTapsRequired = 2
        osc3_octave_slider.addGestureRecognizer(osc3_octave_gesture_recognizer)

        let osc3_wave_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc3_wave_double_tapped))
        osc3_wave_gesture_recognizer.numberOfTapsRequired = 2
        osc3_wave_knob.addGestureRecognizer(osc3_wave_gesture_recognizer)

        let osc1_mix_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc1_mix_double_tapped))
        osc1_mix_gesture_recognizer.numberOfTapsRequired = 2
        osc1_mix_knob.addGestureRecognizer(osc1_mix_gesture_recognizer)

        let osc2_mix_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc2_mix_double_tapped))
        osc2_mix_gesture_recognizer.numberOfTapsRequired = 2
        osc2_mix_knob.addGestureRecognizer(osc2_mix_gesture_recognizer)

        let osc3_mix_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc3_mix_double_tapped))
        osc3_mix_gesture_recognizer.numberOfTapsRequired = 2
        osc3_mix_knob.addGestureRecognizer(osc3_mix_gesture_recognizer)

        let noise_mix_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.noise_mix_double_tapped))
        noise_mix_gesture_recognizer.numberOfTapsRequired = 2
        noise_mix_knob.addGestureRecognizer(noise_mix_gesture_recognizer)

        let cutoff_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.cutoff_double_tapped))
        cutoff_gesture_recognizer.numberOfTapsRequired = 2
        cutoff_knob.addGestureRecognizer(cutoff_gesture_recognizer)

        let spacing_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.spacing_double_tapped))
        spacing_gesture_recognizer.numberOfTapsRequired = 2
        spacing_knob.addGestureRecognizer(spacing_gesture_recognizer)

        let resonance_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.resonance_double_tapped))
        resonance_gesture_recognizer.numberOfTapsRequired = 2
        resonance_slider.addGestureRecognizer(resonance_gesture_recognizer)

        let kb_cont_amount_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.kb_cont_amount_double_tapped))
        kb_cont_amount_gesture_recognizer.numberOfTapsRequired = 2
        kb_cont_amount_slider.addGestureRecognizer(kb_cont_amount_gesture_recognizer)

        let filter_attack_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.filter_attack_double_tapped))
        filter_attack_gesture_recognizer.numberOfTapsRequired = 2
        filter_attack_knob.addGestureRecognizer(filter_attack_gesture_recognizer)

        let filter_decay_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.filter_decay_double_tapped))
        filter_decay_gesture_recognizer.numberOfTapsRequired = 2
        filter_decay_knob.addGestureRecognizer(filter_decay_gesture_recognizer)

        let filter_sustain_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.filter_sustain_double_tapped))
        filter_sustain_gesture_recognizer.numberOfTapsRequired = 2
        filter_sustain_knob.addGestureRecognizer(filter_sustain_gesture_recognizer)

        let filter_release_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.filter_release_double_tapped))
        filter_release_gesture_recognizer.numberOfTapsRequired = 2
        filter_release_knob.addGestureRecognizer(filter_release_gesture_recognizer)

        let filter_amount_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.filter_amount_double_tapped))
        filter_amount_gesture_recognizer.numberOfTapsRequired = 2
        filter_amount_knob.addGestureRecognizer(filter_amount_gesture_recognizer)

        let volume_attack_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.volume_attack_double_tapped))
        volume_attack_gesture_recognizer.numberOfTapsRequired = 2
        volume_attack_knob.addGestureRecognizer(volume_attack_gesture_recognizer)

        let volume_decay_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.volume_decay_double_tapped))
        volume_decay_gesture_recognizer.numberOfTapsRequired = 2
        volume_decay_knob.addGestureRecognizer(volume_decay_gesture_recognizer)

        let volume_sustain_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.volume_sustain_double_tapped))
        volume_sustain_gesture_recognizer.numberOfTapsRequired = 2
        volume_sustain_knob.addGestureRecognizer(volume_sustain_gesture_recognizer)

        let volume_release_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.volume_release_double_tapped))
        volume_release_gesture_recognizer.numberOfTapsRequired = 2
        volume_release_knob.addGestureRecognizer(volume_release_gesture_recognizer)

        let master_volume_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.master_volume_double_tapped))
        master_volume_gesture_recognizer.numberOfTapsRequired = 2
        master_volume_knob.addGestureRecognizer(master_volume_gesture_recognizer)

        let drift_amount_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.drift_amount_double_tapped))
        drift_amount_gesture_recognizer.numberOfTapsRequired = 2
        drift_amount_knob.addGestureRecognizer(drift_amount_gesture_recognizer)

    }

    @objc func pitch_range_double_tapped() {
        pitch_range_parameter?.setValue(pitch_range_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        pitch_range_parameter?.setValue(1 + 11, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        pitch_range_parameter?.setValue(1 + 11, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(pitch_range_parameter!.address, value: pitch_range_parameter!.value)
        print("pitch_range_double_tapped")
    }

    @objc func fine_tune_double_tapped() {
        fine_tune_parameter?.setValue(fine_tune_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        fine_tune_parameter?.setValue(-3 + 0.5*(3 - -3), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        fine_tune_parameter?.setValue(-3 + 0.5*(3 - -3), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(fine_tune_parameter!.address, value: fine_tune_parameter!.value)
        print("fine_tune_double_tapped")
    }

    @objc func glide_rate_double_tapped() {
        glide_rate_parameter?.setValue(glide_rate_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        glide_rate_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        glide_rate_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(glide_rate_parameter!.address, value: glide_rate_parameter!.value)
        print("glide_rate_double_tapped")
    }

    @objc func mw_amount_double_tapped() {
        mw_amount_parameter?.setValue(mw_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        mw_amount_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        mw_amount_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(mw_amount_parameter!.address, value: mw_amount_parameter!.value)
        print("mw_amount_double_tapped")
    }

    @objc func on_amount_double_tapped() {
        on_amount_parameter?.setValue(on_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        on_amount_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        on_amount_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(on_amount_parameter!.address, value: on_amount_parameter!.value)
        print("on_amount_double_tapped")
    }

    @objc func osc1_octave_double_tapped() {
        osc1_octave_parameter?.setValue(osc1_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc1_octave_parameter?.setValue(2, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc1_octave_parameter?.setValue(2, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc1_octave_parameter!.address, value: osc1_octave_parameter!.value)
        print("osc1_octave_double_tapped")
    }

    @objc func osc1_wave_double_tapped() {
        osc1_wave_parameter?.setValue(osc1_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc1_wave_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc1_wave_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc1_wave_parameter!.address, value: osc1_wave_parameter!.value)
        print("osc1_wave_double_tapped")
    }

    @objc func osc2_octave_double_tapped() {
        osc2_octave_parameter?.setValue(osc2_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_octave_parameter?.setValue(2, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_octave_parameter?.setValue(2, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc2_octave_parameter!.address, value: osc2_octave_parameter!.value)
        print("osc2_octave_double_tapped")
    }

    @objc func osc2_wave_double_tapped() {
        osc2_wave_parameter?.setValue(osc2_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_wave_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_wave_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc2_wave_parameter!.address, value: osc2_wave_parameter!.value)
        print("osc2_wave_double_tapped")
    }

    @objc func osc3_octave_double_tapped() {
        osc3_octave_parameter?.setValue(osc3_octave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_octave_parameter?.setValue(2, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_octave_parameter?.setValue(2, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc3_octave_parameter!.address, value: osc3_octave_parameter!.value)
        print("osc3_octave_double_tapped")
    }

    @objc func osc3_wave_double_tapped() {
        osc3_wave_parameter?.setValue(osc3_wave_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_wave_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_wave_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc3_wave_parameter!.address, value: osc3_wave_parameter!.value)
        print("osc3_wave_double_tapped")
    }

    @objc func osc1_mix_double_tapped() {
        osc1_mix_parameter?.setValue(osc1_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc1_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc1_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc1_mix_parameter!.address, value: osc1_mix_parameter!.value)
        print("osc1_mix_double_tapped")
    }

    @objc func osc2_mix_double_tapped() {
        osc2_mix_parameter?.setValue(osc2_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc2_mix_parameter!.address, value: osc2_mix_parameter!.value)
        print("osc2_mix_double_tapped")
    }

    @objc func osc3_mix_double_tapped() {
        osc3_mix_parameter?.setValue(osc3_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc3_mix_parameter!.address, value: osc3_mix_parameter!.value)
        print("osc3_mix_double_tapped")
    }

    @objc func noise_mix_double_tapped() {
        noise_mix_parameter?.setValue(noise_mix_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        noise_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        noise_mix_parameter?.setValue(0 + 0.75*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(noise_mix_parameter!.address, value: noise_mix_parameter!.value)
        print("noise_mix_double_tapped")
    }

    @objc func cutoff_double_tapped() {
        cutoff_parameter?.setValue(cutoff_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        cutoff_parameter?.setValue(20*pow(2, 9.2288186904958808771943778029266*0.75), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        cutoff_parameter?.setValue(20*pow(2, 9.2288186904958808771943778029266*0.75), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(cutoff_parameter!.address, value: cutoff_parameter!.value)
        print("cutoff_double_tapped")
    }

    @objc func spacing_double_tapped() {
        spacing_parameter?.setValue(spacing_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        spacing_parameter?.setValue(-3 + 0.5*(3 - -3), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        spacing_parameter?.setValue(-3 + 0.5*(3 - -3), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(spacing_parameter!.address, value: spacing_parameter!.value)
        print("spacing_double_tapped")
    }

    @objc func resonance_double_tapped() {
        resonance_parameter?.setValue(resonance_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        resonance_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        resonance_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(resonance_parameter!.address, value: resonance_parameter!.value)
        print("resonance_double_tapped")
    }

    @objc func kb_cont_amount_double_tapped() {
        kb_cont_amount_parameter?.setValue(kb_cont_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        kb_cont_amount_parameter?.setValue(0 + 1.0*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        kb_cont_amount_parameter?.setValue(0 + 1.0*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(kb_cont_amount_parameter!.address, value: kb_cont_amount_parameter!.value)
        print("kb_cont_amount_double_tapped")
    }

    @objc func filter_attack_double_tapped() {
        filter_attack_parameter?.setValue(filter_attack_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        filter_attack_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        filter_attack_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(filter_attack_parameter!.address, value: filter_attack_parameter!.value)
        print("filter_attack_double_tapped")
    }

    @objc func filter_decay_double_tapped() {
        filter_decay_parameter?.setValue(filter_decay_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        filter_decay_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        filter_decay_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(filter_decay_parameter!.address, value: filter_decay_parameter!.value)
        print("filter_decay_double_tapped")
    }

    @objc func filter_sustain_double_tapped() {
        filter_sustain_parameter?.setValue(filter_sustain_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        filter_sustain_parameter?.setValue(0 + 1.0*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        filter_sustain_parameter?.setValue(0 + 1.0*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(filter_sustain_parameter!.address, value: filter_sustain_parameter!.value)
        print("filter_sustain_double_tapped")
    }

    @objc func filter_release_double_tapped() {
        filter_release_parameter?.setValue(filter_release_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        filter_release_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        filter_release_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(filter_release_parameter!.address, value: filter_release_parameter!.value)
        print("filter_release_double_tapped")
    }

    @objc func filter_amount_double_tapped() {
        filter_amount_parameter?.setValue(filter_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        filter_amount_parameter?.setValue(-5 + 0.5*(5 - -5), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        filter_amount_parameter?.setValue(-5 + 0.5*(5 - -5), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(filter_amount_parameter!.address, value: filter_amount_parameter!.value)
        print("filter_amount_double_tapped")
    }

    @objc func volume_attack_double_tapped() {
        volume_attack_parameter?.setValue(volume_attack_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        volume_attack_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        volume_attack_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(volume_attack_parameter!.address, value: volume_attack_parameter!.value)
        print("volume_attack_double_tapped")
    }

    @objc func volume_decay_double_tapped() {
        volume_decay_parameter?.setValue(volume_decay_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        volume_decay_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        volume_decay_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(volume_decay_parameter!.address, value: volume_decay_parameter!.value)
        print("volume_decay_double_tapped")
    }

    @objc func volume_sustain_double_tapped() {
        volume_sustain_parameter?.setValue(volume_sustain_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        volume_sustain_parameter?.setValue(0 + 1.0*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        volume_sustain_parameter?.setValue(0 + 1.0*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(volume_sustain_parameter!.address, value: volume_sustain_parameter!.value)
        print("volume_sustain_double_tapped")
    }

    @objc func volume_release_double_tapped() {
        volume_release_parameter?.setValue(volume_release_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        volume_release_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        volume_release_parameter?.setValue(pow(10, -3.0 + 4.0*0.0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(volume_release_parameter!.address, value: volume_release_parameter!.value)
        print("volume_release_double_tapped")
    }

    @objc func master_volume_double_tapped() {
        master_volume_parameter?.setValue(master_volume_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        master_volume_parameter?.setValue(0 + 0.75*(10 - 0), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        master_volume_parameter?.setValue(0 + 0.75*(10 - 0), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(master_volume_parameter!.address, value: master_volume_parameter!.value)
        print("master_volume_double_tapped")
    }

    @objc func drift_amount_double_tapped() {
        drift_amount_parameter?.setValue(drift_amount_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        drift_amount_parameter?.setValue(0 + 64, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        drift_amount_parameter?.setValue(0 + 64, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(drift_amount_parameter!.address, value: drift_amount_parameter!.value)
        print("drift_amount_double_tapped")
    }

    func didTapMenu(_ section: String, name: String, row: Int) {
        print("menu: \(section), \(name), \(row)")
        dismiss(animated: true, completion: nil)
        if (section == "lfo_sync") {
            lfo_sync_parameter?.setValue(lfo_sync_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            lfo_sync_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            lfo_sync_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            lfo_sync_popup.displayText = name
            lfo_sync_popup.setNeedsDisplay()
            lfo_sync_value_switch()
        }
        if (section == "mw_source") {
            mw_source_parameter?.setValue(mw_source_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            mw_source_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            mw_source_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            mw_source_popup.displayText = name
            mw_source_popup.setNeedsDisplay()
        }
        if (section == "mw_destination") {
            mw_destination_parameter?.setValue(mw_destination_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            mw_destination_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            mw_destination_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            mw_destination_popup.displayText = name
            mw_destination_popup.setNeedsDisplay()
        }
        if (section == "mw_shaping") {
            mw_shaping_parameter?.setValue(mw_shaping_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            mw_shaping_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            mw_shaping_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            mw_shaping_popup.displayText = name
            mw_shaping_popup.setNeedsDisplay()
        }
        if (section == "on_source") {
            on_source_parameter?.setValue(on_source_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            on_source_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            on_source_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            on_source_popup.displayText = name
            on_source_popup.setNeedsDisplay()
        }
        if (section == "on_destination") {
            on_destination_parameter?.setValue(on_destination_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            on_destination_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            on_destination_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            on_destination_popup.displayText = name
            on_destination_popup.setNeedsDisplay()
        }
        if (section == "on_shaping") {
            on_shaping_parameter?.setValue(on_shaping_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            on_shaping_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            on_shaping_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            on_shaping_popup.displayText = name
            on_shaping_popup.setNeedsDisplay()
        }
        if (section == "mode") {
            mode_parameter?.setValue(mode_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            mode_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            mode_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            mode_popup.displayText = name
            mode_popup.setNeedsDisplay()
        }
        if (section == "lp_poles") {
            lp_poles_parameter?.setValue(lp_poles_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            lp_poles_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            lp_poles_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            lp_poles_popup.displayText = name
            lp_poles_popup.setNeedsDisplay()
        }
        if (section == "hp_poles") {
            hp_poles_parameter?.setValue(hp_poles_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            hp_poles_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            hp_poles_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            hp_poles_popup.displayText = name
            hp_poles_popup.setNeedsDisplay()
        }
        if (section == "filter_circuit") {
            filter_circuit_parameter?.setValue(filter_circuit_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            filter_circuit_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            filter_circuit_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            filter_circuit_popup.displayText = name
            filter_circuit_popup.setNeedsDisplay()
        }
        if (section == "noise_circuit") {
            noise_circuit_parameter?.setValue(noise_circuit_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            noise_circuit_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            noise_circuit_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            noise_circuit_popup.displayText = name
            noise_circuit_popup.setNeedsDisplay()
        }
        if (section == "gate") {
            gate_parameter?.setValue(gate_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            gate_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            gate_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            gate_popup.displayText = name
            gate_popup.setNeedsDisplay()
        }
        if (section == "kb_mode") {
            kb_mode_parameter?.setValue(kb_mode_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            kb_mode_parameter?.setValue(Float(row), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            kb_mode_parameter?.setValue(Float(row), originator: nil, atHostTime: 0, eventType: .release)
            kb_mode_popup.displayText = name
            kb_mode_popup.setNeedsDisplay()
        }
        custom_did_tap_menu(section, name: name, row: row)
    }

    // UI Elements
    @IBOutlet weak var pitch_range_slider: LinearSlider!
    @IBOutlet weak var lfo_sync_popup: DropdownBox!
    @IBOutlet weak var fine_tune_slider: LinearSlider!
    @IBOutlet weak var glide_rate_knob: CircularSlider!
    @IBOutlet weak var mw_source_popup: DropdownBox!
    @IBOutlet weak var mw_destination_popup: DropdownBox!
    @IBOutlet weak var mw_shaping_popup: DropdownBox!
    @IBOutlet weak var mw_amount_knob: CircularSlider!
    @IBOutlet weak var on_source_popup: DropdownBox!
    @IBOutlet weak var on_destination_popup: DropdownBox!
    @IBOutlet weak var on_shaping_popup: DropdownBox!
    @IBOutlet weak var on_amount_knob: CircularSlider!
    @IBOutlet weak var osc1_octave_slider: LinearSlider!
    @IBOutlet weak var osc1_wave_knob: CircularSlider!
    @IBOutlet weak var one_two_sync_button: Button!
    @IBOutlet weak var osc2_octave_slider: LinearSlider!
    @IBOutlet weak var osc2_wave_knob: CircularSlider!
    @IBOutlet weak var osc3_octave_slider: LinearSlider!
    @IBOutlet weak var osc3_wave_knob: CircularSlider!
    @IBOutlet weak var three_one_fm_button: Button!
    @IBOutlet weak var three_kb_control_button: Button!
    @IBOutlet weak var three_frequency_button: Button!
    @IBOutlet weak var osc1_mix_knob: CircularSlider!
    @IBOutlet weak var osc1_on_button: Button!
    @IBOutlet weak var osc2_mix_knob: CircularSlider!
    @IBOutlet weak var osc2_on_button: Button!
    @IBOutlet weak var osc3_mix_knob: CircularSlider!
    @IBOutlet weak var osc3_on_button: Button!
    @IBOutlet weak var noise_mix_knob: CircularSlider!
    @IBOutlet weak var noise_on_button: Button!
    @IBOutlet weak var cutoff_knob: CircularSlider!
    @IBOutlet weak var spacing_knob: CircularSlider!
    @IBOutlet weak var resonance_slider: LinearSlider!
    @IBOutlet weak var kb_cont_amount_slider: LinearSlider!
    @IBOutlet weak var mode_popup: DropdownBox!
    @IBOutlet weak var filter_attack_knob: CircularSlider!
    @IBOutlet weak var filter_decay_knob: CircularSlider!
    @IBOutlet weak var filter_sustain_knob: CircularSlider!
    @IBOutlet weak var filter_release_knob: CircularSlider!
    @IBOutlet weak var filter_amount_knob: CircularSlider!
    @IBOutlet weak var volume_attack_knob: CircularSlider!
    @IBOutlet weak var volume_decay_knob: CircularSlider!
    @IBOutlet weak var volume_sustain_knob: CircularSlider!
    @IBOutlet weak var volume_release_knob: CircularSlider!
    @IBOutlet weak var master_volume_knob: CircularSlider!
    @IBOutlet weak var lp_poles_popup: DropdownBox!
    @IBOutlet weak var hp_poles_popup: DropdownBox!
    @IBOutlet weak var filter_circuit_popup: DropdownBox!
    @IBOutlet weak var noise_circuit_popup: DropdownBox!
    @IBOutlet weak var gate_popup: DropdownBox!
    @IBOutlet weak var kb_mode_popup: DropdownBox!
    @IBOutlet weak var osc2_freq_sensitivity_button: Button!
    @IBOutlet weak var osc3_freq_sensitivity_button: Button!
    @IBOutlet weak var osc2_freq_semitones_button: Button!
    @IBOutlet weak var osc3_freq_semitones_button: Button!
    @IBOutlet weak var drift_amount_knob: CircularSlider!

    // %END_GENERATE%
    
    @IBOutlet weak var modButton: Button!
    @IBOutlet weak var oscButton: Button!
    @IBOutlet weak var mixButton: Button!
    @IBOutlet weak var filtButton: Button!
    @IBOutlet weak var envButton: Button!
    @IBOutlet weak var globButton: Button!
    @IBOutlet weak var modeDivider: UIView!
    
    // Modulation Mode
    @IBOutlet weak var lfoRateKnob: CircularSlider!
    @IBOutlet weak var modVikingLogo: UIImageView!
    @IBOutlet weak var modBlamsoftLogo: UIImageView!
    @IBOutlet weak var modLFOMWDivider: UIView!
    @IBOutlet weak var modMWOnDivider: UIView!
    @IBOutlet weak var lfoLabel: UILabel!
    @IBOutlet weak var mwBusLabel: UILabel!
    @IBOutlet weak var onBusLabel: UILabel!
    
    // Oscillator Mode
    @IBOutlet weak var osc1Label: UILabel!
    @IBOutlet weak var osc12Divider: UIView!
    @IBOutlet weak var osc2Label: UILabel!
    @IBOutlet weak var osc2FrequencyKnob: CircularSlider!
    @IBOutlet weak var osc23Divider: UIView!
    @IBOutlet weak var osc3Label: UILabel!
    @IBOutlet weak var osc3FrequencyKnob: CircularSlider!
    @IBOutlet weak var oscButtonsDivider: UIView!
    @IBOutlet weak var oscVikingLogo: UIImageView!
    
    // Mix Mode
    @IBOutlet weak var mixOsc1Label: UILabel!
    @IBOutlet weak var mixOsc2Label: UILabel!
    @IBOutlet weak var mixOsc3Label: UILabel!
    @IBOutlet weak var mixNoiseLabel: UILabel!
    @IBOutlet weak var mixBlamsoftLogo: UIImageView!
    @IBOutlet weak var mixOsc12Divider: UIView!
    @IBOutlet weak var mixOsc23Divider: UIView!
    @IBOutlet weak var mixOsc3NoiseDivider: UIView!
    
    // Filter Mode
    @IBOutlet weak var filtBlamsoftLogo: UIImageView!
    @IBOutlet weak var filtBodeView: FilterView!
    
    // Envelope Mode
    @IBOutlet weak var envVikingLogo: UIImageView!
    @IBOutlet weak var envBlamsoftLogo: UIImageView!
    @IBOutlet weak var envFiltAmpDivider: UIView!
    @IBOutlet weak var envFilterLabel: UILabel!
    @IBOutlet weak var envAmpLabel: UILabel!
    
    // Global Mode
    @IBOutlet weak var globTuningLabel: UILabel!
    @IBOutlet weak var globKeyboardLabel: UILabel!
    @IBOutlet weak var globNoiseLabel: UILabel!
    @IBOutlet weak var globOutputLabel: UILabel!
    @IBOutlet weak var globTuningKBDivider: UIView!
    @IBOutlet weak var globKBNoiseOutputDivider: UIView!
    @IBOutlet weak var globNoiseOutputDivider: UIView!
    @IBOutlet weak var globVikingLogo: UIImageView!
    @IBOutlet weak var globBlamsoftLogo: UIImageView!
    
    @IBAction func lfo_rate_changed(_ sender: CircularSlider) {
        if (lfo_sync_parameter?.value < 3) {
            // normal
            lfo_rate_normal_parameter?.setValue(0.2*pow(2, 7.9657842846620870436109582884682*sender.knobValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            sender.displayText = String(format: "%.1f", lfo_rate_normal_parameter!.value)
        }
        else {
            // synced
            lfo_rate_synced_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            let names: [String] = [
                "16/4",
                "12/4",
                "8/4",
                "7/4",
                "3/2",
                "5/4",
                "4/4",
                "3/4",
                "1/2",
                "3/8",
                "1/4",
                "3/16",
                "1/8T",
                "1/8",
                "1/16T",
                "1/16",
                "1/32T",
                "1/32",
                "1/64",
                "1/128",

            ]
            sender.displayText = names[sender.integerValue]
        }
    }
    
    @IBAction func lfo_rate_did_begin(_ sender: CircularSlider) {
        if (lfo_sync_parameter?.value < 3) {
            // normal
            lfo_rate_normal_parameter?.setValue(lfo_rate_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        }
        else {
            // synced
            lfo_rate_synced_parameter?.setValue(lfo_rate_synced_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        }
    }
    
    @IBAction func lfo_rate_did_end(_ sender: CircularSlider) {
        if (lfo_sync_parameter?.value < 3) {
            // normal
            lfo_rate_normal_parameter?.setValue(0.2*pow(2, 7.9657842846620870436109582884682*sender.knobValue), originator: nil, atHostTime: 0, eventType: .release)
            sender.displayText = String(format: "%.1f", lfo_rate_normal_parameter!.value)
        }
        else {
            // synced
            lfo_rate_synced_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
            let names: [String] = [
                "16/4",
                "12/4",
                "8/4",
                "7/4",
                "3/2",
                "5/4",
                "4/4",
                "3/4",
                "1/2",
                "3/8",
                "1/4",
                "3/16",
                "1/8T",
                "1/8",
                "1/16T",
                "1/16",
                "1/32T",
                "1/32",
                "1/64",
                "1/128",

            ]
            sender.displayText = names[sender.integerValue]
        }
    }
    
    func lfo_sync_value_switch() {
        if (lfo_sync_parameter?.value < 3) {
            // normal
            lfoRateKnob.stepped = false
            lfoRateKnob.displayText = String(format: "%.1f", lfo_rate_normal_parameter!.value)
            lfoRateKnob.knobValue = (1/7.9657842846620870436109582884682)*log10(lfo_rate_normal_parameter!.value/0.2)/log10(2)
        }
        else {
            // synced
            lfoRateKnob.stepped = true
            lfoRateKnob.integerValue = Int(lfo_rate_synced_parameter!.value)
            lfoRateKnob.knobValue = Float(lfoRateKnob.integerValue)/19
            let names: [String] = [
                "16/4",
                "12/4",
                "8/4",
                "7/4",
                "3/2",
                "5/4",
                "4/4",
                "3/4",
                "1/2",
                "3/8",
                "1/4",
                "3/16",
                "1/8T",
                "1/8",
                "1/16T",
                "1/16",
                "1/32T",
                "1/32",
                "1/64",
                "1/128",
                
            ]
            lfoRateKnob.displayText = names[lfoRateKnob.integerValue]
        }
        lfoRateKnob.setNeedsDisplay()
    }
    
    @IBAction func osc2_semi_changed(_ sender: Button) {
        if (osc2_freq_semitones_button.pushed) {
            osc2FrequencyKnob.stepped = true
            osc2FrequencyKnob.integerValue = Int(round(osc2_freq_normal_parameter!.value))
            osc2_freq_normal_parameter?.setValue(osc2_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            osc2_freq_normal_parameter?.setValue(Float(osc2FrequencyKnob.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            osc2_freq_normal_parameter?.setValue(Float(osc2FrequencyKnob.integerValue), originator: nil, atHostTime: 0, eventType: .release)
            // turn fine off if needed
            if (osc2_freq_sensitivity_button.pushed) {
                osc2_freq_sensitivity_button.pushed = false
                osc2_freq_sensitivity_button.setNeedsDisplay()
                osc2_freq_sensitivity_parameter?.setValue(osc2_freq_sensitivity_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
                osc2_freq_sensitivity_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
                osc2_freq_sensitivity_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
                osc2_freq_sensitivity_value_switch()
            }
        }
        else {
            osc2FrequencyKnob.stepped = false
        }
        osc2FrequencyKnob.setNeedsDisplay()
    }
    
    @IBAction func osc2_fine_changed(_ sender: Button) {
        if (osc2_freq_sensitivity_button.pushed) {
            osc2FrequencyKnob.stepped = false
            // turn semi off if needed
            if (osc2_freq_semitones_button.pushed) {
                osc2_freq_semitones_button.pushed = false
                osc2_freq_semitones_button.setNeedsDisplay()
                osc2_freq_semitones_parameter?.setValue(osc2_freq_semitones_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
                osc2_freq_semitones_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
                osc2_freq_semitones_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
            }
        }
        osc2FrequencyKnob.setNeedsDisplay()
    }
    
    @IBAction func osc2_frequency_changed(_ sender: CircularSlider) {
        if (osc2_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc2_freq_sensitive_parameter?.setValue(-0.7 + sender.knobValue*2*0.7, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            sender.displayText = String(format: "%.2f", osc2_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            if (osc2_freq_semitones_button.pushed) {
                osc2_freq_normal_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            }
            else {
                osc2_freq_normal_parameter?.setValue(-7 + sender.knobValue*2*7, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            }
            sender.displayText = String(format: "%.1f", osc2_freq_normal_parameter!.value)
        }
    }
    
    @IBAction func osc2_frequency_did_begin(_ sender: CircularSlider) {
        if (osc2_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc2_freq_sensitive_parameter?.setValue(osc2_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        }
        else {
            // normal
            if (osc2_freq_semitones_button.pushed) {
                osc2_freq_normal_parameter?.setValue(osc2_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            }
            else {
                osc2_freq_normal_parameter?.setValue(osc2_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            }
        }
    }
    
    @IBAction func osc2_frequency_did_end(_ sender: CircularSlider) {
        if (osc2_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc2_freq_sensitive_parameter?.setValue(-0.7 + sender.knobValue*2*0.7, originator: nil, atHostTime: 0, eventType: .release)
            sender.displayText = String(format: "%.2f", osc2_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            if (osc2_freq_semitones_button.pushed) {
                osc2_freq_normal_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
            }
            else {
                osc2_freq_normal_parameter?.setValue(-7 + sender.knobValue*2*7, originator: nil, atHostTime: 0, eventType: .release)
            }
            sender.displayText = String(format: "%.1f", osc2_freq_normal_parameter!.value)
        }
    }
    
    func osc2_freq_sensitivity_value_switch() {
        if (osc2_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc2FrequencyKnob.knobValue = (osc2_freq_sensitive_parameter!.value + 0.7)/(2*0.7)
            osc2FrequencyKnob.displayText = String(format: "%.2f", osc2_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            osc2FrequencyKnob.knobValue = (osc2_freq_normal_parameter!.value + 7)/(2*7)
            osc2FrequencyKnob.integerValue = Int(round(osc2_freq_normal_parameter!.value))
            osc2FrequencyKnob.displayText = String(format: "%.1f", osc2_freq_normal_parameter!.value)
        }
        osc2FrequencyKnob.setNeedsDisplay()
    }
    
    @IBAction func osc3_semi_changed(_ sender: Button) {
        if (osc3_freq_semitones_button.pushed) {
            osc3FrequencyKnob.stepped = true
            osc3FrequencyKnob.integerValue = Int(round(osc3_freq_normal_parameter!.value))
            osc3_freq_normal_parameter?.setValue(osc3_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            osc3_freq_normal_parameter?.setValue(Float(osc3FrequencyKnob.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            osc3_freq_normal_parameter?.setValue(Float(osc3FrequencyKnob.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .release)
            // turn fine off if needed
            if (osc3_freq_sensitivity_button.pushed) {
                osc3_freq_sensitivity_button.pushed = false
                osc3_freq_sensitivity_button.setNeedsDisplay()
                osc3_freq_sensitivity_parameter?.setValue(osc3_freq_sensitivity_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
                osc3_freq_sensitivity_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
                osc3_freq_sensitivity_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
                osc3_freq_sensitivity_value_switch()
            }
        }
        else {
            osc3FrequencyKnob.stepped = false
        }
        osc3FrequencyKnob.setNeedsDisplay()
    }
    
    @IBAction func osc3_fine_changed(_ sender: Button) {
        if (osc3_freq_sensitivity_button.pushed) {
            osc3FrequencyKnob.stepped = false
            // turn semi off if needed
            if (osc3_freq_semitones_button.pushed) {
                osc3_freq_semitones_button.pushed = false
                osc3_freq_semitones_button.setNeedsDisplay()
                osc3_freq_semitones_parameter?.setValue(osc3_freq_semitones_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
                osc3_freq_semitones_parameter?.setValue(0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
                osc3_freq_semitones_parameter?.setValue(0, originator: nil, atHostTime: 0, eventType: .release)
            }
        }
        osc3FrequencyKnob.setNeedsDisplay()
    }
    
    @IBAction func osc3_frequency_changed(_ sender: CircularSlider) {
        if (osc3_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc3_freq_sensitive_parameter?.setValue(-0.7 + sender.knobValue*2*0.7, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            sender.displayText = String(format: "%.2f", osc3_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            if (osc3_freq_semitones_button.pushed) {
                osc3_freq_normal_parameter?.setValue(Float(sender.integerValue), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            }
            else {
                osc3_freq_normal_parameter?.setValue(-7 + sender.knobValue*2*7, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
            }
            sender.displayText = String(format: "%.1f", osc3_freq_normal_parameter!.value)
        }
    }
    
    @IBAction func osc3_frequency_did_begin(_ sender: CircularSlider) {
        if (osc3_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc3_freq_sensitive_parameter?.setValue(osc3_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        }
        else {
            // normal
            if (osc3_freq_semitones_button.pushed) {
                osc3_freq_normal_parameter?.setValue(osc3_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            }
            else {
                osc3_freq_normal_parameter?.setValue(osc3_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
            }
        }
    }
    
    @IBAction func osc3_frequency_did_end(_ sender: CircularSlider) {
        if (osc3_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc3_freq_sensitive_parameter?.setValue(-0.7 + sender.knobValue*2*0.7, originator: nil, atHostTime: 0, eventType: .release)
            sender.displayText = String(format: "%.2f", osc3_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            if (osc3_freq_semitones_button.pushed) {
                osc3_freq_normal_parameter?.setValue(Float(sender.integerValue), originator: nil, atHostTime: 0, eventType: .release)
            }
            else {
                osc3_freq_normal_parameter?.setValue(-7 + sender.knobValue*2*7, originator: nil, atHostTime: 0, eventType: .release)
            }
            sender.displayText = String(format: "%.1f", osc3_freq_normal_parameter!.value)
        }
    }
    
    func osc3_freq_sensitivity_value_switch() {
        if (osc3_freq_sensitivity_parameter?.value > 0) {
            // fine
            osc3FrequencyKnob.knobValue = (osc3_freq_sensitive_parameter!.value + 0.7)/(2*0.7)
            osc3FrequencyKnob.displayText = String(format: "%.2f", osc3_freq_sensitive_parameter!.value)
        }
        else {
            // normal
            osc3FrequencyKnob.knobValue = (osc3_freq_normal_parameter!.value + 7)/(2*7)
            osc3FrequencyKnob.integerValue = Int(round(osc3_freq_normal_parameter!.value))
            osc3FrequencyKnob.displayText = String(format: "%.1f", osc3_freq_normal_parameter!.value)
        }
        osc3FrequencyKnob.setNeedsDisplay()
    }
    
    // Filter display change functions
    
    func filterView(_ filterView: FilterView, changedFrequency value: Float) {
        cutoff_parameter?.setValue(value, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        parameterObserver(cutoff_parameter!.address, value: value)
    }
    
    func filterView(_ filterView: FilterView, changedResonance value: Float) {
        resonance_parameter?.setValue(value, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        parameterObserver(resonance_parameter!.address, value: value)
    }
    
    // Filter display begin functions
    
    func filterView(_ filterView: FilterView, didBeginFrequency _: Float) {
        cutoff_parameter?.setValue(cutoff_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }
    
    func filterView(_ filterView: FilterView, didBeginResonance _: Float) {
        resonance_parameter?.setValue(resonance_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
    }
    
    // Filter display end functions
    
    func filterView(_ filterView: FilterView, didEndFrequency value: Float) {
        cutoff_parameter?.setValue(value, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(cutoff_parameter!.address, value: value)
    }
    
    func filterView(_ filterView: FilterView, didEndResonance value: Float) {
        resonance_parameter?.setValue(value, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(resonance_parameter!.address, value: value)
    }
    
    func custom_parameter_observer(_ address: AUParameterAddress, value: AUValue) -> Void {
        if address == self.cutoff_parameter!.address {
            self.filtBodeView.frequency = value
        }
        if address == self.resonance_parameter!.address {
            self.filtBodeView.resonance = value
        }
        if address == self.spacing_parameter!.address {
            self.filtBodeView.spacing = value
        }
        if address == self.mode_parameter!.address {
            self.filtBodeView.mode = Int(value)
        }
        if address == self.lp_poles_parameter!.address {
            self.filtBodeView.lpPoles = Int(value) + 1
        }
        if address == self.hp_poles_parameter!.address {
            self.filtBodeView.hpPoles = Int(value) + 1
        }
        if address == self.env_mod_parameter!.address {
            // GarageBand HACK!!!
            self.view.setNeedsLayout()
        }
    }
    
    func custom_did_tap_menu(_ section: String, name: String, row: Int) {
        if (section == "mode") {
            self.filtBodeView.mode = row
        }
        if (section == "lp_poles") {
            self.filtBodeView.lpPoles = row + 1
        }
        if (section == "hp_poles") {
            self.filtBodeView.hpPoles = row + 1
        }
    }
    
    // Custom double taps
    
    func custom_add_double_tap_gesture_recognizers() {
        let lfo_rate_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.lfo_rate_double_tapped))
        lfo_rate_gesture_recognizer.numberOfTapsRequired = 2
        lfoRateKnob.addGestureRecognizer(lfo_rate_gesture_recognizer)
        
        let osc2_frequency_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc2_frequency_double_tapped))
        osc2_frequency_gesture_recognizer.numberOfTapsRequired = 2
        osc2FrequencyKnob.addGestureRecognizer(osc2_frequency_gesture_recognizer)
        
        let osc3_frequency_gesture_recognizer = UITapGestureRecognizer(target: self, action: #selector(VikingViewController.osc3_frequency_double_tapped))
        osc3_frequency_gesture_recognizer.numberOfTapsRequired = 2
        osc3FrequencyKnob.addGestureRecognizer(osc3_frequency_gesture_recognizer)
    }
    
    @objc func lfo_rate_double_tapped() {
        lfo_rate_normal_parameter?.setValue(lfo_rate_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        lfo_rate_normal_parameter?.setValue(0.2*pow(2, 7.9657842846620870436109582884682*0.25), originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        lfo_rate_normal_parameter?.setValue(0.2*pow(2, 7.9657842846620870436109582884682*0.25), originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(lfo_rate_normal_parameter!.address, value: lfo_rate_normal_parameter!.value)
        
        lfo_rate_synced_parameter?.setValue(lfo_rate_synced_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        lfo_rate_synced_parameter?.setValue(6, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        lfo_rate_synced_parameter?.setValue(6, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(lfo_rate_synced_parameter!.address, value: lfo_rate_synced_parameter!.value)
        print("lfo_rate_double_tapped")
    }
    
    @objc func osc2_frequency_double_tapped() {
        osc2_freq_normal_parameter?.setValue(osc2_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_freq_normal_parameter?.setValue(0.0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_freq_normal_parameter?.setValue(0.0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc2_freq_normal_parameter!.address, value: osc2_freq_normal_parameter!.value)
        
        osc2_freq_sensitive_parameter?.setValue(osc2_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc2_freq_sensitive_parameter?.setValue(0.0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc2_freq_sensitive_parameter?.setValue(0.0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc2_freq_sensitive_parameter!.address, value: osc2_freq_sensitive_parameter!.value)
        print("osc2_frequency_double_tapped")
    }
    
    @objc func osc3_frequency_double_tapped() {
        osc3_freq_normal_parameter?.setValue(osc3_freq_normal_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_freq_normal_parameter?.setValue(0.0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_freq_normal_parameter?.setValue(0.0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc3_freq_normal_parameter!.address, value: osc3_freq_normal_parameter!.value)
        
        osc3_freq_sensitive_parameter?.setValue(osc3_freq_sensitive_parameter!.value, originator: parameterObserverToken!, atHostTime: 0, eventType: .touch)
        osc3_freq_sensitive_parameter?.setValue(0.0, originator: parameterObserverToken!, atHostTime: 0, eventType: .value)
        osc3_freq_sensitive_parameter?.setValue(0.0, originator: nil, atHostTime: 0, eventType: .release)
        parameterObserver(osc3_freq_sensitive_parameter!.address, value: osc3_freq_sensitive_parameter!.value)
        print("osc3_frequency_double_tapped")
    }
}
