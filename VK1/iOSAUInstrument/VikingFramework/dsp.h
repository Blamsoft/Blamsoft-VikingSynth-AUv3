#define PI 3.14159265358979323846
#define BATCH_SIZE 64
#define NUM_NOTES 8
#define LP_CUTOFF_MIN 20
#define LP_CUTOFF_MAX 12000
#define HP_CUTOFF_MIN 20
#define HP_CUTOFF_MAX 2000

enum channels {
	left_channel,
	right_channel,
	number_of_channels,
};

class compensation_t {
private:
	double x_n_1;
	double x_n_2;
public:
	compensation_t(void) : x_n_1(0.0), x_n_2(0.0) {
	}
	inline double tick(double x_n) {
		// lagrange
		double b0 = -0.0721;
		double b1 = 1.1130;
		// B-spline
		//double b0 = -0.3564;
		//double b1 = 1.6292;
		double y_n = b0*x_n + b1*x_n_1 + b0*x_n_2;
		x_n_2 = x_n_1;
		x_n_1 = x_n;
		return y_n;
	}
};

// check transposed keyboard, glide, wave knob
const int octaveN[] = {2, 2, 3, 4, 4, 5};

class saw_t {
private:
	double scale;
	double waveform;
	double mem0, mem1, mem2, mem3, mem4, mem5, mem6;
	double sample_0, sample_1, sample_2, sample_3;
	double d;
	compensation_t *compensation_filter;
public:
	saw_t(void);
	~saw_t();
	inline double tick(int system_sample_rate, int N, double freq);
	bool sync;
};

class tri_t {
private:
	double waveform;
public:
	tri_t(void);
	inline double tick(int system_sample_rate, double duty, double freq, bool reset);
};

class pwm_t {
private:
	double waveform;
public:
	pwm_t(void);
	inline double tick(int system_sample_rate, double duty, double freq, bool reset);
};

class pole_t {
private:
	double y_n_1;
public:
	pole_t(void) : y_n_1(0.0) {
	}
	pole_t(double y_n_1_init) : y_n_1(y_n_1_init) {
	}
	inline double tick(int system_sample_rate, double x_n, double p) {
		double b0 = (44100.0/system_sample_rate)*(1.0 - p);
		double a1 = b0 - 1.0;
		double y_n = b0*x_n - a1*y_n_1;
		y_n_1 = y_n;
		return y_n;
	}
};

class random_walk_t {
private:
	double counter;
	double waveform;
	pole_t *smoother;
public:
	random_walk_t(void);
	~random_walk_t();
	inline double tick(int system_sample_rate, double freq);
	inline void set(double value) {
		waveform = value;
	}
	inline double get(void) {
		return waveform;
	}
};

class noise_t {
private:
	int waveform;
public:
	noise_t(void) : waveform(0) {
	}
	inline double tick(void) {
		waveform += 12345;
		waveform *= 1103515245;
		return waveform/2147483647.0;
	}
};

// ~jos/filters/Direct_Form_I.html
class tf1_t {
private:
	double prevInput, prevOutput;
public:
	tf1_t(void) : prevInput(0.0), prevOutput(0.0) {
	}
	inline double tick(double b0, double b1, double a1, double input) {
		double output;
		double summer = input*b0 + prevInput*b1;
		output = summer - a1*prevOutput;
		prevInput = input;
		prevOutput = output;
		return output;
	}
};

class tf1s_t {
private:
	tf1_t *tf1;
public:
	tf1s_t(void) {
		tf1 = new tf1_t();
	}
	~tf1s_t() {
		delete tf1;
	}
	inline double tick(int system_sample_rate, double b1, double b0, double a0, double omega, double input) {
		double c = 1/tan((omega)*0.5/system_sample_rate);
		double d   = a0 + c;
		double b1d = (b0 - b1*c) / d;
		double b0d = (b0 + b1*c) / d;
		double a1d = (a0 - c) / d;
		return tf1->tick(b0d, b1d, a1d, input);
	}
};

class leaky_t {
private:
	tf1_t *tf1;
public:
	leaky_t(void) {
		tf1 = new tf1_t();
	}
	~leaky_t() {
		delete tf1;
	}
	inline double tick(int system_sample_rate, double tao, double input) {
		double a1 = -1.0*exp(-1.0/(tao*system_sample_rate));
		double b0 = 1 + a1;
		double b1 = 0;
		double integrator = tf1->tick(b0, b1, a1, fabs(input));
		return integrator;
	}
};

class pink_filter_t {
private:
	double in_mem1;
	double in_mem2;
	double in_mem3;
	double out_mem1;
	double out_mem2;
	double out_mem3;
public:
	pink_filter_t(void) : 
		in_mem1(0.0), in_mem2(0.0), in_mem3(0.0), 
		out_mem1(0.0), out_mem2(0.0), out_mem3(0.0) {
	}
	inline double tick(double input) {
		const double b0 = 0.049922035;
		const double b1 = -0.095993537;
		const double b2 = 0.050612699;
		const double b3 = -0.004408786;
		const double a1 = -2.494956002;
		const double a2 = 2.017265875;
		const double a3 = -0.522189400;
		double zeros_sum = input*b0 + in_mem1*b1 + in_mem2*b2 + in_mem3*b3;
		double poles_sum = -a1*out_mem1 + -a2*out_mem2 + -a3*out_mem3;
		double output = zeros_sum + poles_sum;
		// shift
		in_mem3 = in_mem2;
		in_mem2 = in_mem1;
		in_mem1 = input;
		out_mem3 = out_mem2;
		out_mem2 = out_mem1;
		out_mem1 = output;
		return output;
	}
};

class pole_lp_t {
private:
	tf1_t *tf1;
public:
	pole_lp_t(void) {
		tf1 = new tf1_t();
	}
	~pole_lp_t(void) {
		delete tf1;
	}
	inline double tick(double p, double input) {
		double b0 = 0.7692307692307692045 + 0.7692307692307692045*p;
		double b1 = 0.23076923076923075281 + 0.23076923076923075281*p;
		double a1 = p;
		return tf1->tick(b0, b1, a1, input);
	}
};

class pole_hp_t {
private:
	tf1_t *tf1;
public:
	pole_hp_t(void) {
		tf1 = new tf1_t();
	}
	~pole_hp_t(void) {
		delete tf1;
	}
	inline double tick(double d, double input) {
		double a0 = -1.0 - d;
		double b0 = -d/a0;
		double b1 = d/a0;
		double a1 = (-1.0 + d)/a0;
		return tf1->tick(b0, b1, a1, input);
	}
};

class vcf_lp_t {
private:
	double g;
	double y_a;
	double y_b;
	double y_c;
	double y_d;
	double y_d_prev;
	double tanh_y_a;
	double tanh_y_b;
	double tanh_y_c;
	double tanh_y_d;
	double k;
	double res_prev_lp1;
	double res_prev_lp2;
	double res_prev_lp3;
	double res_prev_lp4;
	double p;
	double c;
	double y;
	double freq_prev_lp1;
	double freq_prev_lp2;
	double freq_prev_lp3;
	double freq_prev_lp4;
	pole_lp_t *pole_1;
	pole_lp_t *pole_2;
	pole_lp_t *pole_3;
	pole_lp_t *pole_4;
	double in_level;
	leaky_t *in_leaky;
	double out_level;
	leaky_t *out_leaky;
	double k_var;
    class circular_buffer_t *in_samples;
    class circular_buffer_t *up_samples;
    class circular_buffer_t *filt_samples;
    class circular_buffer_t *out_samples;
    class oversample_t *oversampler;
public:
	vcf_lp_t(void);
	~vcf_lp_t();
	void reset(void);
	inline double lp1_tick(int circuit, int system_sample_rate, double freq, double res, double input);
	inline double lp2_tick(int circuit, int system_sample_rate, double freq, double res, double input);
	inline double lp3_tick(int circuit, int system_sample_rate, double freq, double res, double input);
	inline double lp4_tick(int circuit, int system_sample_rate, double freq, double res, double input);
};

class vcf_hp_t {
private:
	double c;
	double d;
	double freq_prev_hp1;
	double freq_prev_hp2;
	double freq_prev_hp3;
	double freq_prev_hp4;
	double y;
	pole_hp_t *pole_1;
	pole_hp_t *pole_2;
	pole_hp_t *pole_3;
	pole_hp_t *pole_4;
public:
	vcf_hp_t(void) : c(0.0), d(0.0), y(0.0),
		freq_prev_hp1(0.0), freq_prev_hp2(0.0), freq_prev_hp3(0.0), freq_prev_hp4(0.0) {
		pole_1 = new pole_hp_t();
		pole_2 = new pole_hp_t();
		pole_3 = new pole_hp_t();
		pole_4 = new pole_hp_t();
	}
	~vcf_hp_t() {
		delete pole_1;
		delete pole_2;
		delete pole_3;
		delete pole_4;
	}
	void reset(void) {
		freq_prev_hp1 = 0.0;
		freq_prev_hp2 = 0.0;
		freq_prev_hp3 = 0.0;
		freq_prev_hp4 = 0.0;
	}
	inline double hp1_tick(int system_sample_rate, double freq, double input);
	inline double hp2_tick(int system_sample_rate, double freq, double input);
	inline double hp3_tick(int system_sample_rate, double freq, double input);
	inline double hp4_tick(int system_sample_rate, double freq, double input);
};

class resonator_t {
private:
	double sum_2_mem1;
	double sum_3_mem1;
	double g_mem1;
	double freq_prev;
	double C;
public:
	resonator_t(void) : sum_2_mem1(1.0), sum_3_mem1(0.0), g_mem1(1.0), freq_prev(0.0), C(0.0) {
	}
	// ccrma.stanford.edu/~jos/wgo/Second_Order_Waveguide_Filter.html
	inline double tick(int system_sample_rate, double res, double freq) {
		double output = 0.0;
		double volume = 0.0;
		if (res > 7) {
			double G = 1.0;
			if (freq != freq_prev) {
				C = cos(2*PI*freq/system_sample_rate);
				double g = sqrt((1-C)/(1+C));
				G = g/g_mem1;
				g_mem1 = g;
				freq_prev = freq;
			}
			double vol = (res - 7)/3.0;
			volume = 0.24*vol*vol*vol;
			double sum_1 = sum_3_mem1*G + sum_2_mem1;
			double sum_2 = sum_1*C + sum_3_mem1*G;
			double sum_3 = sum_1*C - sum_2_mem1;
			sum_2_mem1 = sum_2;
			sum_3_mem1 = sum_3;
			output = sum_2;
		}
		return volume*output;
	}
};

class dcblocker_t {
private:
	double prevInput;
	double prevOutput;
public:
	dcblocker_t(void) : prevInput(0.0), prevOutput(0.0) {
	}
	inline double tick(int system_sample_rate, double freq, double input) {
		double omega = PI*freq/system_sample_rate;
		double b0 = 1.0 / (1 + omega);
		double z = 1.0;
		double p = (1 - omega) * b0;
		input *= b0;
		// zero
		double zero_out = input - z*prevInput;
		prevInput = input;
		// pole
		double output = zero_out + p*prevOutput;
		prevOutput = output;
		return output;
	}
};

typedef struct note {
	int startIndex;
	int midiNum;
	int velocity;
	bool isNew;
	bool isOn;
	struct note *next;
	struct note *prev;
} note_t;

class dsp_t {
private:
	// External
	leaky_t *external_leaky;
	// OSC 1
	saw_t *osc1Saw;
	double osc1Freq;
	class circular_buffer_t *osc1Buffer;
	pole_t *osc1TriPole;
	pole_t *osc1FreqPole;
	pole_t *osc1WavePole;
	random_walk_t *osc1Random;
	bool osc1Ticked;
	double osc1Output;
	// OSC 2
	saw_t *osc2Saw;
	double osc2Freq;
	class circular_buffer_t *osc2Buffer;
	pole_t *osc2TriPole;
	pole_t *osc2FreqPole;
	pole_t *osc2WavePole;
	random_walk_t *osc2Random;
	bool osc2Ticked;
	double osc2Output;
	// OSC 3
	saw_t *osc3Saw;
	tri_t *osc3Tri;
	pwm_t *osc3Pwm;
	double osc3Freq;
	class circular_buffer_t *osc3Buffer;
	pole_t *osc3TriPole;
	pole_t *osc3FreqPole;
	pole_t *osc3WavePole;
	bool osc3Ticked;
	double osc3Output;
	random_walk_t *osc3Random;
	dcblocker_t *osc3DCBlocker;
	// Noise
	noise_t *noise;
	tf1s_t *classicFilter;
	dcblocker_t *noiseDCBlocker;
	pink_filter_t *pinkFilter;
	// Mixer
	double mixed[BATCH_SIZE];
	double external_sample;
	// Mod Busses
	pole_t *mwPitchPole;
	pole_t *mwNoisePole;
	bool mwBusTicked;
	double mwBusOutput;
	pole_t *onPitchPole;
	pole_t *onNoisePole;
	bool onBusTicked;
	double onBusOutput;
	// LFO
	double lfo;
	double lfo_tri;
	double lfo_square;
	double lfo_s_h;
	double lfo_s_h_filt;
	double lfoFreq;
	double syncPrev;
	int cv_sync;
	int s_h_trig;
	pole_t *lfoSHPole;
	// Envelopes
	double vol_attack_env;
	double vol_decay_env;
	double vol_release_env;
	double volEnvOutput;
	bool volEnvTicked;
	double vol_env[BATCH_SIZE];
	double vol_env_opt;
	double filt_attack_env;
	double filt_decay_env;
	double filt_release_env;
	double filtEnvOutput;
	bool filtEnvTicked;
	double filt_env[BATCH_SIZE];
	bool sustaining;
	// Filters
	vcf_lp_t *vcf_lp[number_of_channels];
	vcf_hp_t *vcf_hp[number_of_channels];
	resonator_t *resonator[number_of_channels];
	double cutoff_value_prev;
	double cutoff_processed_prev;
	double cutoff_note_opt;
	double cutoff_note_prev;
    int filter_circuit_prev;
	double lp_octave_offset_mult;
	double lp_octave_offset_prev;
	pole_t *cutoffNotePole;
	pole_t *spacingPole;
	// Pan
	pole_t *panPole;
	double 	pan_value;
	double pan[BATCH_SIZE];
	// Master Volume
	double master_vol[BATCH_SIZE];
	pole_t *volPole;
	// Notes
	note_t *curNote;
	note_t *newNote;
	note_t notes[NUM_NOTES];
	// Performance CV
	bool prev_cv_in_gate_connected;
	int prev_cv_midi_num;
	int prev_cv_velocity;
	// Glide
	double midiNumGlide;
	// GUI Interface
	class data_t *const properties;
	class outputs_t *const outputs;
	// Silence Detection
	int left_silence_counter;
	int right_silence_counter;
	// Functions
	inline double mw_bus_tick(void);
	inline double on_bus_tick(void);
	inline double osc1_tick(void);
	inline double osc2_tick(void);
	inline double osc3_tick(void);
	inline double noise_tick(void);
	inline void lfo_sync(void);
	inline void lfo_tick(void);
	inline double vol_env_tick(void);
	inline double filt_env_tick(void);
	inline double mixer_tick(void);
	inline double filter_tick(double mixed, double cur_vol_env, double cur_filt_env, int channel, bool mono);
	inline double pan_tick(void);
	inline double master_volume_tick(void);
	inline void update_freqs(void);
	inline void note_check(int i);
	inline void process_mono(int i);
public:
	// Public Interface
	dsp_t(data_t *const properties_init, outputs_t *const outputs_init);
    ~dsp_t();
	void reset(void);
	void init(const dsp_t *const prev);
	void process(TJBox_AudioSample **in_samples, TJBox_AudioSample **out_samples, int buf_size);
	void note(int startIndex, int midiNum, int velocity);
	void transport(float play_position);
};
