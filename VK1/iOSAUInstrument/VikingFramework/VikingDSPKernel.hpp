/*
	<samplecode>
		<abstract>
			A DSPKernel subclass implementing the realtime signal processing portion of the Viking audio unit.
		</abstract>
	</samplecode>
*/

#ifndef FilterDSPKernel_hpp
#define FilterDSPKernel_hpp

#import "JukeboxTypes.h"
#import "properties.h"
#import "outputs.h"
#import "dsp.h"
#import "DSPKernel.hpp"
#import "ParameterRamper.hpp"
#import <cmath>

class VikingDSPKernel : public DSPKernel {
public:
    AUAudioFrameCount maximumFramesToRender = 512;

    void allocateScratch(AUAudioFrameCount frames) {
        AUAudioFrameCount needed = frames > 4096 ? frames : 4096;
        if (needed == scratchFrames && outputl != nullptr) {
            return;
        }
        delete[] outputl;
        delete[] outputl_prev;
        delete[] outputr;
        delete[] outputr_prev;
        outputl = new float[needed];
        outputl_prev = new float[needed];
        outputr = new float[needed];
        outputr_prev = new float[needed];
        scratchFrames = needed;
    }
	
    void init(int channelCount, double inSampleRate) {
        if (std::isfinite(inSampleRate) && inSampleRate > 0.0) {
            sampleRate = float(inSampleRate);
        }
        properties->tempo = 128;
        channelCount_ = channelCount;
	}
	
	void reset() {
        // Keep the host sample rate set by init(). Clearing both voices drops
        // sounding notes and the previous crossfade without changing parameters.
        state->reset();
        state_prev->reset();
        cross_fader = 1.0f;
	}
	
	void setBuffers(AudioBufferList* inBufferList, AudioBufferList* outBufferList) {
		inBufferListPtr = inBufferList;
		outBufferListPtr = outBufferList;
	}
    
    void setMusicalContext(double currentTempo, double currentBeatPosition) {
        properties->tempo = currentTempo;
        state->transport(currentBeatPosition*4*240*16);
        //NSLog(@"setMusicalContext: %f, %f", currentTempo, currentBeatPosition);
    }
    
    void handleMIDIEvent(AUMIDIEvent const& midiEvent) override {
        //NSLog(@"midiEvent data: %d, %d, %d", midiEvent.data[0], midiEvent.data[1], midiEvent.data[2]);
        if (midiEvent.data[0] >= 144 && midiEvent.data[0] <= 159) { // note on
            state->note(0, midiEvent.data[1], midiEvent.data[2]);
        }
        else if (midiEvent.data[0] >= 128 && midiEvent.data[0] <= 143) { // note off
            state->note(0, midiEvent.data[1], 0);
        }
        else if (midiEvent.data[0] >= 176 && midiEvent.data[0] <= 191) { // CC
            if (midiEvent.data[1] == 1) { // mod wheel
                properties->mod_wheel_with_cv = midiEvent.data[2]/127.0;
            }
        }
        else if (midiEvent.data[0] >= 224 && midiEvent.data[0] <= 239) { // pitch bend
            properties->pitch_bend_with_cv = (midiEvent.data[2] + midiEvent.data[1]/127.0)/127.0;
        }
        else if (midiEvent.data[0] >= 208 && midiEvent.data[0] <= 223) { // pressure
            properties->pressure_with_cv = midiEvent.data[1]/127.0;
        }
    }
	
	void process(AUAudioFrameCount frameCount, AUAudioFrameCount bufferOffset) override {
        // A request larger than the scratch buffers is rendered in pieces so
        // it cannot write past those arrays.
        while (frameCount > scratchFrames) {
            process(scratchFrames, bufferOffset);
            frameCount -= scratchFrames;
            bufferOffset += scratchFrames;
        }
        if (properties->osc1_on != osc1_on_value ||
            properties->osc2_on != osc2_on_value ||
            properties->osc3_on != osc3_on_value ||
            properties->noise_on != noise_on_value ||
            properties->mode != mode_value ||
            properties->lp_poles != lp_poles_value ||
            properties->hp_poles != hp_poles_value ||
            properties->filter_circuit != filter_circuit_value ||
            properties->env_mod != env_mod_value) {
            // initiate cross fade
            cross_fader = 0;
            data_t *properties_swap = properties;
            properties = properties_prev;
            properties_prev = properties_swap;
            properties->copy(properties_prev);
            outputs_t *outputs_swap = outputs;
            outputs = outputs_prev;
            outputs_prev = outputs_swap;
            dsp_t *state_swap = state;
            state = state_prev;
            state_prev = state_swap;
            state->init(state_prev);
        }
       
        // For each sample
        for (int frameIndex = 0; frameIndex < frameCount; frameIndex++) {
            
            // connections
            properties->audio_out_left_connected = true;
            properties->audio_out_right_connected = true;
            
            // properties
            properties->system_sample_rate = sampleRate;
            properties->master_tune_value = 440;
            
            // %GENERATE_PROPERTY_UPDATES%
            properties->pitch_range = pitch_range_value - 1;
            properties->pitch_range_value = pitch_range_value - 1;
            float lfo_rate_normal_value = lfo_rate_normal_ramper.getStep();
            if (lfo_rate_normal_value != lfo_rate_normal_value_prev) {
                properties->lfo_rate_normal_with_cv = (1/7.9657842846620870436109582884682)*log10(lfo_rate_normal_value/0.2)/log10(2) ;
                lfo_rate_normal_value_prev = lfo_rate_normal_value;
            }
            properties->lfo_rate_synced = lfo_rate_synced_value;
            properties->lfo_sync = lfo_sync_value;
            properties->fine_tune_value = fine_tune_ramper.getStep();
            properties->fine_tune = (properties->fine_tune_value - -3)/(3 - -3);
            properties->glide_rate_value = glide_rate_ramper.getStep();
            properties->glide_rate = (properties->glide_rate_value - 0)/(10 - 0);
            properties->mw_source = mw_source_value;
            properties->mw_destination = mw_destination_value;
            properties->mw_shaping = mw_shaping_value;
            float mw_amount_value = mw_amount_ramper.getStep();
            properties->mw_amount = (mw_amount_value - 0)/(10 - 0);
            properties->on_source = on_source_value;
            properties->on_destination = on_destination_value;
            properties->on_shaping = on_shaping_value;
            float on_amount_value = on_amount_ramper.getStep();
            properties->on_amount = (on_amount_value - 0)/(10 - 0);
            properties->osc1_octave = osc1_octave_value;
            float osc1_wave_value = osc1_wave_ramper.getStep();
            properties->osc1_wave_with_cv = (osc1_wave_value - 0)/(10 - 0);
            properties->one_two_sync = one_two_sync_value;
            float osc2_freq_normal_value = osc2_freq_normal_ramper.getStep();
            properties->osc2_freq_normal = (osc2_freq_normal_value - -7)/(7 - -7);
            float osc2_freq_sensitive_value = osc2_freq_sensitive_ramper.getStep();
            properties->osc2_freq_sensitive = (osc2_freq_sensitive_value - -0.7)/(0.7 - -0.7);
            properties->osc2_octave = osc2_octave_value;
            float osc2_wave_value = osc2_wave_ramper.getStep();
            properties->osc2_wave_with_cv = (osc2_wave_value - 0)/(10 - 0);
            float osc3_freq_normal_value = osc3_freq_normal_ramper.getStep();
            properties->osc3_freq_normal = (osc3_freq_normal_value - -7)/(7 - -7);
            float osc3_freq_sensitive_value = osc3_freq_sensitive_ramper.getStep();
            properties->osc3_freq_sensitive = (osc3_freq_sensitive_value - -0.7)/(0.7 - -0.7);
            properties->osc3_octave = osc3_octave_value;
            float osc3_wave_value = osc3_wave_ramper.getStep();
            properties->osc3_wave_with_cv = (osc3_wave_value - 0)/(10 - 0);
            properties->three_one_fm = three_one_fm_value;
            properties->three_kb_control = three_kb_control_value;
            properties->three_frequency = three_frequency_value;
            float osc1_mix_value = osc1_mix_ramper.getStep();
            properties->osc1_mix = (osc1_mix_value - 0)/(10 - 0);
            properties->osc1_on = osc1_on_value;
            float osc2_mix_value = osc2_mix_ramper.getStep();
            properties->osc2_mix = (osc2_mix_value - 0)/(10 - 0);
            properties->osc2_on = osc2_on_value;
            float osc3_mix_value = osc3_mix_ramper.getStep();
            properties->osc3_mix = (osc3_mix_value - 0)/(10 - 0);
            properties->osc3_on = osc3_on_value;
            float noise_mix_value = noise_mix_ramper.getStep();
            properties->noise_mix = (noise_mix_value - 0)/(10 - 0);
            properties->noise_on = noise_on_value;
            float cutoff_value = cutoff_ramper.getStep();
            if (cutoff_value != cutoff_value_prev) {
                properties->cutoff_with_cv = log10(cutoff_value/20)/log10(2)/9.2288186904958808771943778029266 ;
                cutoff_value_prev = cutoff_value;
            }
            float spacing_value = spacing_ramper.getStep();
            properties->spacing = (spacing_value - -3)/(3 - -3);
            float resonance_value = resonance_ramper.getStep();
            properties->resonance_with_cv = (resonance_value - 0)/(10 - 0);
            float kb_cont_amount_value = kb_cont_amount_ramper.getStep();
            properties->kb_cont_amount = (kb_cont_amount_value - 0)/(10 - 0);
            properties->mode = mode_value;
            float filter_attack_value = filter_attack_ramper.getStep();
            if (filter_attack_value != filter_attack_value_prev) {
                properties->filter_attack_with_cv = 0.25*(log10(filter_attack_value) + 3.0) ;
                filter_attack_value_prev = filter_attack_value;
            }
            float filter_decay_value = filter_decay_ramper.getStep();
            if (filter_decay_value != filter_decay_value_prev) {
                properties->filter_decay_with_cv = 0.25*(log10(filter_decay_value) + 3.0) ;
                filter_decay_value_prev = filter_decay_value;
            }
            float filter_sustain_value = filter_sustain_ramper.getStep();
            properties->filter_sustain = (filter_sustain_value - 0)/(10 - 0);
            float filter_release_value = filter_release_ramper.getStep();
            if (filter_release_value != filter_release_value_prev) {
                properties->filter_release_with_cv = 0.25*(log10(filter_release_value) + 3.0) ;
                filter_release_value_prev = filter_release_value;
            }
            float filter_amount_value = filter_amount_ramper.getStep();
            properties->filter_amount = (filter_amount_value - -5)/(5 - -5);
            float volume_attack_value = volume_attack_ramper.getStep();
            if (volume_attack_value != volume_attack_value_prev) {
                properties->volume_attack_with_cv = 0.25*(log10(volume_attack_value) + 3.0) ;
                volume_attack_value_prev = volume_attack_value;
            }
            float volume_decay_value = volume_decay_ramper.getStep();
            if (volume_decay_value != volume_decay_value_prev) {
                properties->volume_decay_with_cv = 0.25*(log10(volume_decay_value) + 3.0) ;
                volume_decay_value_prev = volume_decay_value;
            }
            float volume_sustain_value = volume_sustain_ramper.getStep();
            properties->volume_sustain = (volume_sustain_value - 0)/(10 - 0);
            float volume_release_value = volume_release_ramper.getStep();
            if (volume_release_value != volume_release_value_prev) {
                properties->volume_release_with_cv = 0.25*(log10(volume_release_value) + 3.0) ;
                volume_release_value_prev = volume_release_value;
            }
            float master_volume_value = master_volume_ramper.getStep();
            properties->master_volume_with_cv = (master_volume_value - 0)/(10 - 0);
            properties->lp_poles = lp_poles_value;
            properties->hp_poles = hp_poles_value;
            properties->filter_circuit = filter_circuit_value;
            properties->noise_circuit = noise_circuit_value;
            properties->gate = gate_value;
            properties->kb_mode = kb_mode_value;
            properties->osc2_freq_sensitivity = osc2_freq_sensitivity_value;
            properties->osc3_freq_sensitivity = osc3_freq_sensitivity_value;
            properties->osc2_freq_semitones = osc2_freq_semitones_value;
            properties->osc3_freq_semitones = osc3_freq_semitones_value;
            properties->glide_on = glide_on_value;
            properties->release_on_with_cv = release_on_value;
            properties->osc1_stretch_value = osc1_stretch_ramper.getStep();
            properties->osc1_stretch = (properties->osc1_stretch_value - 0.98)/(1.02 - 0.98);
            properties->osc2_stretch_value = osc2_stretch_ramper.getStep();
            properties->osc2_stretch = (properties->osc2_stretch_value - 0.98)/(1.02 - 0.98);
            properties->osc3_stretch_value = osc3_stretch_ramper.getStep();
            properties->osc3_stretch = (properties->osc3_stretch_value - 0.98)/(1.02 - 0.98);
            properties->drift_amount = drift_amount_value;
            properties->drift_amount_value = drift_amount_value;
            properties->env_mod = env_mod_value;
            // %END_GENERATE_PROPERTY_UPDATES%
            
            // custom property updates
            
            // account for Mod 1 and Mod 2 in source
            if (properties->mw_source > 3) {
                properties->mw_source++;
            }
            if (properties->on_source > 3) {
                properties->on_source++;
            }
            // account for Ext Amt in destinations
            if (properties->mw_destination > 8) {
                properties->mw_destination++;
            }
            if (properties->on_destination > 8) {
                properties->on_destination++;
            }
            // account for Mod 1, Mod 2, and Ext Amt in shaping
            if (properties->mw_shaping > 7) {
                properties->mw_shaping += 2;
            }
            if (properties->mw_shaping > 22) {
                properties->mw_shaping++;
            }
            if (properties->on_shaping > 7) {
                properties->on_shaping += 2;
            }
            if (properties->on_shaping > 22) {
                properties->on_shaping++;
            }
            
            // translate programmer settings
            if (properties->mw_source >= MW_SOURCE_PGM) {
                properties->mw_pgm_source = properties->mw_source - MW_SOURCE_PGM;
                properties->mw_source = MW_SOURCE_PGM;
            }
            if (properties->on_source >= ON_SOURCE_PGM) {
                properties->on_pgm_source = properties->on_source - ON_SOURCE_PGM;
                properties->on_source = ON_SOURCE_PGM;
            }
            if (properties->mw_destination >= MW_DESTINATION_PGM) {
                properties->mw_pgm_dest = properties->mw_destination - MW_DESTINATION_PGM;
                properties->mw_destination = MW_DESTINATION_PGM;
            }
            if (properties->on_destination >= ON_DESTINATION_PGM) {
                properties->on_pgm_dest = properties->on_destination - ON_DESTINATION_PGM;
                properties->on_destination = ON_DESTINATION_PGM;
            }
            if (properties->mw_shaping >= MW_SHAPING_PGM) {
                properties->mw_pgm_shaping = properties->mw_shaping - MW_SHAPING_PGM;
                properties->mw_shaping = MW_SHAPING_PGM;
            }
            if (properties->on_shaping >= ON_SHAPING_PGM) {
                properties->on_pgm_shaping = properties->on_shaping - ON_SHAPING_PGM;
                properties->on_shaping = ON_SHAPING_PGM;
            }
            
            TJBox_AudioSample *output_buffers[2];
            output_buffers[0] = outputl + frameIndex;
            output_buffers[1] = outputr + frameIndex;
            
            state->process(NULL, output_buffers, 1);
            
            if (cross_fader < 1.0f) {
                output_buffers[0] = outputl_prev + frameIndex;
                output_buffers[1] = outputr_prev + frameIndex;
                
                state_prev->process(NULL, output_buffers, 1);
            }
        }
        
        float *left = nullptr;
        float *right = nullptr;
        if (outBufferListPtr && outBufferListPtr->mNumberBuffers > 0 && outBufferListPtr->mBuffers[0].mData) {
            left = (float*)outBufferListPtr->mBuffers[0].mData + bufferOffset;
        }
        if (outBufferListPtr && outBufferListPtr->mNumberBuffers > 1 && outBufferListPtr->mBuffers[1].mData) {
            right = (float*)outBufferListPtr->mBuffers[1].mData + bufferOffset;
        }
        if (!left) {
            return;
        }
        for (int i = 0; i < frameCount; i++) {
            float leftSample;
            float rightSample;
            if (cross_fader < 1.0f) {
                leftSample = (1 - cross_fader)*outputl_prev[i] + cross_fader*outputl[i];
                rightSample = (1 - cross_fader)*outputr_prev[i] + cross_fader*outputr[i];
                cross_fader += 1.0f/(sampleRate*0.1f); // 0.1 seconds
            }
            else {
                leftSample = outputl[i];
                rightSample = outputr[i];
            }
            left[i] = leftSample;
            if (right) {
                right[i] = rightSample;
            }
        }
    }
	
    // MARK: Member Variables

private:
    data_t *properties;
    data_t *properties_prev;
    outputs_t *outputs;
    outputs_t *outputs_prev;
    dsp_t *state;
    dsp_t *state_prev;
    
    float *outputl = nullptr;
    float *outputl_prev = nullptr;
    float *outputr = nullptr;
    float *outputr_prev = nullptr;
    AUAudioFrameCount scratchFrames = 0;
    
    float cross_fader;
	
	float sampleRate = 44100.0;
    int channelCount_ = 2;
	
	AudioBufferList* inBufferListPtr = nullptr;
	AudioBufferList* outBufferListPtr = nullptr;

    AUValue sanitizedParameter(AUParameterAddress address, AUValue value) {
        if (!std::isfinite(value)) {
            return getParameter(address);
        }
        float low = 0.0f;
        float high = 1.0f;
        if (!parameterRange(address, low, high)) {
            return value;
        }
        if (value < low) return low;
        if (value > high) return high;
        return value;
    }

    bool parameterRange(AUParameterAddress address, float &low, float &high);

public:
    // %GENERATE%
    enum {
        pitch_range_address,
        lfo_rate_normal_address,
        lfo_rate_synced_address,
        lfo_sync_address,
        fine_tune_address,
        glide_rate_address,
        mw_source_address,
        mw_destination_address,
        mw_shaping_address,
        mw_amount_address,
        on_source_address,
        on_destination_address,
        on_shaping_address,
        on_amount_address,
        osc1_octave_address,
        osc1_wave_address,
        one_two_sync_address,
        osc2_freq_normal_address,
        osc2_freq_sensitive_address,
        osc2_octave_address,
        osc2_wave_address,
        osc3_freq_normal_address,
        osc3_freq_sensitive_address,
        osc3_octave_address,
        osc3_wave_address,
        three_one_fm_address,
        three_kb_control_address,
        three_frequency_address,
        osc1_mix_address,
        osc1_on_address,
        osc2_mix_address,
        osc2_on_address,
        osc3_mix_address,
        osc3_on_address,
        noise_mix_address,
        noise_on_address,
        cutoff_address,
        spacing_address,
        resonance_address,
        kb_cont_amount_address,
        mode_address,
        filter_attack_address,
        filter_decay_address,
        filter_sustain_address,
        filter_release_address,
        filter_amount_address,
        volume_attack_address,
        volume_decay_address,
        volume_sustain_address,
        volume_release_address,
        master_volume_address,
        lp_poles_address,
        hp_poles_address,
        filter_circuit_address,
        noise_circuit_address,
        gate_address,
        kb_mode_address,
        osc2_freq_sensitivity_address,
        osc3_freq_sensitivity_address,
        osc2_freq_semitones_address,
        osc3_freq_semitones_address,
        glide_on_address,
        release_on_address,
        osc1_stretch_address,
        osc2_stretch_address,
        osc3_stretch_address,
        drift_amount_address,
        env_mod_address,
    };

    int pitch_range_value;
    ParameterRamper lfo_rate_normal_ramper = 0.0;
    float lfo_rate_normal_value_prev;
    int lfo_rate_synced_value;
    int lfo_sync_value;
    ParameterRamper fine_tune_ramper = 0.0;
    ParameterRamper glide_rate_ramper = 0.0;
    int mw_source_value;
    int mw_destination_value;
    int mw_shaping_value;
    ParameterRamper mw_amount_ramper = 0.0;
    int on_source_value;
    int on_destination_value;
    int on_shaping_value;
    ParameterRamper on_amount_ramper = 0.0;
    int osc1_octave_value;
    ParameterRamper osc1_wave_ramper = 0.0;
    int one_two_sync_value;
    ParameterRamper osc2_freq_normal_ramper = 0.0;
    ParameterRamper osc2_freq_sensitive_ramper = 0.0;
    int osc2_octave_value;
    ParameterRamper osc2_wave_ramper = 0.0;
    ParameterRamper osc3_freq_normal_ramper = 0.0;
    ParameterRamper osc3_freq_sensitive_ramper = 0.0;
    int osc3_octave_value;
    ParameterRamper osc3_wave_ramper = 0.0;
    int three_one_fm_value;
    int three_kb_control_value;
    int three_frequency_value;
    ParameterRamper osc1_mix_ramper = 0.0;
    int osc1_on_value;
    ParameterRamper osc2_mix_ramper = 0.0;
    int osc2_on_value;
    ParameterRamper osc3_mix_ramper = 0.0;
    int osc3_on_value;
    ParameterRamper noise_mix_ramper = 0.0;
    int noise_on_value;
    ParameterRamper cutoff_ramper = 0.0;
    float cutoff_value_prev;
    ParameterRamper spacing_ramper = 0.0;
    ParameterRamper resonance_ramper = 0.0;
    ParameterRamper kb_cont_amount_ramper = 0.0;
    int mode_value;
    ParameterRamper filter_attack_ramper = 0.0;
    float filter_attack_value_prev;
    ParameterRamper filter_decay_ramper = 0.0;
    float filter_decay_value_prev;
    ParameterRamper filter_sustain_ramper = 0.0;
    ParameterRamper filter_release_ramper = 0.0;
    float filter_release_value_prev;
    ParameterRamper filter_amount_ramper = 0.0;
    ParameterRamper volume_attack_ramper = 0.0;
    float volume_attack_value_prev;
    ParameterRamper volume_decay_ramper = 0.0;
    float volume_decay_value_prev;
    ParameterRamper volume_sustain_ramper = 0.0;
    ParameterRamper volume_release_ramper = 0.0;
    float volume_release_value_prev;
    ParameterRamper master_volume_ramper = 0.0;
    int lp_poles_value;
    int hp_poles_value;
    int filter_circuit_value;
    int noise_circuit_value;
    int gate_value;
    int kb_mode_value;
    int osc2_freq_sensitivity_value;
    int osc3_freq_sensitivity_value;
    int osc2_freq_semitones_value;
    int osc3_freq_semitones_value;
    int glide_on_value;
    int release_on_value;
    ParameterRamper osc1_stretch_ramper = 0.0;
    ParameterRamper osc2_stretch_ramper = 0.0;
    ParameterRamper osc3_stretch_ramper = 0.0;
    int drift_amount_value;
    int env_mod_value;
    
    VikingDSPKernel() {
        properties = new data_t();
        properties_prev = new data_t();
        outputs = new outputs_t();
        outputs_prev = new outputs_t();
        state = new dsp_t(properties, outputs);
        state_prev = new dsp_t(properties_prev, outputs_prev);
        outputl = new float[4096];
        outputl_prev = new float[4096];
        outputr = new float[4096];
        outputr_prev = new float[4096];
        scratchFrames = 4096;
        properties->pitch_bend_with_cv = 0.5f;
        properties_prev->pitch_bend_with_cv = 0.5f;
        cross_fader = 1.0f;
        
        // Initialization
        pitch_range_value = 11;
        lfo_rate_normal_ramper = 0.2*pow(2, 7.9657842846620870436109582884682*0.25);
        lfo_rate_normal_value_prev = 0.25;
        lfo_rate_synced_value = 6;
        lfo_sync_value = 0;
        fine_tune_ramper = 0.5;
        glide_rate_ramper = 0.0;
        mw_source_value = 0;
        mw_destination_value = 0;
        mw_shaping_value = 3;
        mw_amount_ramper = 0.0;
        on_source_value = 0;
        on_destination_value = 0;
        on_shaping_value = 3;
        on_amount_ramper = 0.0;
        osc1_octave_value = 2;
        osc1_wave_ramper = 0.0;
        one_two_sync_value = 0;
        osc2_freq_normal_ramper = 0.5;
        osc2_freq_sensitive_ramper = 0.5;
        osc2_octave_value = 2;
        osc2_wave_ramper = 0.0;
        osc3_freq_normal_ramper = 0.5;
        osc3_freq_sensitive_ramper = 0.5;
        osc3_octave_value = 2;
        osc3_wave_ramper = 0.0;
        three_one_fm_value = 0;
        three_kb_control_value = 0;
        three_frequency_value = 0;
        osc1_mix_ramper = 0.75;
        osc1_on_value = 1;
        osc2_mix_ramper = 0.75;
        osc2_on_value = 0;
        osc3_mix_ramper = 0.75;
        osc3_on_value = 0;
        noise_mix_ramper = 0.75;
        noise_on_value = 0;
        cutoff_ramper = 20*pow(2, 9.2288186904958808771943778029266*0.75);
        cutoff_value_prev = 0.75;
        spacing_ramper = 0.5;
        resonance_ramper = 0.0;
        kb_cont_amount_ramper = 1.0;
        mode_value = 0;
        filter_attack_ramper = pow(10, -3.0 + 4.0*0.0);
        filter_attack_value_prev = 0.0;
        filter_decay_ramper = pow(10, -3.0 + 4.0*0.0);
        filter_decay_value_prev = 0.0;
        filter_sustain_ramper = 1.0;
        filter_release_ramper = pow(10, -3.0 + 4.0*0.0);
        filter_release_value_prev = 0.0;
        filter_amount_ramper = 0.5;
        volume_attack_ramper = pow(10, -3.0 + 4.0*0.0);
        volume_attack_value_prev = 0.0;
        volume_decay_ramper = pow(10, -3.0 + 4.0*0.0);
        volume_decay_value_prev = 0.0;
        volume_sustain_ramper = 1.0;
        volume_release_ramper = pow(10, -3.0 + 4.0*0.0);
        volume_release_value_prev = 0.0;
        master_volume_ramper = 0.75;
        lp_poles_value = 3;
        hp_poles_value = 0;
        filter_circuit_value = 1;
        noise_circuit_value = 0;
        gate_value = 0;
        kb_mode_value = 0;
        osc2_freq_sensitivity_value = 0;
        osc3_freq_sensitivity_value = 0;
        osc2_freq_semitones_value = 0;
        osc3_freq_semitones_value = 0;
        glide_on_value = true;
        release_on_value = true;
        osc1_stretch_ramper = 0.5;
        osc2_stretch_ramper = 0.5;
        osc3_stretch_ramper = 0.5;
        drift_amount_value = 64;
        env_mod_value = 1;
    }
    
    ~VikingDSPKernel() {
        delete properties;
        delete properties_prev;
        delete outputs;
        delete outputs_prev;
        delete state;
        delete state_prev;
        delete[] outputl;
        delete[] outputl_prev;
        delete[] outputr;
        delete[] outputr_prev;
    }
    
    void setParameter(AUParameterAddress address, AUValue value) {
        value = sanitizedParameter(address, value);
        switch (address) {
            case pitch_range_address:
                pitch_range_value = value;
                break;
            case lfo_rate_normal_address:
                lfo_rate_normal_ramper.set(value);
                break;
            case lfo_rate_synced_address:
                lfo_rate_synced_value = value;
                break;
            case lfo_sync_address:
                lfo_sync_value = value;
                break;
            case fine_tune_address:
                fine_tune_ramper.set(value);
                break;
            case glide_rate_address:
                glide_rate_ramper.set(value);
                break;
            case mw_source_address:
                mw_source_value = value;
                break;
            case mw_destination_address:
                mw_destination_value = value;
                break;
            case mw_shaping_address:
                mw_shaping_value = value;
                break;
            case mw_amount_address:
                mw_amount_ramper.set(value);
                break;
            case on_source_address:
                on_source_value = value;
                break;
            case on_destination_address:
                on_destination_value = value;
                break;
            case on_shaping_address:
                on_shaping_value = value;
                break;
            case on_amount_address:
                on_amount_ramper.set(value);
                break;
            case osc1_octave_address:
                osc1_octave_value = value;
                break;
            case osc1_wave_address:
                osc1_wave_ramper.set(value);
                break;
            case one_two_sync_address:
                one_two_sync_value = value;
                break;
            case osc2_freq_normal_address:
                osc2_freq_normal_ramper.set(value);
                break;
            case osc2_freq_sensitive_address:
                osc2_freq_sensitive_ramper.set(value);
                break;
            case osc2_octave_address:
                osc2_octave_value = value;
                break;
            case osc2_wave_address:
                osc2_wave_ramper.set(value);
                break;
            case osc3_freq_normal_address:
                osc3_freq_normal_ramper.set(value);
                break;
            case osc3_freq_sensitive_address:
                osc3_freq_sensitive_ramper.set(value);
                break;
            case osc3_octave_address:
                osc3_octave_value = value;
                break;
            case osc3_wave_address:
                osc3_wave_ramper.set(value);
                break;
            case three_one_fm_address:
                three_one_fm_value = value;
                break;
            case three_kb_control_address:
                three_kb_control_value = value;
                break;
            case three_frequency_address:
                three_frequency_value = value;
                break;
            case osc1_mix_address:
                osc1_mix_ramper.set(value);
                break;
            case osc1_on_address:
                osc1_on_value = value;
                break;
            case osc2_mix_address:
                osc2_mix_ramper.set(value);
                break;
            case osc2_on_address:
                osc2_on_value = value;
                break;
            case osc3_mix_address:
                osc3_mix_ramper.set(value);
                break;
            case osc3_on_address:
                osc3_on_value = value;
                break;
            case noise_mix_address:
                noise_mix_ramper.set(value);
                break;
            case noise_on_address:
                noise_on_value = value;
                break;
            case cutoff_address:
                cutoff_ramper.set(value);
                break;
            case spacing_address:
                spacing_ramper.set(value);
                break;
            case resonance_address:
                resonance_ramper.set(value);
                break;
            case kb_cont_amount_address:
                kb_cont_amount_ramper.set(value);
                break;
            case mode_address:
                mode_value = value;
                break;
            case filter_attack_address:
                filter_attack_ramper.set(value);
                break;
            case filter_decay_address:
                filter_decay_ramper.set(value);
                break;
            case filter_sustain_address:
                filter_sustain_ramper.set(value);
                break;
            case filter_release_address:
                filter_release_ramper.set(value);
                break;
            case filter_amount_address:
                filter_amount_ramper.set(value);
                break;
            case volume_attack_address:
                volume_attack_ramper.set(value);
                break;
            case volume_decay_address:
                volume_decay_ramper.set(value);
                break;
            case volume_sustain_address:
                volume_sustain_ramper.set(value);
                break;
            case volume_release_address:
                volume_release_ramper.set(value);
                break;
            case master_volume_address:
                master_volume_ramper.set(value);
                break;
            case lp_poles_address:
                lp_poles_value = value;
                break;
            case hp_poles_address:
                hp_poles_value = value;
                break;
            case filter_circuit_address:
                filter_circuit_value = value;
                break;
            case noise_circuit_address:
                noise_circuit_value = value;
                break;
            case gate_address:
                gate_value = value;
                break;
            case kb_mode_address:
                kb_mode_value = value;
                break;
            case osc2_freq_sensitivity_address:
                osc2_freq_sensitivity_value = value;
                break;
            case osc3_freq_sensitivity_address:
                osc3_freq_sensitivity_value = value;
                break;
            case osc2_freq_semitones_address:
                osc2_freq_semitones_value = value;
                break;
            case osc3_freq_semitones_address:
                osc3_freq_semitones_value = value;
                break;
            case glide_on_address:
                glide_on_value = value;
                break;
            case release_on_address:
                release_on_value = value;
                break;
            case osc1_stretch_address:
                osc1_stretch_ramper.set(value);
                break;
            case osc2_stretch_address:
                osc2_stretch_ramper.set(value);
                break;
            case osc3_stretch_address:
                osc3_stretch_ramper.set(value);
                break;
            case drift_amount_address:
                drift_amount_value = value;
                break;
            case env_mod_address:
                env_mod_value = value;
                break;
        }
    }
    
    AUValue getParameter(AUParameterAddress address) {
        switch (address) {
            case pitch_range_address:
                return pitch_range_value;
            case lfo_rate_normal_address:
                return lfo_rate_normal_ramper.goal();
            case lfo_rate_synced_address:
                return lfo_rate_synced_value;
            case lfo_sync_address:
                return lfo_sync_value;
            case fine_tune_address:
                return fine_tune_ramper.goal();
            case glide_rate_address:
                return glide_rate_ramper.goal();
            case mw_source_address:
                return mw_source_value;
            case mw_destination_address:
                return mw_destination_value;
            case mw_shaping_address:
                return mw_shaping_value;
            case mw_amount_address:
                return mw_amount_ramper.goal();
            case on_source_address:
                return on_source_value;
            case on_destination_address:
                return on_destination_value;
            case on_shaping_address:
                return on_shaping_value;
            case on_amount_address:
                return on_amount_ramper.goal();
            case osc1_octave_address:
                return osc1_octave_value;
            case osc1_wave_address:
                return osc1_wave_ramper.goal();
            case one_two_sync_address:
                return one_two_sync_value;
            case osc2_freq_normal_address:
                return osc2_freq_normal_ramper.goal();
            case osc2_freq_sensitive_address:
                return osc2_freq_sensitive_ramper.goal();
            case osc2_octave_address:
                return osc2_octave_value;
            case osc2_wave_address:
                return osc2_wave_ramper.goal();
            case osc3_freq_normal_address:
                return osc3_freq_normal_ramper.goal();
            case osc3_freq_sensitive_address:
                return osc3_freq_sensitive_ramper.goal();
            case osc3_octave_address:
                return osc3_octave_value;
            case osc3_wave_address:
                return osc3_wave_ramper.goal();
            case three_one_fm_address:
                return three_one_fm_value;
            case three_kb_control_address:
                return three_kb_control_value;
            case three_frequency_address:
                return three_frequency_value;
            case osc1_mix_address:
                return osc1_mix_ramper.goal();
            case osc1_on_address:
                return osc1_on_value;
            case osc2_mix_address:
                return osc2_mix_ramper.goal();
            case osc2_on_address:
                return osc2_on_value;
            case osc3_mix_address:
                return osc3_mix_ramper.goal();
            case osc3_on_address:
                return osc3_on_value;
            case noise_mix_address:
                return noise_mix_ramper.goal();
            case noise_on_address:
                return noise_on_value;
            case cutoff_address:
                return cutoff_ramper.goal();
            case spacing_address:
                return spacing_ramper.goal();
            case resonance_address:
                return resonance_ramper.goal();
            case kb_cont_amount_address:
                return kb_cont_amount_ramper.goal();
            case mode_address:
                return mode_value;
            case filter_attack_address:
                return filter_attack_ramper.goal();
            case filter_decay_address:
                return filter_decay_ramper.goal();
            case filter_sustain_address:
                return filter_sustain_ramper.goal();
            case filter_release_address:
                return filter_release_ramper.goal();
            case filter_amount_address:
                return filter_amount_ramper.goal();
            case volume_attack_address:
                return volume_attack_ramper.goal();
            case volume_decay_address:
                return volume_decay_ramper.goal();
            case volume_sustain_address:
                return volume_sustain_ramper.goal();
            case volume_release_address:
                return volume_release_ramper.goal();
            case master_volume_address:
                return master_volume_ramper.goal();
            case lp_poles_address:
                return lp_poles_value;
            case hp_poles_address:
                return hp_poles_value;
            case filter_circuit_address:
                return filter_circuit_value;
            case noise_circuit_address:
                return noise_circuit_value;
            case gate_address:
                return gate_value;
            case kb_mode_address:
                return kb_mode_value;
            case osc2_freq_sensitivity_address:
                return osc2_freq_sensitivity_value;
            case osc3_freq_sensitivity_address:
                return osc3_freq_sensitivity_value;
            case osc2_freq_semitones_address:
                return osc2_freq_semitones_value;
            case osc3_freq_semitones_address:
                return osc3_freq_semitones_value;
            case glide_on_address:
                return glide_on_value;
            case release_on_address:
                return release_on_value;
            case osc1_stretch_address:
                return osc1_stretch_ramper.goal();
            case osc2_stretch_address:
                return osc2_stretch_ramper.goal();
            case osc3_stretch_address:
                return osc3_stretch_ramper.goal();
            case drift_amount_address:
                return drift_amount_value;
            case env_mod_address:
                return env_mod_value;
        }
        return 0.0;
    }
    
    void startRamp(AUParameterAddress address, AUValue value, AUAudioFrameCount duration) override {
        value = sanitizedParameter(address, value);
        switch (address) {
            case pitch_range_address:
                pitch_range_value = value;
                break;
            case lfo_rate_normal_address:
                lfo_rate_normal_ramper.startRamp(value, duration);
                break;
            case lfo_rate_synced_address:
                lfo_rate_synced_value = value;
                break;
            case lfo_sync_address:
                lfo_sync_value = value;
                break;
            case fine_tune_address:
                fine_tune_ramper.startRamp(value, duration);
                break;
            case glide_rate_address:
                glide_rate_ramper.startRamp(value, duration);
                break;
            case mw_source_address:
                mw_source_value = value;
                break;
            case mw_destination_address:
                mw_destination_value = value;
                break;
            case mw_shaping_address:
                mw_shaping_value = value;
                break;
            case mw_amount_address:
                mw_amount_ramper.startRamp(value, duration);
                break;
            case on_source_address:
                on_source_value = value;
                break;
            case on_destination_address:
                on_destination_value = value;
                break;
            case on_shaping_address:
                on_shaping_value = value;
                break;
            case on_amount_address:
                on_amount_ramper.startRamp(value, duration);
                break;
            case osc1_octave_address:
                osc1_octave_value = value;
                break;
            case osc1_wave_address:
                osc1_wave_ramper.startRamp(value, duration);
                break;
            case one_two_sync_address:
                one_two_sync_value = value;
                break;
            case osc2_freq_normal_address:
                osc2_freq_normal_ramper.startRamp(value, duration);
                break;
            case osc2_freq_sensitive_address:
                osc2_freq_sensitive_ramper.startRamp(value, duration);
                break;
            case osc2_octave_address:
                osc2_octave_value = value;
                break;
            case osc2_wave_address:
                osc2_wave_ramper.startRamp(value, duration);
                break;
            case osc3_freq_normal_address:
                osc3_freq_normal_ramper.startRamp(value, duration);
                break;
            case osc3_freq_sensitive_address:
                osc3_freq_sensitive_ramper.startRamp(value, duration);
                break;
            case osc3_octave_address:
                osc3_octave_value = value;
                break;
            case osc3_wave_address:
                osc3_wave_ramper.startRamp(value, duration);
                break;
            case three_one_fm_address:
                three_one_fm_value = value;
                break;
            case three_kb_control_address:
                three_kb_control_value = value;
                break;
            case three_frequency_address:
                three_frequency_value = value;
                break;
            case osc1_mix_address:
                osc1_mix_ramper.startRamp(value, duration);
                break;
            case osc1_on_address:
                osc1_on_value = value;
                break;
            case osc2_mix_address:
                osc2_mix_ramper.startRamp(value, duration);
                break;
            case osc2_on_address:
                osc2_on_value = value;
                break;
            case osc3_mix_address:
                osc3_mix_ramper.startRamp(value, duration);
                break;
            case osc3_on_address:
                osc3_on_value = value;
                break;
            case noise_mix_address:
                noise_mix_ramper.startRamp(value, duration);
                break;
            case noise_on_address:
                noise_on_value = value;
                break;
            case cutoff_address:
                cutoff_ramper.startRamp(value, duration);
                break;
            case spacing_address:
                spacing_ramper.startRamp(value, duration);
                break;
            case resonance_address:
                resonance_ramper.startRamp(value, duration);
                break;
            case kb_cont_amount_address:
                kb_cont_amount_ramper.startRamp(value, duration);
                break;
            case mode_address:
                mode_value = value;
                break;
            case filter_attack_address:
                filter_attack_ramper.startRamp(value, duration);
                break;
            case filter_decay_address:
                filter_decay_ramper.startRamp(value, duration);
                break;
            case filter_sustain_address:
                filter_sustain_ramper.startRamp(value, duration);
                break;
            case filter_release_address:
                filter_release_ramper.startRamp(value, duration);
                break;
            case filter_amount_address:
                filter_amount_ramper.startRamp(value, duration);
                break;
            case volume_attack_address:
                volume_attack_ramper.startRamp(value, duration);
                break;
            case volume_decay_address:
                volume_decay_ramper.startRamp(value, duration);
                break;
            case volume_sustain_address:
                volume_sustain_ramper.startRamp(value, duration);
                break;
            case volume_release_address:
                volume_release_ramper.startRamp(value, duration);
                break;
            case master_volume_address:
                master_volume_ramper.startRamp(value, duration);
                break;
            case lp_poles_address:
                lp_poles_value = value;
                break;
            case hp_poles_address:
                hp_poles_value = value;
                break;
            case filter_circuit_address:
                filter_circuit_value = value;
                break;
            case noise_circuit_address:
                noise_circuit_value = value;
                break;
            case gate_address:
                gate_value = value;
                break;
            case kb_mode_address:
                kb_mode_value = value;
                break;
            case osc2_freq_sensitivity_address:
                osc2_freq_sensitivity_value = value;
                break;
            case osc3_freq_sensitivity_address:
                osc3_freq_sensitivity_value = value;
                break;
            case osc2_freq_semitones_address:
                osc2_freq_semitones_value = value;
                break;
            case osc3_freq_semitones_address:
                osc3_freq_semitones_value = value;
                break;
            case glide_on_address:
                glide_on_value = value;
                break;
            case release_on_address:
                release_on_value = value;
                break;
            case osc1_stretch_address:
                osc1_stretch_ramper.startRamp(value, duration);
                break;
            case osc2_stretch_address:
                osc2_stretch_ramper.startRamp(value, duration);
                break;
            case osc3_stretch_address:
                osc3_stretch_ramper.startRamp(value, duration);
                break;
            case drift_amount_address:
                drift_amount_value = value;
                break;
            case env_mod_address:
                env_mod_value = value;
                break;
        }
    }
    
    // %END_GENERATE%
};

inline bool VikingDSPKernel::parameterRange(AUParameterAddress address, float &low, float &high) {
    switch (address) {
        case pitch_range_address: low = 1; high = 24; return true;
        case lfo_rate_normal_address: low = 0.2f * powf(2.f, 7.9657842846620870436109582884682f * 0.0f); high = 0.2f * powf(2.f, 7.9657842846620870436109582884682f * 1.0f); return true;
        case lfo_rate_synced_address: low = 0; high = 19; return true;
        case lfo_sync_address: low = 0; high = 3; return true;
        case fine_tune_address: low = -3; high = 3; return true;
        case glide_rate_address: low = 0; high = 10; return true;
        case mw_source_address: low = 0; high = 18; return true;
        case mw_destination_address: low = 0; high = 13; return true;
        case mw_shaping_address: low = 0; high = 38; return true;
        case mw_amount_address: low = 0; high = 10; return true;
        case on_source_address: low = 0; high = 18; return true;
        case on_destination_address: low = 0; high = 13; return true;
        case on_shaping_address: low = 0; high = 38; return true;
        case on_amount_address: low = 0; high = 10; return true;
        case osc1_octave_address: low = 0; high = 5; return true;
        case osc1_wave_address: low = 0; high = 10; return true;
        case one_two_sync_address: low = 0; high = 1; return true;
        case osc2_freq_normal_address: low = -7; high = 7; return true;
        case osc2_freq_sensitive_address: low = -0.7f; high = 0.7f; return true;
        case osc2_octave_address: low = 0; high = 5; return true;
        case osc2_wave_address: low = 0; high = 10; return true;
        case osc3_freq_normal_address: low = -7; high = 7; return true;
        case osc3_freq_sensitive_address: low = -0.7f; high = 0.7f; return true;
        case osc3_octave_address: low = 0; high = 5; return true;
        case osc3_wave_address: low = 0; high = 10; return true;
        case three_one_fm_address: low = 0; high = 1; return true;
        case three_kb_control_address: low = 0; high = 1; return true;
        case three_frequency_address: low = 0; high = 1; return true;
        case osc1_mix_address: low = 0; high = 10; return true;
        case osc1_on_address: low = 0; high = 1; return true;
        case osc2_mix_address: low = 0; high = 10; return true;
        case osc2_on_address: low = 0; high = 1; return true;
        case osc3_mix_address: low = 0; high = 10; return true;
        case osc3_on_address: low = 0; high = 1; return true;
        case noise_mix_address: low = 0; high = 10; return true;
        case noise_on_address: low = 0; high = 1; return true;
        case cutoff_address: low = 20.f * powf(2.f, 9.2288186904958808771943778029266f * 0.0f); high = 20.f * powf(2.f, 9.2288186904958808771943778029266f * 1.0f); return true;
        case spacing_address: low = -3; high = 3; return true;
        case resonance_address: low = 0; high = 10; return true;
        case kb_cont_amount_address: low = 0; high = 10; return true;
        case mode_address: low = 0; high = 1; return true;
        case filter_attack_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case filter_decay_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case filter_sustain_address: low = 0; high = 10; return true;
        case filter_release_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case filter_amount_address: low = -5; high = 5; return true;
        case volume_attack_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case volume_decay_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case volume_sustain_address: low = 0; high = 10; return true;
        case volume_release_address: low = powf(10.f, -3.0f + 4.0f * 0.0f); high = powf(10.f, -3.0f + 4.0f * 1.0f); return true;
        case master_volume_address: low = 0; high = 10; return true;
        case lp_poles_address: low = 0; high = 3; return true;
        case hp_poles_address: low = 0; high = 3; return true;
        case filter_circuit_address: low = 0; high = 5; return true;
        case noise_circuit_address: low = 0; high = 2; return true;
        case gate_address: low = 0; high = 2; return true;
        case kb_mode_address: low = 0; high = 3; return true;
        case osc2_freq_sensitivity_address: low = 0; high = 1; return true;
        case osc3_freq_sensitivity_address: low = 0; high = 1; return true;
        case osc2_freq_semitones_address: low = 0; high = 1; return true;
        case osc3_freq_semitones_address: low = 0; high = 1; return true;
        case glide_on_address: low = 0; high = 1; return true;
        case release_on_address: low = 0; high = 1; return true;
        case osc1_stretch_address: low = 0.98f; high = 1.02f; return true;
        case osc2_stretch_address: low = 0.98f; high = 1.02f; return true;
        case osc3_stretch_address: low = 0.98f; high = 1.02f; return true;
        case drift_amount_address: low = 0; high = 127; return true;
        case env_mod_address: low = 0; high = 1; return true;
        default: return false;
    }
}

#endif /* FilterDSPKernel_hpp */
