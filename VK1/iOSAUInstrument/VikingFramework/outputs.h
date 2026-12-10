// Viking Outputs
// Copyright 2012 Blamsoft, Inc.
class outputs_t {
public:
    // custom_properties
    int gate_led;
    int rate_led;
    int external_led;
    // cv out values
    float cv_out_gate;
    float cv_out_note;
    float cv_out_pitch;
    float cv_out_mw;
    float cv_out_pressure;
    float cv_out_mw_bus;
    float cv_out_on_bus;
    float cv_out_tri;
    float cv_out_square;
    float cv_out_s_h;
    float cv_out_s_h_filt;
    float cv_out_filt_env;
    float cv_out_vol_env;
    float cv_out_sustain;
    // constructor
    outputs_t(void) :
        gate_led(0),
        rate_led(0),
        external_led(0),
        cv_out_gate(0.0),
        cv_out_note(0.0),
        cv_out_pitch(0.0),
        cv_out_mw(0.0),
        cv_out_pressure(0.0),
        cv_out_mw_bus(0.0),
        cv_out_on_bus(0.0),
        cv_out_tri(0.0),
        cv_out_square(0.0),
        cv_out_s_h(0.0),
        cv_out_s_h_filt(0.0),
        cv_out_filt_env(0.0),
        cv_out_vol_env(0.0),
        cv_out_sustain(0.0)
    {}
    // copy
    void copy(outputs_t *newData) {
        gate_led = newData->gate_led;
        rate_led = newData->rate_led;
        external_led = newData->external_led;
        cv_out_gate = newData->cv_out_gate;
        cv_out_note = newData->cv_out_note;
        cv_out_pitch = newData->cv_out_pitch;
        cv_out_mw = newData->cv_out_mw;
        cv_out_pressure = newData->cv_out_pressure;
        cv_out_mw_bus = newData->cv_out_mw_bus;
        cv_out_on_bus = newData->cv_out_on_bus;
        cv_out_tri = newData->cv_out_tri;
        cv_out_square = newData->cv_out_square;
        cv_out_s_h = newData->cv_out_s_h;
        cv_out_s_h_filt = newData->cv_out_s_h_filt;
        cv_out_filt_env = newData->cv_out_filt_env;
        cv_out_vol_env = newData->cv_out_vol_env;
        cv_out_sustain = newData->cv_out_sustain;
    }
};


