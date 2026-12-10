#include "JukeboxTypes.h"
#include <math.h>
#include <stdlib.h>
#include <stdio.h>
#include "circular.h"
#include "properties.h"
#include "outputs.h"
#include "dsp.h"
#include "oversample.h"

#define my_fmax(a, b) (((a) > (b)) ? (a) : (b))
#define my_fmin(a, b) (((a) < (b)) ? (a) : (b))
#define my_fabs(a) (((a) < 0) ? -(a) : (a)) 
#define midi_to_freq(midiNum) properties->master_tune_value*pow(2, (midiNum-69.0)/12.0)

const TJBox_Float32 kJBox_SilentThreshold = ((TJBox_Float32)2.0e-8f);

saw_t::saw_t(void)
	: waveform(0.0), scale(0.0), sync(false), d(0.0) {
	mem0 = mem1 = mem2 = mem3 = mem4 = mem5 = mem6 = 1.0;
	sample_0 = sample_1 = sample_2 = sample_3 = 0.0;
	compensation_filter = new compensation_t();
}

saw_t::~saw_t() {
	delete compensation_filter;
}


inline double saw_t::tick(int system_sample_rate, int N, double freq) {
	//if (1) {
		// Blandlimited Classical Waveforms using Intgrated Polynomial Interpolation
		// Valimaki, Nam
		double result;
		waveform += freq/system_sample_rate;
		if (waveform > 1.0) {
			waveform -= 1.0;
			d = waveform*system_sample_rate/freq;
			sync = true;
		}
		else {
			sync = false;
		}
		if (sample_1 > sample_2 && d > 0.0) {
			// lagrange
			sample_0 -= d*d*d*d/24 - d*d/12;
			sample_1 -= -d*d*d*d/8 + d*d*d/6 + d*d/2 - 1.0/24;
			sample_2 -= d*d*d*d/8 - d*d*d/3 - d*d/4 + d - 1.0/2;
			sample_3 -= -d*d*d*d/24 + d*d*d/6 - d*d/6 + 1.0/24;
			// B-spline
			//sample_0 -= d*d*d*d/24;
			//sample_1 -= -d*d*d*d/8 + d*d*d/6 + d*d/4 + d/6 + 1.0/24;
			//sample_2 -= d*d*d*d/8 - d*d*d/3 + 2*d/3 - 1.0/2;
			//sample_3 -= -d*d*d*d/24 + d*d*d/6 - d*d/4 + d/6 - 1.0/24;
			d = 0.0;
		}
		result = sample_0;
		sample_0 = sample_1;
		sample_1 = sample_2;
		sample_2 = sample_3;
		sample_3 = waveform;
		double output = compensation_filter->tick(2.0*result - 1.0);
		return output;
	//}
    /*
	else {
		// Alias-Suppressed Oscillators Based on Differentiated Polynomial Waveforms
		// Valimaki, Nam, Smith, Abel
		double P = system_sample_rate/freq;
		if (N == 2) {
			scale = P/4.0;
		}
		else if (N == 3) {
			scale = P*P/24.0;
		}
		else if (N == 4) {
			scale = P*P*P/192.0;
		}
		else if (N == 5) {
			scale = P*P*P*P/1920.0;
		}
		double polyN;
		double output;
		double saw1 = 2.0*waveform - 1.0;
		if (N == 1) {
			output = saw1;
		}
		else if (N == 2) {
			polyN = saw1*saw1;
			double diff1 = polyN - mem0;
			mem0 = polyN;
			output = diff1*scale;
		}
		else if (N == 3) {
			polyN = saw1*saw1*saw1 - saw1;
			double diff1 = polyN - mem0;
			mem0 = polyN;
			double diff2 = diff1 - mem1;
			mem1 = diff1;
			output = diff2*scale;
		}
		else if (N == 4) {
			polyN = saw1*saw1*saw1*saw1 - 2*saw1*saw1;
			double diff1 = polyN - mem0;
			mem0 = polyN;
			double diff2 = diff1 - mem1;
			mem1 = diff1;
			double diff3 = diff2 - mem2;
			mem2 = diff2;
			output = diff3*scale;
		}
		else if (N == 5) {
			polyN = saw1*saw1*saw1*saw1*saw1 - 10*saw1*saw1*saw1/3 + 7*saw1/3;
			double diff1 = polyN - mem0;
			mem0 = polyN;
			double diff2 = diff1 - mem1;
			mem1 = diff1;
			double diff3 = diff2 - mem2;
			mem2 = diff2;
			double diff4 = diff3 - mem3;
			mem3 = diff3;
			output = diff4*scale;
		}
		else if (N == 6) {
			polyN = saw1*saw1*saw1*saw1*saw1*saw1 - 5*saw1*saw1*saw1*saw1 + 7*saw1*saw1;
			double diff1 = (polyN - mem0)*P/2.0;
			mem0 = polyN;
			double diff2 = (diff1 - mem1)*P/2.0;
			mem1 = diff1;
			double diff3 = (diff2 - mem2)*P/2.0;
			mem2 = diff2;
			double diff4 = (diff3 - mem3)*P/2.0;
			mem3 = diff3;
			double diff5 = (diff4 - mem4)*P/2.0;
			mem4 = diff4;
			output = diff5/720.0;
		}
		else if (N == 7) {
			polyN = saw1*saw1*saw1*saw1*saw1*saw1*saw1 - 7*saw1*saw1*saw1*saw1*saw1 + 49*saw1*saw1*saw1/3 - 31*saw1/3;
			double diff1 = (polyN - mem0)*P/2.0;
			mem0 = polyN;
			double diff2 = (diff1 - mem1)*P/2.0;
			mem1 = diff1;
			double diff3 = (diff2 - mem2)*P/2.0;
			mem2 = diff2;
			double diff4 = (diff3 - mem3)*P/2.0;
			mem3 = diff3;
			double diff5 = (diff4 - mem4)*P/2.0;
			mem4 = diff4;
			double diff6 = (diff5 - mem5)*P/2.0;
			mem5 = diff5;
			output = diff6/5040.0;
		}
		else if (N == 8) {
			polyN = saw1*saw1*saw1*saw1*saw1*saw1*saw1*saw1 - 28*saw1*saw1*saw1*saw1*saw1*saw1/3 + 98*saw1*saw1*saw1*saw1/3 - 124*saw1*saw1/3;
			double diff1 = (polyN - mem0)*P/2.0;
			mem0 = polyN;
			double diff2 = (diff1 - mem1)*P/2.0;
			mem1 = diff1;
			double diff3 = (diff2 - mem2)*P/2.0;
			mem2 = diff2;
			double diff4 = (diff3 - mem3)*P/2.0;
			mem3 = diff3;
			double diff5 = (diff4 - mem4)*P/2.0;
			mem4 = diff4;
			double diff6 = (diff5 - mem5)*P/2.0;
			mem5 = diff5;
			double diff7 = (diff6 - mem6)*P/2.0;
			mem6 = diff6;
			output = diff7/40320.0;
		}
		waveform += freq/system_sample_rate;
		if (waveform > 1.0) {
			waveform -= 1.0;
			sync = true;
		}
		else {
			sync = false;
		}
		// Check waveform output
		if (output != output) {
			//WriteDebug("Oscillator Error: %f, %f\n", output, freq);
			waveform = 0.0;
			mem0 = mem1 = mem2 = mem3 = mem4 = mem5 = mem6 = 1.0;
			return 0.0;
		}
		else if (output < -5.0) {
			//WriteDebug("Oscillator Clip Low Error: %f %f\n", output, freq);
			return -5.0;
		}
		else if (output < -1.0) {
			//WriteDebug("Oscillator Clip Low Warning: %f\n", output);
			return output;
		}
		else if (output > 5.0) {
			//WriteDebug("Oscillator Clip High Error: %f %f\n", output, freq);
			return 5.0;
		}
		else if (output > 1.0) {
			//WriteDebug("Oscillator Clip High Warning: %f\n", output);
			return output;
		}
		return output;
	}
    */
}

tri_t::tri_t(void)
	: waveform(0.0) {
}

inline double tri_t::tick(int system_sample_rate, double duty, double freq, bool reset) {
	duty = my_fmax(0.01, duty);
	duty = my_fmin(0.99, duty);
	duty = 0.5*(duty + 1.0);
	double P = system_sample_rate/freq;
	double samples_pos = duty*P;
	double samples_neg = (1.0-duty)*P;
	double slope_pos = 1/samples_pos;
	double slope_neg = 1/samples_neg;
	if (reset) {
		waveform = 1.0;
	}
	if (waveform < 1.0) {
		waveform += slope_pos;
	}
	else if (waveform < 2.0) {
		waveform += slope_neg;
	}
	else {
		waveform -= 2.0;
	}
	double output;
	if (waveform < 1.0) {
		output = waveform;
	}
	else {
		output = 2.0 - waveform;
	}
	output *= 2.0;
	output -= 1.0;
	//WriteDebug("%f, %f, %f, %f, %f\n", duty, waveform, slope_pos, slope_neg, output);
	return output;
}

pwm_t::pwm_t(void)
	: waveform(0.0) {
}

inline double pwm_t::tick(int system_sample_rate, double duty, double freq, bool reset) {
	if (reset) {
		waveform = 0.0;
	}
	double P = system_sample_rate/freq;
	if (waveform > P) {
		waveform -= P;
	}
	double output;
	if (waveform > duty*P) {
		output = 1.0;
	}
	else {
		output = -1.0;
	}
	waveform += 1.0;
	return output;
}

random_walk_t::random_walk_t(void)
	: waveform(0.0), counter(0.0) {
	smoother = new pole_t(0);
}

random_walk_t::~random_walk_t() {
	delete smoother;
}


inline double random_walk_t::tick(int system_sample_rate, double freq) {
	double P = system_sample_rate/freq;
	if (counter > P) {
		counter -= P;
		waveform += rand()%3 - 1;
	}
	if (waveform > 10) {
		waveform = 10;
	}
	else if (waveform < -10) {
		waveform = -10;
	}
	counter += 1.0;
	return smoother->tick(system_sample_rate, waveform, 0.9999);
}

vcf_lp_t::vcf_lp_t(void) : g(0.0), y_a(0.0), y_b(0.0), y_c(0.0), y_d(0.0), y_d_prev(0.0),
	tanh_y_a(0.0), tanh_y_b(0.0), tanh_y_c(0.0), tanh_y_d(0.0),
	res_prev_lp1(0.0), res_prev_lp2(0.0), res_prev_lp3(0.0), res_prev_lp4(0.0),
	freq_prev_lp1(0.0), freq_prev_lp2(0.0), freq_prev_lp3(0.0), freq_prev_lp4(0.0),
	k(0.0), p(0.0), c(0.0), y(0.0),
	in_level(0.0), out_level(0.0), k_var(0.0) {
	pole_1 = new pole_lp_t();
	pole_2 = new pole_lp_t();
	pole_3 = new pole_lp_t();
	pole_4 = new pole_lp_t();
	in_leaky = new leaky_t();
	out_leaky = new leaky_t();
    in_samples = new circular_buffer_t();
    up_samples = new circular_buffer_t();
    filt_samples = new circular_buffer_t();
    out_samples = new circular_buffer_t();
    oversampler = new oversample_t();
}

vcf_lp_t::~vcf_lp_t() {
	delete pole_1;
	delete pole_2;
	delete pole_3;
	delete pole_4;
	delete in_leaky;
	delete out_leaky;
    delete in_samples;
    delete up_samples;
    delete filt_samples;
    delete out_samples;
    delete oversampler;
}

void vcf_lp_t::reset(void) {
	res_prev_lp1 = -1.0;
	res_prev_lp2 = -1.0;
	res_prev_lp3 = -1.0;
	res_prev_lp4 = -1.0;
	freq_prev_lp1 = 0.0;
	freq_prev_lp2 = 0.0;
	freq_prev_lp3 = 0.0;
	freq_prev_lp4 = 0.0;
}

inline double vcf_lp_t::lp1_tick(int circuit, int system_sample_rate, double freq, double res, double input) {
    int oversample_factor = 2; // Future quality improvement: 4x oversampling -> int oversample_factor = 4;
	in_level = in_leaky->tick(system_sample_rate, 0.0001, input);
	if (out_level > 1.2*in_level) {
		if (k_var > 0.0) {
			k_var -= 0.01*system_sample_rate/44100;
		}
	}
	else {
		k_var = k;
	}
	double output;
	res *= 120.0/127.0;
	if (res != res_prev_lp1 || freq != freq_prev_lp1) {
		double check_freq = freq;
		if (circuit == FILTER_CIRCUIT_NONLINEAR) {
			check_freq = freq/oversample_factor;
		}
		if (check_freq < 500) {
			k = 0.5 + (3.75 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 7.9/7.5;
			}
		}
		else if (check_freq < 1000) {
			k = 0.5 + (3.70 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 8.2/7.4;
			}
		}
		else {
			k = 0.5 + (3.65 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 9.1/7.3;
			}
		}
		res_prev_lp1 = res;
	}
	if (circuit == FILTER_CIRCUIT_NONLINEAR || circuit > FILTER_CIRCUIT_BYPASS) {
		double k_drive = 1.0;
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			input *= 2;
			k_drive = 1.12;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			input *= 4;
			k_drive = 1.28;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			input *= 6;
			k_drive = 1.48;
		}
		// calculate g
		if (freq != freq_prev_lp1) {
            g = 1.0 - exp(-2.0*PI*freq/(oversample_factor*system_sample_rate));
			freq_prev_lp1 = freq;
		}
        // upsample
        in_samples->pushSample(input);
        oversampler->upsample(in_samples, up_samples, oversample_factor);
		// filter
		const double Vt = 3.0*0.5/PI;
        while (up_samples->offset() > 0) {
            double input_up = up_samples->popSample();
			double tanh_x = tanh((input_up - k_drive*k_var*0.5*(y_d + y_d_prev))/(2*Vt));
			y_a += 2*Vt*g*(tanh_x - tanh_y_a);
			tanh_y_a = tanh(y_a/(2*Vt));
			y_b += 2*Vt*g*(tanh_y_a - tanh_y_b);
			tanh_y_b = tanh(y_b/(2*Vt));
			y_c += 2*Vt*g*(tanh_y_b - tanh_y_c);
			tanh_y_c = tanh(y_c/(2*Vt));
			y_d_prev = y_d;
			y_d += 2*Vt*g*(tanh_y_c - tanh_y_d);
			tanh_y_d = tanh(y_d/(2*Vt));
            filt_samples->pushSample(y_a);
		}
        // downsample
        oversampler->downsample(filt_samples, out_samples, oversample_factor);
        output = out_samples->popSample();
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			output /= 1.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			output /= 2.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			output /= 3.5;
		}
	}
	else {
		if (freq != freq_prev_lp1) {
			double omega = 2*PI*1.005*(freq/system_sample_rate);
			double pow_omega_5 = omega*omega*omega*omega*omega;
			double pow_omega_4 = omega*omega*omega*omega;
			double pow_omega_3 = omega*omega*omega;
			double pow_omega_2 = omega*omega;
			if (omega > PI/6) {
				p = 0.0048000*pow_omega_5 - 0.0436210*pow_omega_4 + 0.1669839*pow_omega_3 - 0.4392918*pow_omega_2 + 0.9913118*omega - 0.9936003; 
				c = 3.4605e-04*pow_omega_5 - 1.1467e-02*pow_omega_4 + 6.3339e-02*pow_omega_3 - 1.5166e-01*pow_omega_2 + 7.8162e-02*omega + 9.9956e-01;
			}
			else {
				p = 0.10130*pow_omega_5 - 0.24323*pow_omega_4 + 0.36306*pow_omega_3 - 0.55812*pow_omega_2 + 1.03349*omega - 1.00007;
				c = -0.381773*pow_omega_5 + 0.553162*pow_omega_4 - 0.246518*pow_omega_3 - 0.074216*pow_omega_2 + 0.069806*omega + 0.999777;
			}
			freq_prev_lp1 = freq;
		}
		double x = input;
		x -= c*k_var*y;
		double G1 = pole_1->tick(p, x);
		double G2 = pole_2->tick(p, G1);
		double G3 = pole_3->tick(p, G2);
		double G4 = pole_4->tick(p, G3);
		y = G4;
		output = G1;
	}
	out_level = out_leaky->tick(system_sample_rate, 0.0001, output);
	return output;
}

inline double vcf_lp_t::lp2_tick(int circuit, int system_sample_rate, double freq, double res, double input) {
    int oversample_factor = 2;
	in_level = in_leaky->tick(system_sample_rate, 0.0001, input);
	if (out_level > 1.2*in_level) {
		if (k_var > 0.0) {
			k_var -= 0.01*system_sample_rate/44100;
		}
	}
	else {
		k_var = k;
	}
	double output;
	res *= 120.0/127.0;
	if (res != res_prev_lp2 || freq != freq_prev_lp2) {
		double check_freq = freq;
		if (circuit == FILTER_CIRCUIT_NONLINEAR) {
			check_freq = freq/oversample_factor;
		}
		if (check_freq < 500) {
			k = 0.5 + (3.75 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 7.9/7.5;
			}
		}
		else if (check_freq < 1000) {
			k = 0.5 + (3.70 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 8.2/7.4;
			}
		}
		else {
			k = 0.5 + (3.65 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 9.1/7.3;
			}
		}
		res_prev_lp2 = res;
	}
	if (circuit == FILTER_CIRCUIT_NONLINEAR || circuit > FILTER_CIRCUIT_BYPASS) {
		double k_drive = 1.0;
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			input *= 2;
			k_drive = 1.12;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			input *= 4;
			k_drive = 1.28;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			input *= 6;
			k_drive = 1.48;
		}
		// calculate g
		if (freq != freq_prev_lp2) {
            g = 1.0 - exp(-2.0*PI*freq/(oversample_factor*system_sample_rate));
			freq_prev_lp2 = freq;
		}
        // upsample
        in_samples->pushSample(input);
        oversampler->upsample(in_samples, up_samples, oversample_factor);
		// filter
		const double Vt = 3.0*0.5/PI;
        while (up_samples->offset() > 0) {
            double input_up = up_samples->popSample();
			double tanh_x = tanh((input_up - k_drive*k_var*0.5*(y_d + y_d_prev))/(2*Vt));
			y_a += 2*Vt*g*(tanh_x - tanh_y_a);
			tanh_y_a = tanh(y_a/(2*Vt));
			y_b += 2*Vt*g*(tanh_y_a - tanh_y_b);
			tanh_y_b = tanh(y_b/(2*Vt));
			y_c += 2*Vt*g*(tanh_y_b - tanh_y_c);
			tanh_y_c = tanh(y_c/(2*Vt));
			y_d_prev = y_d;
			y_d += 2*Vt*g*(tanh_y_c - tanh_y_d);
			tanh_y_d = tanh(y_d/(2*Vt));
            filt_samples->pushSample(y_b);
        }
        // downsample
        oversampler->downsample(filt_samples, out_samples, oversample_factor);
        output = out_samples->popSample();
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			output /= 1.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			output /= 2.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			output /= 3.5;
		}
	}
	else {
		if (freq != freq_prev_lp2) {
			double omega = 2*PI*1.005*(freq/system_sample_rate);
			double pow_omega_5 = omega*omega*omega*omega*omega;
			double pow_omega_4 = omega*omega*omega*omega;
			double pow_omega_3 = omega*omega*omega;
			double pow_omega_2 = omega*omega;
			if (omega > PI/6) {
				p = 0.0047014*pow_omega_5 - 0.0430546*pow_omega_4 + 0.1659387*pow_omega_3 - 0.4387505*pow_omega_2 + 0.9914044*omega - 0.9934774; 
				c = 3.9174e-04*pow_omega_5 - 1.2272e-02*pow_omega_4 + 6.6503e-02*pow_omega_3 - 1.5795e-01*pow_omega_2 + 8.1294e-02*omega + 9.9893e-01;
			}
			else {
				p = 0.098790*pow_omega_5 - 0.242551*pow_omega_4 + 0.363380*pow_omega_3 - 0.558437*pow_omega_2 + 1.034056*omega - 1.000069;
				c = -0.9230835*pow_omega_5 + 1.3205086*pow_omega_4 - 0.6397512*pow_omega_3 + 0.0097770*pow_omega_2 + 0.0641462*omega + 0.9994524;
			}
			freq_prev_lp2 = freq;
		}
		double x = input;
		x -= c*k_var*y;
		double G1 = pole_1->tick(p, x);
		double G2 = pole_2->tick(p, G1);
		double G3 = pole_3->tick(p, G2);
		double G4 = pole_4->tick(p, G3);
		y = G4;
		output = G2;
	}
	out_level = out_leaky->tick(system_sample_rate, 0.0001, output);
	return output;
}

inline double vcf_lp_t::lp3_tick(int circuit, int system_sample_rate, double freq, double res, double input) {
    int oversample_factor = 2;
	in_level = in_leaky->tick(system_sample_rate, 0.0001, input);
	if (out_level > 1.2*in_level) {
		if (k_var > 0.0) {
			k_var -= 0.01*system_sample_rate/44100;
		}
	}
	else {
		k_var = k;
	}
	double output;
	res *= 120.0/127.0;
	if (res != res_prev_lp3 || freq != freq_prev_lp3) {
		double check_freq = freq;
		if (circuit == FILTER_CIRCUIT_NONLINEAR) {
			check_freq = freq/oversample_factor;
		}
		if (check_freq < 500) {
			k = 0.5 + (3.75 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 7.9/7.5;
			}
		}
		else if (check_freq < 1000) {
			k = 0.5 + (3.70 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 8.2/7.4;
			}
		}
		else {
			k = 0.5 + (3.65 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 9.1/7.3;
			}
		}
		res_prev_lp3 = res;
	}
	if (circuit == FILTER_CIRCUIT_NONLINEAR || circuit > FILTER_CIRCUIT_BYPASS) {
		double k_drive = 1.0;
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			input *= 2;
			k_drive = 1.12;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			input *= 4;
			k_drive = 1.28;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			input *= 6;
			k_drive = 1.48;
		}
		// calculate g
		if (freq != freq_prev_lp3) {
            g = 1.0 - exp(-2.0*PI*freq/(oversample_factor*system_sample_rate));
			freq_prev_lp3 = freq;
		}
        // upsample
        in_samples->pushSample(input);
        oversampler->upsample(in_samples, up_samples, oversample_factor);
		// filter
		const double Vt = 3.0*0.5/PI;
        while (up_samples->offset() > 0) {
            double input_up = up_samples->popSample();
            double tanh_x = tanh((input_up - k_drive*k_var*0.5*(y_d + y_d_prev))/(2*Vt));
			y_a += 2*Vt*g*(tanh_x - tanh_y_a);
			tanh_y_a = tanh(y_a/(2*Vt));
			y_b += 2*Vt*g*(tanh_y_a - tanh_y_b);
			tanh_y_b = tanh(y_b/(2*Vt));
			y_c += 2*Vt*g*(tanh_y_b - tanh_y_c);
			tanh_y_c = tanh(y_c/(2*Vt));
			y_d_prev = y_d;
			y_d += 2*Vt*g*(tanh_y_c - tanh_y_d);
			tanh_y_d = tanh(y_d/(2*Vt));
            filt_samples->pushSample(y_c);
        }
        // downsample
        oversampler->downsample(filt_samples, out_samples, oversample_factor);
        output = out_samples->popSample();
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			output /= 1.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			output /= 2.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			output /= 3.5;
		}
	}
	else {
		if (freq != freq_prev_lp3) {
			double omega = 2*PI*1.005*(freq/system_sample_rate);
			double pow_omega_5 = omega*omega*omega*omega*omega;
			double pow_omega_4 = omega*omega*omega*omega;
			double pow_omega_3 = omega*omega*omega;
			double pow_omega_2 = omega*omega;
			if (omega > PI/6) {
				p = 0.0047686*pow_omega_5 - 0.0435769*pow_omega_4 + 0.1676014*pow_omega_3 - 0.4413737*pow_omega_2 + 0.9932298*omega - 0.9937110; 
				c = 3.7923e-04*pow_omega_5 - 1.2758e-02*pow_omega_4 + 6.8965e-02*pow_omega_3 - 1.6357e-01*pow_omega_2 + 8.4069e-02*omega + 9.9948e-01;
			}
			else {
				p = 0.12251*pow_omega_5 - 0.26792*pow_omega_4 + 0.37307*pow_omega_3 - 0.56076*pow_omega_2 + 1.03491*omega - 1.00008;
				c = -0.213534*pow_omega_5 + 0.310429*pow_omega_4 - 0.115284*pow_omega_3 - 0.114408*pow_omega_2 + 0.078175*omega + 0.999655;
			}
			freq_prev_lp3 = freq;
		}
		double x = input;
		x -= c*k_var*y;
		double G1 = pole_1->tick(p, x);
		double G2 = pole_2->tick(p, G1);
		double G3 = pole_3->tick(p, G2);
		double G4 = pole_4->tick(p, G3);
		y = G4;
		output = G3;
	}
	out_level = out_leaky->tick(system_sample_rate, 0.0001, output);
	return output;
}

inline double vcf_lp_t::lp4_tick(int circuit, int system_sample_rate, double freq, double res, double input) {
    int oversample_factor = 2;
	in_level = in_leaky->tick(system_sample_rate, 0.0001, input);
	if (out_level > 1.2*in_level) {
		if (k_var > 0.0) {
			k_var -= 0.01*system_sample_rate/44100;
		}
	}
	else {
		k_var = k;
	}
	double output;
	res *= 120.0/127.0;
	if (res != res_prev_lp4 || freq != freq_prev_lp4) {
		double check_freq = freq;
		if (circuit == FILTER_CIRCUIT_NONLINEAR) {
			check_freq = freq/oversample_factor;
		}
		if (check_freq < 500) {
			k = 0.5 + (3.75 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 7.9/7.5;
			}
		}
		else if (check_freq < 1000) {
			k = 0.5 + (3.70 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 8.2/7.4;
			}
		}
		else {
			k = 0.5 + (3.65 - 0.5)*res/7.0;
			k = my_fmin(k, 3.95);
			if (circuit == FILTER_CIRCUIT_NONLINEAR) {
				k *= 9.1/7.3;
			}
		}
		res_prev_lp4 = res;
	}
	if (circuit == FILTER_CIRCUIT_NONLINEAR || circuit > FILTER_CIRCUIT_BYPASS) {
		double k_drive = 1.0;
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			input *= 2;
			k_drive = 1.12;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			input *= 4;
			k_drive = 1.28;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			input *= 6;
			k_drive = 1.48;
		}
		// calculate g
		if (freq != freq_prev_lp4) {
            g = 1.0 - exp(-2.0*PI*freq/(oversample_factor*system_sample_rate));
			freq_prev_lp4 = freq;
		}
        // upsample
        in_samples->pushSample(input);
        oversampler->upsample(in_samples, up_samples, oversample_factor);
		// filter
		const double Vt = 3.0*0.5/PI;
        while (up_samples->offset() > 0) {
            double input_up = up_samples->popSample();
            double tanh_x = tanh((input_up - k_drive*k_var*0.5*(y_d + y_d_prev))/(2*Vt));
			y_a += 2*Vt*g*(tanh_x - tanh_y_a);
			tanh_y_a = tanh(y_a/(2*Vt));
			y_b += 2*Vt*g*(tanh_y_a - tanh_y_b);
			tanh_y_b = tanh(y_b/(2*Vt));
			y_c += 2*Vt*g*(tanh_y_b - tanh_y_c);
			tanh_y_c = tanh(y_c/(2*Vt));
			y_d_prev = y_d;
			y_d += 2*Vt*g*(tanh_y_c - tanh_y_d);
			tanh_y_d = tanh(y_d/(2*Vt));
            filt_samples->pushSample(y_d);
        }
        // downsample
        oversampler->downsample(filt_samples, out_samples, oversample_factor);
        output = out_samples->popSample();
		if (circuit == FILTER_CIRCUIT_DRIVE_I) {
			output /= 1.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_II) {
			output /= 2.8;
		}
		else if (circuit == FILTER_CIRCUIT_DRIVE_III) {
			output /= 3.5;
		}
	}
	else {	
		if (freq != freq_prev_lp4) {
			double omega = 2*PI*1.005*(freq/system_sample_rate);
			double pow_omega_5 = omega*omega*omega*omega*omega;
			double pow_omega_4 = omega*omega*omega*omega;
			double pow_omega_3 = omega*omega*omega;
			double pow_omega_2 = omega*omega;
			if (omega > PI/6) {
				p = 0.0046918*pow_omega_5 - 0.0431154*pow_omega_4 + 0.1666894*pow_omega_3 - 0.4407884*pow_omega_2 + 0.9931584*omega - 0.9935217;
				c = 3.6311e-04*pow_omega_5 - 1.3316e-02*pow_omega_4+ 7.1606e-02*pow_omega_3 - 1.6954e-01*pow_omega_2 + 8.7065e-02*omega + 9.9823e-01;
			}
			else {
				p = 0.093608*pow_omega_5 - 0.231335*pow_omega_4 + 0.355746*pow_omega_3 - 0.557338*pow_omega_2 + 1.035123*omega - 1.000064;
				c = -1.169892*pow_omega_5 + 1.666437*pow_omega_4 - 0.811486*pow_omega_3 + 0.037621*pow_omega_2 + 0.066306*omega + 0.998841;
			}
			freq_prev_lp4 = freq;
		}
		double x = input;
		x -= c*k_var*y;
		double G1 = pole_1->tick(p, x);
		double G2 = pole_2->tick(p, G1);
		double G3 = pole_3->tick(p, G2);
		double G4 = pole_4->tick(p, G3);
		y = G4;
		output = G4;
	}
	out_level = out_leaky->tick(system_sample_rate, 0.0001, output);
	return output;
}


inline double vcf_hp_t::hp1_tick(int system_sample_rate, double freq, double input) {
    double k = 0.2;
	if (freq != freq_prev_hp1) {
		double omega = 2*PI*(freq/system_sample_rate);
		double pow_omega_5 = omega*omega*omega*omega*omega;
		double pow_omega_4 = omega*omega*omega*omega;
		double pow_omega_3 = omega*omega*omega;
		double pow_omega_2 = omega*omega;
		c = 0.0081010*pow_omega_5 - 0.0445381*pow_omega_4  + 0.1099329*pow_omega_3 - 0.1825532*pow_omega_2 + 0.3902737*omega + 0.9994933;
		d = 1/tan(0.5*omega); // bilinear frequency warping
		freq_prev_hp1 = freq;
	}
	double x = input;
	x -= c*k*y;
	double G1 = pole_1->tick(d, x);
	double G2 = pole_2->tick(d, G1);
	double G3 = pole_3->tick(d, G2);
	double G4 = pole_4->tick(d, G3);
	y = G4;
	return G1;
}

inline double vcf_hp_t::hp2_tick(int system_sample_rate, double freq, double input) {
    double k = 0.2;
	if (freq != freq_prev_hp2) {
		double omega = 2*PI*(freq/system_sample_rate);
		double pow_omega_5 = omega*omega*omega*omega*omega;
		double pow_omega_4 = omega*omega*omega*omega;
		double pow_omega_3 = omega*omega*omega;
		double pow_omega_2 = omega*omega;
		c = 0.010086*pow_omega_5 - 0.055089*pow_omega_4 + 0.095062*pow_omega_3 - 0.207971*pow_omega_2 + 0.553943*omega + 0.999265;
		d = 1/tan(0.5*omega); // bilinear frequency warping
		freq_prev_hp2 = freq;
	}
	double x = input;
	x -= c*k*y;
	double G1 = pole_1->tick(d, x);
	double G2 = pole_2->tick(d, G1);
	double G3 = pole_3->tick(d, G2);
	double G4 = pole_4->tick(d, G3);
	y = G4;
	return G2;
}

inline double vcf_hp_t::hp3_tick(int system_sample_rate, double freq, double input) {
    double k = 0.2;
	if (freq != freq_prev_hp3) {
		double omega = 2*PI*(freq/system_sample_rate);
		double pow_omega_5 = omega*omega*omega*omega*omega;
		double pow_omega_4 = omega*omega*omega*omega;
		double pow_omega_3 = omega*omega*omega;
		double pow_omega_2 = omega*omega;
		c = 0.062549*pow_omega_5 - 0.335173*pow_omega_4 + 0.592688*pow_omega_3 - 0.578359*pow_omega_2 + 0.738568*omega + 0.998486;
		d = 1/tan(0.5*omega); // bilinear frequency warping
		freq_prev_hp3 = freq;
	}
	double x = input;
	x -= c*k*y;
	double G1 = pole_1->tick(d, x);
	double G2 = pole_2->tick(d, G1);
	double G3 = pole_3->tick(d, G2);
	double G4 = pole_4->tick(d, G3);
	y = G4;
	return G3;
}

inline double vcf_hp_t::hp4_tick(int system_sample_rate, double freq, double input) {
    double k = 0.2;
	if (freq != freq_prev_hp4) {
		double omega = 2*PI*(freq/system_sample_rate);
		double pow_omega_5 = omega*omega*omega*omega*omega;
		double pow_omega_4 = omega*omega*omega*omega;
		double pow_omega_3 = omega*omega*omega;
		double pow_omega_2 = omega*omega;
		c = 0.098604*pow_omega_5 - 0.383573*pow_omega_4 + 0.355581*pow_omega_3 - 0.121791*pow_omega_2 + 0.679315*omega + 1.001874;
		d = 1/tan(0.5*omega); // bilinear frequency warping
		freq_prev_hp4 = freq;
	}
	double x = input;
	x -= c*k*y;
	double G1 = pole_1->tick(d, x);
	double G2 = pole_2->tick(d, G1);
	double G3 = pole_3->tick(d, G2);
	double G4 = pole_4->tick(d, G3);
	y = G4;
	return G4;
}

inline double dsp_t::filter_tick(double mixed_sample, double cur_vol_env, double cur_filt_env, int channel, bool mono) {
	if (properties->filter_circuit == FILTER_CIRCUIT_BYPASS) {
		return mixed_sample;
	}
	double filtered = 0.0;
	double resonated = 0.0;
	// cutoff
	double cutoff_note = cutoff_note_opt;
	if (properties->cutoff_value != cutoff_value_prev || properties->filter_circuit != filter_circuit_prev) {
		cutoff_note = 69.0 + 12.0*log(properties->cutoff_value/properties->master_tune_value)/log(2.0);
        if (properties->filter_circuit == FILTER_CIRCUIT_NONLINEAR || properties->filter_circuit > FILTER_CIRCUIT_BYPASS) {
            cutoff_note += 0.1;
        }
		cutoff_note_opt = cutoff_note;
		cutoff_value_prev = properties->cutoff_value;
        filter_circuit_prev = properties->filter_circuit;
	}
	cutoff_note += properties->kb_cont_amount_filtered*(midiNumGlide - 64);
	cutoff_note += cur_filt_env*12*(7.0/5.0)*properties->filter_amount_value;
	if (properties->mw_destination == MW_DESTINATION_FILT) {
		cutoff_note += 36*mw_bus_tick();
	}
	if (properties->on_destination == ON_DESTINATION_FILT) {
		cutoff_note += 36*on_bus_tick();
	}
	cutoff_note = cutoffNotePole->tick(properties->system_sample_rate, cutoff_note, 0.99);
	double cutoff_processed = cutoff_processed_prev;
	if (cutoff_note != cutoff_note_prev) {
		cutoff_processed = midi_to_freq(cutoff_note);
		cutoff_processed_prev = cutoff_processed;
		cutoff_note_prev = cutoff_note;
	}
	double lp_freq = cutoff_processed;
	double lp_freq_with_spacing = cutoff_processed;
	double spacing_value = properties->spacing_value;
	if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_SPACING) {
		spacing_value += 2.5*mw_bus_tick();
	}
	if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_SPACING) {
		spacing_value += 2.5*on_bus_tick();
	}
	spacing_value = spacingPole->tick(properties->system_sample_rate, spacing_value, 0.99);
	if (properties->mode == MODE_DUAL_LP && channel == left_channel) {
		double lp_octave_offset = spacing_value;
		if (lp_octave_offset != lp_octave_offset_prev) {
			lp_octave_offset_mult = pow(2, lp_octave_offset);
			lp_octave_offset_prev = lp_octave_offset;
		}
		lp_freq_with_spacing *= lp_octave_offset_mult;
	}
	if (lp_freq > LP_CUTOFF_MAX) {
		lp_freq = LP_CUTOFF_MAX;
	}
	else if (lp_freq < LP_CUTOFF_MIN) {
		lp_freq = LP_CUTOFF_MIN;
	}
	if (lp_freq_with_spacing > LP_CUTOFF_MAX) {
		lp_freq_with_spacing = LP_CUTOFF_MAX;
	}
	else if (lp_freq_with_spacing < LP_CUTOFF_MIN) {
		lp_freq_with_spacing = LP_CUTOFF_MIN;
	}
	// resonance
	double resonance_value = properties->resonance_value; 
	if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_RESONANCE) {
		resonance_value += 10*mw_bus_tick();
		if (resonance_value > 10.0) {
			resonance_value = 10.0;
		}
		else if (resonance_value < 0.0) {
			resonance_value = 0.0;
		}
	}
	if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_RESONANCE) {
		resonance_value += 10*on_bus_tick();
		if (resonance_value > 10.0) {
			resonance_value = 10.0;
		}
		else if (resonance_value < 0.0) {
			resonance_value = 0.0;
		}
	}
	// lowpass
	switch (properties->lp_poles) {
		case LP_POLES_1 :
			filtered = vcf_lp[channel]->lp1_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq_with_spacing, resonance_value, mixed_sample);
			break;
		case LP_POLES_2 :
			filtered = vcf_lp[channel]->lp2_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq_with_spacing, resonance_value, mixed_sample);
			break;
		case LP_POLES_3 :
			filtered = vcf_lp[channel]->lp3_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq_with_spacing, resonance_value, mixed_sample);
			break;
		case LP_POLES_4 :
			filtered = vcf_lp[channel]->lp4_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq_with_spacing, resonance_value, mixed_sample);
			break;
	}
	resonated = resonator[channel]->tick(properties->system_sample_rate, resonance_value, 1.04*lp_freq_with_spacing);
	if (properties->mode == MODE_DUAL_LP && channel == left_channel && mono) {
		filtered *= 0.5;
		switch (properties->lp_poles) {
			case LP_POLES_1 :
				filtered += 0.5*vcf_lp[right_channel]->lp1_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq, resonance_value, mixed_sample);
				break;
			case LP_POLES_2 :
				filtered += 0.5*vcf_lp[right_channel]->lp2_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq, resonance_value, mixed_sample);
				break;
			case LP_POLES_3 :
				filtered += 0.5*vcf_lp[right_channel]->lp3_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq, resonance_value, mixed_sample);
				break;
			case LP_POLES_4 :
				filtered += 0.5*vcf_lp[right_channel]->lp4_tick(properties->filter_circuit, properties->system_sample_rate, lp_freq, resonance_value, mixed_sample);
				break;
		}
		resonated *= 0.5;
		resonated += 0.5*resonator[right_channel]->tick(properties->system_sample_rate, resonance_value, properties->cutoff_value);
	}
	// highpass
	if (properties->mode == MODE_HP_LP) {
		double hp_octave_offset = spacing_value - 4;
		double hp_freq_with_spacing = cutoff_processed;
		hp_freq_with_spacing *= pow(2, hp_octave_offset);
		if (hp_freq_with_spacing > HP_CUTOFF_MAX) {
			hp_freq_with_spacing = HP_CUTOFF_MAX;
		}
		else if (hp_freq_with_spacing < HP_CUTOFF_MIN) {
			hp_freq_with_spacing = HP_CUTOFF_MIN;
		}
		switch (properties->hp_poles) {
			case HP_POLES_1 :
				filtered = vcf_hp[channel]->hp1_tick(properties->system_sample_rate, hp_freq_with_spacing, filtered);
				break;
			case HP_POLES_2 :
				filtered = vcf_hp[channel]->hp2_tick(properties->system_sample_rate, hp_freq_with_spacing, filtered);
				break;
			case HP_POLES_3 :
				filtered = vcf_hp[channel]->hp3_tick(properties->system_sample_rate, hp_freq_with_spacing, filtered);
				break;
			case HP_POLES_4 :
				filtered = vcf_hp[channel]->hp4_tick(properties->system_sample_rate, hp_freq_with_spacing, filtered);
				break;
		}
	}
	filtered += cur_vol_env*resonated;
	return filtered;
}

inline double dsp_t::master_volume_tick(void) {
	double master_volume_filtered = properties->master_volume_filtered;
	bool modulation = false;
	if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == ON_PGM_DEST_MASTER_VOL) {
		master_volume_filtered += mw_bus_tick();
		if (master_volume_filtered > 1.0) {
			master_volume_filtered = 1.0;
		}
		else if (master_volume_filtered < 0.0) {
			master_volume_filtered = 0.0;
		}
		modulation = true;
	}
	if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_MASTER_VOL) {
		master_volume_filtered += on_bus_tick();
		if (master_volume_filtered > 1.0) {
			master_volume_filtered = 1.0;
		}
		else if (master_volume_filtered < 0.0) {
			master_volume_filtered = 0.0;
		}
		modulation = true;
	}
	if (modulation) {
		master_volume_filtered = volPole->tick(properties->system_sample_rate, master_volume_filtered, 0.99);
	}
	return master_volume_filtered*master_volume_filtered*master_volume_filtered;
}

inline double dsp_t::osc1_tick(void) {
	if (vol_env_opt < kJBox_SilentThreshold) {
		// optimization
		return 0.0;
	}
	if (osc1Ticked) {
		return osc1Output;
	}
	if (properties->three_one_fm) {
		double keyboard_freq = midi_to_freq(midiNumGlide);
		const double osc3_bias_offset[6][6] = {{ 0.0, -1.5, -3.0, -3.4, -3.6, -3.6},
											   { 0.0, -0.4, -1.6, -2.0, -2.0, -2.1},
											   { 0.0, -0.1, -1.1, -1.4, -1.5, -1.6},
											   { 0.0,  0.0, -0.8, -1.2, -1.3, -1.3},
											   { 0.0,  0.0, -0.8, -1.1, -1.2, -1.2},
											   { 0.0,  0.0, -0.7, -1.1, -1.1, -1.1}};
		const double osc3_bias_slope[6][6] = {{-1.9,  0.2,  2.6,  3.2,  3.5,  3.6},
											  {-1.5, -1.3,  0.6,  1.2,  1.2,  1.4},
											  {-1.4, -1.6, -0.1,  0.3,  0.5,  0.7},
											  {-1.4, -1.7, -0.5,  0.1,  0.2,  0.3},
											  {-1.3, -1.7, -0.5,  0.0,  0.1,  0.2},
											  {-1.3, -1.7, -0.6,  0.0,  0.0,  0.0}};
		const double osc3_bias_offset_low = 2.2;
		double osc3Bias = 0.0;
		if (properties->three_frequency) {
			osc3Bias = 0.02*osc3_bias_offset_low;
			double osc3 = osc3_tick();
			if (osc3 > 0) {
				osc1Freq += 1.72*osc1Freq*(osc3Bias + osc3);
			}
			else {
				osc1Freq += 0.8*osc1Freq*(osc3Bias + osc3);
			}
		}
		else {
			osc3Bias = 0.02*osc3_bias_offset[properties->osc1_octave][properties->osc3_octave];
			osc3Bias += 0.00002*osc3_bias_slope[properties->osc1_octave][properties->osc3_octave]*(keyboard_freq - 440);
			double osc3 = osc3DCBlocker->tick(properties->system_sample_rate, 10, osc3_tick());
			osc1Freq += 1.72*osc1Freq*(osc3Bias + osc3);
		}
	}
	if (osc1Freq > 15000) {
		//WriteDebug("OSC 1 Frequency Clip High: %f\n", osc1Freq);
		osc1Freq = 15000;
	}
	else if (osc1Freq < 8) {
		//WriteDebug("OSC 1 Frequency Clip Low: %f\n", osc1Freq);
		osc1Freq = 8;
	}
	else if (osc1Freq != osc1Freq) {
		//WriteDebug("OSC 1 Frequency Error: %f\n", osc1Freq);
		osc1Freq = 8;
	}
	double crossfade_delta = 0.02;
	// Common Elements
	double osc1_wave_filtered = properties->osc1_wave_filtered;
	if (properties->mw_destination == MW_DESTINATION_WAVE) {
		osc1_wave_filtered += mw_bus_tick();
		if (osc1_wave_filtered > 1.0) {
			osc1_wave_filtered = 1.0;
		}
		else if (osc1_wave_filtered < 0.0) {
			osc1_wave_filtered = 0.0;
		}
	}
	if (properties->on_destination == ON_DESTINATION_WAVE) {
		osc1_wave_filtered += on_bus_tick();
		if (osc1_wave_filtered > 1.0) {
			osc1_wave_filtered = 1.0;
		}
		else if (osc1_wave_filtered < 0.0) {
			osc1_wave_filtered = 0.0;
		}
	}
	double osc1FreqFiltered = osc1FreqPole->tick(properties->system_sample_rate, osc1Freq, 0.9);
	if (properties->osc1_octave > 2) {
		osc1_wave_filtered = osc1WavePole->tick(properties->system_sample_rate, osc1_wave_filtered, 0.999);
	}
	double osc1_wave = 0.95*osc1_wave_filtered;
	double wave_shape_skewed;
	double middle = 1.0/3.0;
	if (osc1_wave > middle) {
		wave_shape_skewed = (0.5/(1.0 - middle))*(osc1_wave - middle) + 0.5;
	}
	else {
		wave_shape_skewed = (0.5/middle)*osc1_wave;
	}
	double osc_shared_saw = osc1Saw->tick(properties->system_sample_rate, octaveN[properties->osc1_octave], osc1FreqFiltered);
	osc1Buffer->pushSample(osc_shared_saw);
	osc1Buffer->popSample();
	
	double oscillator_tri_thru_mid = 0.0;
	if (osc1_wave < (middle + crossfade_delta)) {
		// Oscillator Waveform: Left Half of Wave Knob
		double osc_duty_tri = my_fmax(0.0, my_fmin(1.0, 1.0 - 2.0*wave_shape_skewed)); // tri-saw duty
		double dd2 = 0.5*osc_duty_tri*properties->system_sample_rate/osc1FreqFiltered;
		double osc_shared_pwm_half_duty = -1.0*(0.5*osc_duty_tri - 0.5) + 0.5*osc_shared_saw - 0.5*osc1Buffer->delayed(dd2);
		double osc_shared_tri = 0.05*osc1FreqFiltered*osc1TriPole->tick(properties->system_sample_rate, osc_shared_pwm_half_duty, 0.995) - 0.025*osc1FreqFiltered*(1-osc_duty_tri);

		double osc_tri_tri       = 0.62*osc_duty_tri*osc_shared_tri;                       // Traingle wave at half duty cycle
		double osc_tri_saw       = 1.2*(1.0 - osc_duty_tri)*osc_shared_saw;                // ramp slope increases as waveform transitions from triangle to saw
		double osc_tri_main      = osc_tri_tri + osc_tri_saw;                              // Triangle and saw ramp
		double osc_tri_pre_gain  = 1.4 - 0.8*my_fabs(osc_duty_tri - 0.5);                  // gain of main elements
		double osc_tri_scaled    = osc_tri_pre_gain*osc_tri_main;                          // scale pre capacitor
		double osc_tri_post_gain = 1.0 - 0.4*(1 - osc_duty_tri);                           // gain after smoothing
		// Tri through Saw Output
		oscillator_tri_thru_mid = osc_tri_post_gain*osc_tri_scaled;
	}

	double oscillator_mid_thru_pwm = 0.0;
	if (osc1_wave > (middle - crossfade_delta)) {
		// Oscillator Waveform: Right Half of Wave Knob
		double osc_duty_pwm = my_fmax(0.0, my_fmin(1.0, (1.0 - wave_shape_skewed)*2.0)); // saw-pwm duty
		double dd1 = osc_duty_pwm*properties->system_sample_rate/osc1FreqFiltered;
		double osc_shared_pwm = -1.0*(osc_duty_pwm - 0.5) + 0.5*osc_shared_saw - 0.5*osc1Buffer->delayed(dd1);
    
		double osc_pwm_saw         = 0.3*osc_duty_pwm*osc_duty_pwm*osc_shared_saw;           // ramp slope increases as waveform transitions from pwm to saw
		double osc_pwm_pulse_gain  = 0.39 - my_fmax(0, osc_duty_pwm - 0.78);				 // PWM gain
		double osc_pwm_pulse       = osc_pwm_pulse_gain*(osc_shared_pwm + 0.4);              // PWM pulse
		double osc_pwm_main        = osc_pwm_saw + osc_pwm_pulse;                            // Saw ramp and PWM
		double osc_pwm_pre_gain    = 3.3*(1.0 - 0.3*osc_duty_pwm);                           // gain of main elements
		double osc_pwm_scaled      = osc_pwm_pre_gain*osc_pwm_main;                          // scale pre capacitor     
		double osc_pwm_post_gain   = 0.75 + 0.36*osc_duty_pwm;
		double osc_pwm_bias		   = 1.1*osc_duty_pwm - 1.1;
		// Saw through PWM Output
		oscillator_mid_thru_pwm = osc_pwm_post_gain*osc_pwm_scaled + 0.6*osc_pwm_pulse + osc_pwm_bias;
	}
	
	double mix;
	if (osc1_wave > middle) {
		mix = oscillator_mid_thru_pwm;
	}
	else {
		mix = oscillator_tri_thru_mid;
	}
	if (osc1_wave > (middle - crossfade_delta) && osc1_wave < (middle + crossfade_delta)) {
		double cross_fader = (osc1_wave - (middle - crossfade_delta))/(2*crossfade_delta);
		mix = (1-cross_fader)*oscillator_tri_thru_mid + cross_fader*oscillator_mid_thru_pwm;
	}
	osc1Output = mix;
	osc1Ticked  = true;
	return osc1Output;
}

inline double dsp_t::osc2_tick(void) {
	if (vol_env_opt < kJBox_SilentThreshold) {
		// optimization
		return 0.0;
	}
	if (osc2Ticked) {
		return osc2Output;
	}
	if (osc2Freq > 15000) {
		//WriteDebug("OSC 2 Frequency Clip High: %f\n", osc2Freq);
		osc2Freq = 15000;
	}
	else if (osc2Freq < 8) {
		//WriteDebug("OSC 2 Frequency Low High: %f\n", osc2Freq);
		osc2Freq = 8;
	}
	else if (osc2Freq != osc2Freq) {
		//WriteDebug("OSC 2 Frequency Error: %f\n", osc2Freq);
		osc2Freq = 8;
	}
	double crossfade_delta = 0.02;
	// Common Elements
	double osc2_wave_filtered = properties->osc2_wave_filtered;
	if (properties->mw_destination == MW_DESTINATION_WAVE) {
		osc2_wave_filtered += mw_bus_tick();
		if (osc2_wave_filtered > 1.0) {
			osc2_wave_filtered = 1.0;
		}
		else if (osc2_wave_filtered < 0.0) {
			osc2_wave_filtered = 0.0;
		}
	}
	if (properties->on_destination == ON_DESTINATION_WAVE) {
		osc2_wave_filtered += on_bus_tick();
		if (osc2_wave_filtered > 1.0) {
			osc2_wave_filtered = 1.0;
		}
		else if (osc2_wave_filtered < 0.0) {
			osc2_wave_filtered = 0.0;
		}
	}
	double osc2FreqFiltered = osc2FreqPole->tick(properties->system_sample_rate, osc2Freq, 0.9);
	if (properties->osc2_octave > 2) {
		osc2_wave_filtered = osc2WavePole->tick(properties->system_sample_rate, osc2_wave_filtered, 0.999);
	}
	double osc2_wave = 0.95*osc2_wave_filtered;
	double wave_shape_skewed;
	double middle = 1.0/3.0;
	if (osc2_wave > middle) {
		wave_shape_skewed = (0.5/(1.0 - middle))*(osc2_wave - middle) + 0.5;
	}
	else {
		wave_shape_skewed = (0.5/middle)*osc2_wave;
	}
	double osc_shared_saw;
	if (properties->one_two_sync && osc1Saw->sync) {
		while (!osc2Saw->sync) {
			osc_shared_saw = osc2Saw->tick(properties->system_sample_rate, octaveN[properties->osc2_octave], osc2FreqFiltered);
			osc2Buffer->pushSample(osc_shared_saw);
			osc2Buffer->popSample();
		}
	}
	osc_shared_saw = osc2Saw->tick(properties->system_sample_rate, octaveN[properties->osc2_octave], osc2FreqFiltered);
	osc2Buffer->pushSample(osc_shared_saw);
	osc2Buffer->popSample();

	double oscillator_tri_thru_mid = 0.0;
	if (osc2_wave < (middle + crossfade_delta)) {
		// Oscillator Waveform: Left Half of Wave Knob
		double osc_duty_tri = my_fmax(0.0, my_fmin(1.0, 1.0 - 2.0*wave_shape_skewed)); // tri-saw duty
		double dd2 = 0.5*osc_duty_tri*properties->system_sample_rate/osc2FreqFiltered;
		double osc_shared_pwm_half_duty = -1.0*(0.5*osc_duty_tri - 0.5) + 0.5*osc_shared_saw - 0.5*osc2Buffer->delayed(dd2);
		double osc_shared_tri = 0.05*osc2FreqFiltered*osc2TriPole->tick(properties->system_sample_rate, osc_shared_pwm_half_duty, 0.995) - 0.025*osc2FreqFiltered*(1-osc_duty_tri);

		double osc_tri_tri       = 0.62*osc_duty_tri*osc_shared_tri;                       // Traingle wave at half duty cycle
		double osc_tri_saw       = 1.2*(1.0 - osc_duty_tri)*osc_shared_saw;                // ramp slope increases as waveform transitions from triangle to saw
		double osc_tri_main      = osc_tri_tri + osc_tri_saw;                              // Triangle and saw ramp
		double osc_tri_pre_gain  = 1.4 - 0.8*my_fabs(osc_duty_tri - 0.5);                  // gain of main elements
		double osc_tri_scaled    = osc_tri_pre_gain*osc_tri_main;                          // scale pre capacitor
		double osc_tri_post_gain = 1.0 - 0.4*(1 - osc_duty_tri);                           // gain after smoothing
		// Tri through Saw Output
		oscillator_tri_thru_mid = osc_tri_post_gain*osc_tri_scaled;
	}

	double oscillator_mid_thru_pwm = 0.0;
	if (osc2_wave > (middle - crossfade_delta)) {
		// Oscillator Waveform: Right Half of Wave Knob
		double osc_duty_pwm = my_fmax(0.0, my_fmin(1.0, (1.0 - wave_shape_skewed)*2.0)); // saw-pwm duty
		double dd1 = osc_duty_pwm*properties->system_sample_rate/osc2FreqFiltered;
		double osc_shared_pwm = -1.0*(osc_duty_pwm - 0.5) + 0.5*osc_shared_saw - 0.5*osc2Buffer->delayed(dd1);

		double osc_pwm_saw         = 0.3*osc_duty_pwm*osc_duty_pwm*osc_shared_saw;           // ramp slope increases as waveform transitions from pwm to saw
		double osc_pwm_pulse_gain  = 0.39 - my_fmax(0, osc_duty_pwm - 0.78);			     // PWM gain
		double osc_pwm_pulse       = osc_pwm_pulse_gain*(osc_shared_pwm + 0.4);              // PWM pulse
		double osc_pwm_main        = osc_pwm_saw + osc_pwm_pulse;                            // Saw ramp and PWM
		double osc_pwm_pre_gain    = 3.3*(1.0 - 0.3*osc_duty_pwm);                           // gain of main elements
		double osc_pwm_scaled      = osc_pwm_pre_gain*osc_pwm_main;                          // scale pre capacitor     
		double osc_pwm_post_gain   = 0.75 + 0.36*osc_duty_pwm;
		double osc_pwm_bias		   = 1.1*osc_duty_pwm - 1.1;
		// Saw through PWM Output
		oscillator_mid_thru_pwm = osc_pwm_post_gain*osc_pwm_scaled + 0.6*osc_pwm_pulse + osc_pwm_bias;
	}

	double mix;
	if (osc2_wave > middle) {
		mix = oscillator_mid_thru_pwm;
	}
	else {
		mix = oscillator_tri_thru_mid;
	}
	if (osc2_wave > (middle - crossfade_delta) && osc2_wave < (middle + crossfade_delta)) {
		double cross_fader = (osc2_wave - (middle - crossfade_delta))/(2*crossfade_delta);
		mix = (1-cross_fader)*oscillator_tri_thru_mid + cross_fader*oscillator_mid_thru_pwm;
	}
	osc2Output = mix;
	osc2Ticked = true;
	return osc2Output;
}

inline double dsp_t::osc3_tick(void) {
	if (vol_env_opt < kJBox_SilentThreshold && !properties->three_frequency) {
		// optimization
		return 0.0;
	}
	if (osc3Ticked) {
		return osc3Output;
	}
	if (osc3Freq > 15000) {
		//WriteDebug("OSC 3 Frequency Clip High: %f\n", osc3Freq);
		osc3Freq = 15000;
	}
	else if (osc3Freq != osc3Freq) {
		//WriteDebug("OSC 3 Frequency Error: %f\n", osc3Freq);
		osc3Freq = 8;
	}
	double crossfade_delta = 0.02;
	// Common Elements
	double osc3_wave_filtered = properties->osc3_wave_filtered;
	if (properties->mw_destination == MW_DESTINATION_WAVE) {
		osc3_wave_filtered += mw_bus_tick();
		if (osc3_wave_filtered > 1.0) {
			osc3_wave_filtered = 1.0;
		}
		else if (osc3_wave_filtered < 0.0) {
			osc3_wave_filtered = 0.0;
		}
	}
	if (properties->on_destination == ON_DESTINATION_WAVE) {
		osc3_wave_filtered += on_bus_tick();
		if (osc3_wave_filtered > 1.0) {
			osc3_wave_filtered = 1.0;
		}
		else if (osc3_wave_filtered < 0.0) {
			osc3_wave_filtered = 0.0;
		}
	}
	double osc3FreqFiltered = osc3FreqPole->tick(properties->system_sample_rate, osc3Freq, 0.9);
	if (properties->osc3_octave > 2) {
		osc3_wave_filtered = osc3WavePole->tick(properties->system_sample_rate, osc3_wave_filtered, 0.999);
	} 
	double osc3_wave = 0.95*osc3_wave_filtered;
	double wave_shape_skewed;
	double middle = 1.0/3.0;
	if (osc3_wave > middle) {
		wave_shape_skewed = (0.5/(1.0 - middle))*(osc3_wave - middle) + 0.5;
	}
	else {
		wave_shape_skewed = (0.5/middle)*osc3_wave;
	}
	double osc_shared_saw;
	if (properties->three_frequency) {
		// low frequency
		osc_shared_saw = osc3Saw->tick(properties->system_sample_rate, 1, osc3FreqFiltered);
	}
	else {
		// high frequency
		osc_shared_saw = osc3Saw->tick(properties->system_sample_rate, octaveN[properties->osc3_octave], osc3FreqFiltered);
	}
	osc3Buffer->pushSample(osc_shared_saw);
	osc3Buffer->popSample();

	double oscillator_tri_thru_mid = 0.0;
	if (osc3_wave < (middle + crossfade_delta)) {
		// Oscillator Waveform: Left Half of Wave Knob
		double osc_duty_tri = my_fmax(0.0, my_fmin(1.0, 1.0 - 2.0*wave_shape_skewed)); // tri-saw duty	
		double osc_shared_tri;
		if (properties->three_frequency) {
			// low frequency
			osc_shared_tri = 1.4*sqrt(osc_duty_tri)*osc3Tri->tick(properties->system_sample_rate, (1-osc_duty_tri), osc3FreqFiltered, osc3Saw->sync);
		}
		else {
			// high frequency
			double dd2 = 0.5*osc_duty_tri*properties->system_sample_rate/osc3FreqFiltered;
			double osc_shared_pwm_half_duty = -1.0*(0.5*osc_duty_tri - 0.5) + 0.5*osc_shared_saw - 0.5*osc3Buffer->delayed(dd2);
			osc_shared_tri = 0.05*osc3FreqFiltered*osc3TriPole->tick(properties->system_sample_rate, osc_shared_pwm_half_duty, 0.995) - 0.025*osc3FreqFiltered*(1-osc_duty_tri);
		}

		double osc_tri_tri       = 0.62*osc_duty_tri*osc_shared_tri;                          // Traingle wave at half duty cycle
		double osc_tri_saw       = 1.2*(1.0 - osc_duty_tri)*osc_shared_saw;                   // ramp slope increases as waveform transitions from triangle to saw
		double osc_tri_main      = osc_tri_tri + osc_tri_saw;                                 // Triangle and saw ramp
		double osc_tri_pre_gain  = 1.4 - 0.8*my_fabs(osc_duty_tri - 0.5);                     // gain of main elements
		double osc_tri_scaled    = osc_tri_pre_gain*osc_tri_main;                             // scale pre capacitor
		double osc_tri_post_gain = 1.0 - 0.4*(1 - osc_duty_tri);                              // gain after smoothing
		// Tri through Saw Output
		oscillator_tri_thru_mid = osc_tri_post_gain*osc_tri_scaled;
	}

	double oscillator_mid_thru_pwm = 0.0;
	if (osc3_wave > (middle - crossfade_delta)) {
		// Oscillator Waveform: Right Half of Wave Knob
		double osc_duty_pwm = my_fmax(0.0, my_fmin(1.0, (1.0 - wave_shape_skewed)*2.0)); // saw-pwm duty
		double dd1 = osc_duty_pwm*properties->system_sample_rate/osc3FreqFiltered;
		double osc_shared_pwm;
		if (properties->three_frequency) {
			// low frequency
			osc_shared_pwm = 0.55*osc3Pwm->tick(properties->system_sample_rate, osc_duty_pwm, osc3FreqFiltered, osc3Saw->sync);
		}
		else {
			osc_shared_pwm = -1.0*(osc_duty_pwm - 0.5) + 0.5*osc_shared_saw - 0.5*osc3Buffer->delayed(dd1);
		}

		double osc_pwm_saw         = 0.3*osc_duty_pwm*osc_duty_pwm*osc_shared_saw;              // ramp slope increases as waveform transitions from pwm to saw
		double osc_pwm_pulse_gain  = 0.39 - my_fmax(0, osc_duty_pwm - 0.78);		            // PWM gain
		double osc_pwm_pulse       = osc_pwm_pulse_gain*(osc_shared_pwm + 0.4);                 // PWM pulse
		double osc_pwm_main        = osc_pwm_saw + osc_pwm_pulse;                               // Saw ramp and PWM
		double osc_pwm_pre_gain    = 3.3*(1.0 - 0.3*osc_duty_pwm);                              // gain of main elements
		double osc_pwm_scaled      = osc_pwm_pre_gain*osc_pwm_main;                             // scale pre capacitor     
		double osc_pwm_post_gain   = 0.75 + 0.36*osc_duty_pwm;
		double osc_pwm_bias		   = 1.1*osc_duty_pwm - 1.1;
		// Saw through PWM Output
		oscillator_mid_thru_pwm = osc_pwm_post_gain*osc_pwm_scaled + 0.6*osc_pwm_pulse + osc_pwm_bias;
	}

	double mix;
	if (osc3_wave > middle) {
		mix = oscillator_mid_thru_pwm;
	}
	else {
		mix = oscillator_tri_thru_mid;
	}
	if (osc3_wave > (middle - crossfade_delta) && osc3_wave < (middle + crossfade_delta)) {
		double cross_fader = (osc3_wave - (middle - crossfade_delta))/(2*crossfade_delta);
		mix = (1-cross_fader)*oscillator_tri_thru_mid + cross_fader*oscillator_mid_thru_pwm;
	}
	osc3Output = mix;
	osc3Ticked  = true;
	return osc3Output;
}

inline double dsp_t::noise_tick(void) {
	double noise_osc;
	if (properties->noise_circuit == NOISE_CIRCUIT_CLASSIC) {
		int system_sample_rate = properties->system_sample_rate; 
		noise_osc = classicFilter->tick(system_sample_rate, 0, 1, 1, 2*PI*system_sample_rate/175.0, noise->tick());
		noise_osc = noiseDCBlocker->tick(system_sample_rate, 50, noise_osc);
		noise_osc *= 4.0;
	}
	else if (properties->noise_circuit == NOISE_CIRCUIT_PINK) {
		noise_osc = pinkFilter->tick(noise->tick());
		noise_osc *= 6.0;
	}
	else {
		noise_osc = noise->tick();
	}
	return noise_osc;
}

inline double dsp_t::vol_env_tick(void) {
	if (volEnvTicked) {
		return volEnvOutput;
	}
	double volEnv;
	if (curNote->isOn || properties->gate == GATE_ON || sustaining) {
		if (properties->sustain_with_cv) {
			sustaining = true;
		}
		else {
			sustaining = false;
		}
		double vol_attack_amt = properties->volume_attack_value; // 1 ms to 10 s
		double vol_attack_lambda = (1.0/properties->system_sample_rate)/vol_attack_amt;
		vol_attack_env += vol_attack_lambda*(1-vol_attack_env);

		double vol_sustain_amt = properties->volume_sustain_value/10;
		vol_sustain_amt = 0.95*vol_sustain_amt*vol_sustain_amt*vol_sustain_amt;

		if (vol_attack_env > 0.9) {
			double vol_decay_amt =  properties->volume_decay_value; // 1 ms to 10 s
			double vol_decay_lambda = (1.0/properties->system_sample_rate)/vol_decay_amt;
			vol_decay_env -= vol_decay_lambda*(vol_decay_env-vol_sustain_amt);
		}
		else {
			vol_decay_env = 1.0;
		}
		volEnv = vol_attack_env*vol_decay_env;
		vol_release_env = volEnv;
	}
	else {
		double vol_release_amt = 0.001;
		if (properties->release_on_with_cv) {
			vol_release_amt = properties->volume_release_value; // 1 ms to 10 s
		}
		double vol_release_lambda = (1.0/properties->system_sample_rate)/vol_release_amt;
		vol_release_env -= vol_release_lambda*vol_release_env;
		vol_decay_env = 1.0;
		volEnv = vol_release_env;
		vol_attack_env = vol_release_env;
	}
	volEnvOutput = volEnv;
	volEnvTicked = true;
	return volEnv;
}

inline double dsp_t::filt_env_tick(void) {
	if (filtEnvTicked) {
		return filtEnvOutput;
	}
	double filtEnv;
	if (curNote->isOn || properties->gate == GATE_ON || sustaining) {
		if (properties->sustain_with_cv) {
			sustaining = true;
		}
		else {
			sustaining = false;
		}
		double filt_attack_amt =  properties->filter_attack_value; // 1 ms to 10 s
		double filt_attack_lambda = (1.0/properties->system_sample_rate)/filt_attack_amt;
		filt_attack_env += filt_attack_lambda*(1-filt_attack_env);

		double filt_sustain_amt = properties->filter_sustain_value/10;

		if (filt_attack_env > 0.9) {
			double filt_decay_amt = properties->filter_decay_value; // 1 ms to 10 s
			double filt_decay_lambda = (1.0/properties->system_sample_rate)/filt_decay_amt;
			filt_decay_env -= filt_decay_lambda*(filt_decay_env-filt_sustain_amt);
		}
		else {
			filt_decay_env = 1.0;
		}
		filtEnv = filt_attack_env*filt_decay_env;
		filt_release_env = filtEnv;
	}
	else {
		double filt_release_amt = 0.001;
		if (properties->release_on_with_cv) {
			filt_release_amt =  properties->filter_release_value; // 1 ms to 10 s
		}
		double filt_release_lambda = (1.0/properties->system_sample_rate)/filt_release_amt;
		filt_release_env -= filt_release_lambda*filt_release_env;
		filt_decay_env = 1.0;
		filtEnv = filt_release_env;
		filt_attack_env = filt_release_env;
	}
	filtEnvOutput = filtEnv;
	filtEnvTicked = true;
	return filtEnv;
}

inline double dsp_t::mixer_tick(void) {
	double mix = 0.0;
	if (properties->external_on) {
		double external_mix_filtered = properties->external_mix_filtered;
		if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_EXT_AMT) {
			external_mix_filtered += mw_bus_tick();
			if (external_mix_filtered > 1.0) {
				external_mix_filtered = 1.0;
			}
			else if (external_mix_filtered < 0.0) {
				external_mix_filtered = 0.0;
			}
		}
		if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_EXT_AMT) {
			external_mix_filtered += on_bus_tick();
			if (external_mix_filtered > 1.0) {
				external_mix_filtered = 1.0;
			}
			else if (external_mix_filtered < 0.0) {
				external_mix_filtered = 0.0;
			}
		}
		mix += 8.0*external_mix_filtered*external_mix_filtered*external_mix_filtered*external_sample;
	}
	if (properties->osc1_on) {
		if (properties->three_one_fm) {
			osc3_tick();
		}
		double osc1_mix_filtered = properties->osc1_mix_filtered;
		if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_OSC_1_AMT) {
			osc1_mix_filtered += mw_bus_tick();
			if (osc1_mix_filtered > 1.0) {
				osc1_mix_filtered = 1.0;
			}
			else if (osc1_mix_filtered < 0.0) {
				osc1_mix_filtered = 0.0;
			}
		}
		if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_OSC_1_AMT) {
			osc1_mix_filtered += on_bus_tick();
			if (osc1_mix_filtered > 1.0) {
				osc1_mix_filtered = 1.0;
			}
			else if (osc1_mix_filtered < 0.0) {
				osc1_mix_filtered = 0.0;
			}
		}
		mix += 0.7*osc1_mix_filtered*osc1_mix_filtered*osc1_mix_filtered*osc1_tick();
	}
	if (properties->osc2_on) {
		if (properties->one_two_sync) {
			osc1_tick();
		}
		double osc2_mix_filtered = properties->osc2_mix_filtered;
		if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_OSC_2_AMT) {
			osc2_mix_filtered += mw_bus_tick();
			if (osc2_mix_filtered > 1.0) {
				osc2_mix_filtered = 1.0;
			}
			else if (osc2_mix_filtered < 0.0) {
				osc2_mix_filtered = 0.0;
			}
		}
		if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_OSC_2_AMT) {
			osc2_mix_filtered += on_bus_tick();
			if (osc2_mix_filtered > 1.0) {
				osc2_mix_filtered = 1.0;
			}
			else if (osc2_mix_filtered < 0.0) {
				osc2_mix_filtered = 0.0;
			}
		}
		mix += 0.7*osc2_mix_filtered*osc2_mix_filtered*osc2_mix_filtered*osc2_tick();
	}
	if (properties->osc3_on) {
		double osc3_mix_filtered = properties->osc3_mix_filtered;
		if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_OSC_3_AMT) {
			osc3_mix_filtered += mw_bus_tick();
			if (osc3_mix_filtered > 1.0) {
				osc3_mix_filtered = 1.0;
			}
			else if (osc3_mix_filtered < 0.0) {
				osc3_mix_filtered = 0.0;
			}
		}
		if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_OSC_3_AMT) {
			osc3_mix_filtered += on_bus_tick();
			if (osc3_mix_filtered > 1.0) {
				osc3_mix_filtered = 1.0;
			}
			else if (osc3_mix_filtered < 0.0) {
				osc3_mix_filtered = 0.0;
			}
		}
		mix += 0.7*osc3_mix_filtered*osc3_mix_filtered*osc3_mix_filtered*osc3_tick();
	}
	if (properties->noise_on) {
		double noise_mix_filtered = properties->noise_mix_filtered;
		if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_NOISE_AMT) {
			noise_mix_filtered += mw_bus_tick();
			if (noise_mix_filtered > 1.0) {
				noise_mix_filtered = 1.0;
			}
			else if (noise_mix_filtered < 0.0) {
				noise_mix_filtered = 0.0;
			}
		}
		if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_NOISE_AMT) {
			noise_mix_filtered += on_bus_tick();
			if (noise_mix_filtered > 1.0) {
				noise_mix_filtered = 1.0;
			}
			else if (noise_mix_filtered < 0.0) {
				noise_mix_filtered = 0.0;
			}
		}
		mix += 0.6*noise_mix_filtered*noise_mix_filtered*noise_mix_filtered*noise_tick();
	}
	if (mix != mix) {
		//WriteDebug("Mixer Error: %f\n", mix);
		return 0.0;
	}
	else if (mix > 5.0) {
		//WriteDebug("Mixer Clip High: %f\n", mix);
		mix = 5.0;
	}
	else if (mix < -5.0) {
		//WriteDebug("Mixer Clip Low: %f\n", mix);
		mix = -5.0;
	}
	return mix;
}

inline void dsp_t::update_freqs(void) {
	double glide = 0.1;
    if (properties->glide_on) {
        glide = 0.1*exp(-0.65*properties->glide_rate_value);
    }
	double diff = my_fabs(curNote->midiNum - midiNumGlide);
	double incr;
	if (diff < glide) {
		incr = diff;
	}
	else {
		incr = glide;
	}
	if (midiNumGlide < curNote->midiNum) {
		midiNumGlide += incr;
	}
	else {
		midiNumGlide -= incr;
	}
	// Stretch
	double stretchDiff = (midiNumGlide - 72);
	double osc1Note = 72 + stretchDiff*properties->osc1_stretch_value;
	double osc2Note = 72 + stretchDiff*properties->osc2_stretch_value;
	double osc3Note = 72 + stretchDiff*properties->osc3_stretch_value;
	if (properties->three_kb_control) {
		// not controlled
		osc3Note = 61;
	}
	// Octave
	osc1Note += 12*(properties->osc1_octave - 3);
	osc2Note += 12*(properties->osc2_octave - 3);
	osc3Note += 12*(properties->osc3_octave - 3);
	// Fine Tune
	osc1Note += properties->fine_tune_value;
	osc2Note += properties->fine_tune_value;
	osc3Note += properties->fine_tune_value;
	// Pitch Bend
	osc1Note += 2*(properties->pitch_bend_filtered - 0.5)*(properties->pitch_range + 1);
	osc2Note += 2*(properties->pitch_bend_filtered - 0.5)*(properties->pitch_range + 1);
	osc3Note += 2*(properties->pitch_bend_filtered - 0.5)*(properties->pitch_range + 1);
	// Frequency Switch
	if (properties->three_frequency) {
		osc3Note -= 72;
	}
	// Frequency Knob
	if (properties->osc2_freq_sensitivity) {
		if (properties->one_two_sync) {
			osc2Note += 4.3*(properties->osc2_freq_sensitive_value + 4.6);
		}
		else {
			osc2Note += properties->osc2_freq_sensitive_value;
		}
	}
	else {
		if (properties->one_two_sync) {
			osc2Note += 4.3*(properties->osc2_freq_normal_value + 4.6);
		}
		else {
			osc2Note += properties->osc2_freq_normal_value;
		}
	}
	if (properties->osc3_freq_sensitivity) {
		if (properties->three_kb_control) {
			// not controlled
			osc3Note += 4.0*properties->osc3_freq_sensitive_value;
		}
		else {
			osc3Note += properties->osc3_freq_sensitive_value;
		}
	}
	else {
		if (properties->three_kb_control) {
			// not controlled
			osc3Note += 4.0*properties->osc3_freq_normal_value;
		}
		else {
			osc3Note += properties->osc3_freq_normal_value;
		}
	}
	// Mod Wheel Bus Destination
	if (properties->mw_destination == MW_DESTINATION_PITCH) {
		double mw_bus = mwPitchPole->tick(properties->system_sample_rate, mw_bus_tick(), 0.99);
		osc1Note += 36*mw_bus;
		osc2Note += 36*mw_bus;
		osc3Note += 36*mw_bus;
	}
	else if (properties->mw_destination == MW_DESTINATION_OSC_2) {
		double mw_bus = mwPitchPole->tick(properties->system_sample_rate, mw_bus_tick(), 0.99);
		osc2Note += 36*mw_bus;
	}
	else if (properties->mw_destination == MW_DESTINATION_OSC_3) {
		double mw_bus = mwPitchPole->tick(properties->system_sample_rate, mw_bus_tick(), 0.99);
		osc3Note += 36*mw_bus;
	}
	// On Bus Destination
	if (properties->on_destination == ON_DESTINATION_PITCH) {
		double on_bus = onPitchPole->tick(properties->system_sample_rate, on_bus_tick(), 0.99);
		osc1Note += 36*on_bus;
		osc2Note += 36*on_bus;
		osc3Note += 36*on_bus;
	}
	else if (properties->on_destination == ON_DESTINATION_OSC_2) {
		double on_bus = onPitchPole->tick(properties->system_sample_rate, on_bus_tick(), 0.99);
		osc2Note += 36*on_bus;
	}
	else if (properties->on_destination == ON_DESTINATION_OSC_3) {
		double on_bus = onPitchPole->tick(properties->system_sample_rate, on_bus_tick(), 0.99);
		osc3Note += 36*on_bus;
	}
	if (vol_env_opt < kJBox_SilentThreshold) {
		return;
	}
	// Random Walk
	osc1Note += 0.002*(properties->drift_amount_value/127.0)*osc1Random->tick(properties->system_sample_rate, 2.0);
	osc2Note += 0.002*(properties->drift_amount_value/127.0)*osc2Random->tick(properties->system_sample_rate, 2.1);
	osc3Note += 0.002*(properties->drift_amount_value/127.0)*osc3Random->tick(properties->system_sample_rate, 1.9);
	osc1Freq = midi_to_freq(osc1Note);
	osc2Freq = midi_to_freq(osc2Note);
	osc3Freq = midi_to_freq(osc3Note);
}

inline void dsp_t::lfo_sync(void) {
	lfo = 0.5;
}

inline void dsp_t::lfo_tick(void) {
	lfoFreq = properties->lfo_rate_normal_value;
	if (properties->lfo_sync == LFO_SYNC_SYNC) {
		lfoFreq = properties->tempo/60/4;
		switch (properties->lfo_rate_synced) {
			case LFO_RATE_SYNCED_16_4 : 
				lfoFreq /= 16.0/4;
				break;
			case LFO_RATE_SYNCED_12_4 :
				lfoFreq /= 12.0/4;
				break;
			case LFO_RATE_SYNCED_8_4 :
				lfoFreq /= 8.0/4;
				break;
			case LFO_RATE_SYNCED_7_4 :
				lfoFreq /= 7.0/4;
				break;
			case LFO_RATE_SYNCED_3_2 :
				lfoFreq /= 3.0/2;
				break;
			case LFO_RATE_SYNCED_5_4 :
				lfoFreq /= 5.0/4;
				break;
			case LFO_RATE_SYNCED_4_4 :
				lfoFreq /= 4.0/4;
				break;
			case LFO_RATE_SYNCED_3_4 :
				lfoFreq /= 3.0/4;
				break;
			case LFO_RATE_SYNCED_1_2 :
				lfoFreq /= 1.0/2;
				break;
			case LFO_RATE_SYNCED_3_8 :
				lfoFreq /= 3.0/8;
				break;
			case LFO_RATE_SYNCED_1_4 :
				lfoFreq /= 1.0/4;
				break;
			case LFO_RATE_SYNCED_3_16 :
				lfoFreq /= 3.0/16;	
				break;
			case LFO_RATE_SYNCED_1_8T :
				lfoFreq /= 1.0/6;	
				break;
			case LFO_RATE_SYNCED_1_8 :
				lfoFreq /= 1.0/8;	
				break;
			case LFO_RATE_SYNCED_1_16T :
				lfoFreq /= 1.0/12;	
				break;
			case LFO_RATE_SYNCED_1_16 :
				lfoFreq /= 1.0/16;	
				break;
			case LFO_RATE_SYNCED_1_32T :
				lfoFreq /= 1.0/24;	
				break;
			case LFO_RATE_SYNCED_1_32 :
				lfoFreq /= 1.0/32;	
				break;
			case LFO_RATE_SYNCED_1_64 :
				lfoFreq /= 1.0/64;	
				break;
			case LFO_RATE_SYNCED_1_128 :
				lfoFreq /= 1.0/128;	
				break;
		}
	}
	if (properties->mw_destination == MW_DESTINATION_PGM && properties->mw_pgm_dest == MW_PGM_DEST_LFO_RATE) {
		double mw_bus = mw_bus_tick();
		if (mw_bus > 0) {
			lfoFreq += 4.0*lfoFreq*my_fmin(mw_bus, 1);;
		}
		else {
			lfoFreq += (1.0 - 1.0/4.0)*lfoFreq*my_fmax(mw_bus, -1);
		}
	}
	if (properties->on_destination == ON_DESTINATION_PGM && properties->on_pgm_dest == ON_PGM_DEST_LFO_RATE) {
		double on_bus = on_bus_tick();
		if (on_bus > 0) {
			lfoFreq += 4.0*lfoFreq*my_fmin(on_bus, 1);
		}
		else {
			lfoFreq += (1.0 - 1.0/4.0)*lfoFreq*my_fmax(on_bus, -1);
		}
	}
	lfo += lfoFreq/properties->system_sample_rate;

	if (properties->cv_in_lfo_s_h_trig_connected) {
		if (properties->cv_in_lfo_s_h_trig_value < 0.4) {
			s_h_trig = 0;
		}
		else if (properties->cv_in_lfo_s_h_trig_value > 0.6) {
			if (s_h_trig < 2) {
				s_h_trig++;
			}
		}
		if (s_h_trig == 1) {
			if (properties->cv_in_lfo_s_h_src_connected) {
				lfo_s_h = properties->cv_in_lfo_s_h_src_value;
			}
			else {
				lfo_s_h = noise->tick();
			}
		}
	}
	else if (lfo > 1.0) {
		if (properties->cv_in_lfo_s_h_src_connected) {
			lfo_s_h = properties->cv_in_lfo_s_h_src_value;
		}
		else {
			lfo_s_h = noise->tick();
		}
	}
	lfo_s_h_filt = lfoSHPole->tick(properties->system_sample_rate, lfo_s_h, 0.99999);

	if (lfo > 1.0) {
		lfo -= 1.0;
	}

	// lfo outputs
	double saw1 = 2.0*lfo - 1.0;
	lfo_square = 1.25*(saw1 < 0) - 0.025;
	lfo_tri = 2.0*my_fabs(saw1) - 1.0;
	// flash led
	int led = (int)(10*(lfo_tri + 1.0)/2.0 + 0.99);
	if (led > 10) {
		led = 10;
	}
	if (lfoFreq < 11.0) {
		outputs->rate_led = led; // 0 looks bad
	}
	else {
		if (properties->lfo_sync == LFO_SYNC_SYNC) {
			outputs->rate_led = (int)(1.5*properties->lfo_rate_synced - 18.5 - 0.01);
		}
		else {
			outputs->rate_led = (int)(20*properties->lfo_rate_normal_filtered - 10 + 0.99);
		}
	}
}

inline double dsp_t::mw_bus_tick(void) {
	if (mwBusTicked) {
		return mwBusOutput;
	}
	// block recursion
	mwBusTicked = true;
	// source
	double source = 0.0;
	switch (properties->mw_source) {
		case MW_SOURCE_TRIANGLE :
			source = lfo_tri;
			break;
		case MW_SOURCE_SQUARE :
			source = my_fmax(0.0, lfo_square);
			break;
		case MW_SOURCE_OSC_3 :
			source = -osc3_tick();
			break;
		case MW_SOURCE_S_H : 
			source = lfo_s_h;
			break;
		case MW_SOURCE_MOD_1 :
			if (properties->cv_in_mod1_connected) {
				source = properties->cv_in_mod1_value;
			}
			else {
				source = 0.0;
			}
			break;
		case MW_SOURCE_PGM :
			switch (properties->mw_pgm_source) {
				case MW_PGM_SOURCE_OFF :
					source = 0.0;
					break;
				case MW_PGM_SOURCE_CONSTANT :
					source = 1.535;
					break;
				case MW_PGM_SOURCE_MINUSCONSTANT :
					source = -1.535;
					break;
				case MW_PGM_SOURCE_NOISE :
					source = mwNoisePole->tick(properties->system_sample_rate, 4.0*noise->tick(), 0.99);
					break;
				case MW_PGM_SOURCE_FILT_ENV :
					source = filt_env_tick();
					break;
				case MW_PGM_SOURCE_MINUSFILT_ENV :
					source = -filt_env_tick();
					break;
				case MW_PGM_SOURCE_S_MINUS_FILT_ENV :
					source = properties->filter_sustain_filtered - filt_env_tick();
					break;
				case MW_PGM_SOURCE_FILT_ENV_MINUS_S :
					source = filt_env_tick() - properties->filter_sustain_filtered;
					break;
				case MW_PGM_SOURCE_VOL_ENV :
					source = vol_env_tick();
					break;
				case MW_PGM_SOURCE_MINUSVOL_ENV :
					source = -vol_env_tick();
					break;
				case MW_PGM_SOURCE_S_MINUS_VOL_ENV :
					source = properties->volume_sustain_filtered - vol_env_tick();
					break;
				case MW_PGM_SOURCE_VOL_ENV_MINUS_S :
					source = vol_env_tick() - properties->volume_sustain_filtered;
					break;
				case MW_PGM_SOURCE_S_H_FILT :
					source = lfo_s_h_filt;
					break;
				case MW_PGM_SOURCE_OSC_1 :
					source = -osc1_tick();
					break;
				case MW_PGM_SOURCE_OSC_2 :
					source = -osc2_tick();
					break;
			}
			break;
	}
	// shaping
	double shaping = 0.0;
	switch (properties->mw_shaping) {
		case MW_SHAPING_FILT_ENV :
			shaping = 0.2 + 3.7*filt_env_tick();
			break;
		case MW_SHAPING_VELOCITY :
			shaping = curNote->velocity/127.0;
			break;
		case MW_SHAPING_PRESSURE :
			shaping = properties->pressure_with_cv;
			break;
		case MW_SHAPING_PGM :
			switch (properties->mw_pgm_shaping) {
				case MW_PGM_SHAPING_OFF :
					shaping = 0.0;
					break;
				case MW_PGM_SHAPING_CONSTANT :
					shaping = 1.0;
					break;
				case MW_PGM_SHAPING_PW :
					shaping = 2*(properties->pitch_bend_filtered - 0.5);
					break;
				case MW_PGM_SHAPING_MW :
					shaping = properties->mod_wheel_filtered;
					break;
				case MW_PGM_SHAPING_NOTE :
					shaping = curNote->midiNum/127.0;
					break;
				case MW_PGM_SHAPING_MOD_1 :
					if (properties->cv_in_mod1_connected) {
						shaping = properties->cv_in_mod1_value;
					}
					else {
						shaping = 0.0;
					}
					break;
				case MW_PGM_SHAPING_MOD_2 :
					if (properties->cv_in_mod2_connected) {
						shaping = properties->cv_in_mod2_value;
					}
					else {
						shaping = 0.0;
					}
					break;
				case MW_PGM_SHAPING_LFO_RATE :
					if (properties->lfo_sync == LFO_SYNC_SYNC) {
						shaping = properties->lfo_rate_synced/(double)LFO_RATE_SYNCED_1_128;
					}
					else {
						shaping = properties->lfo_rate_normal_filtered;
					}
					break;
				case MW_PGM_SHAPING_GLIDE :
					shaping = properties->glide_rate;
					break;
				case MW_PGM_SHAPING_MW_AMT :
					shaping = properties->mw_amount_filtered;
					break;
				case MW_PGM_SHAPING_ON_AMT :
					shaping = properties->on_amount_filtered;
					break;
				case MW_PGM_SHAPING_ON_BUS :
					shaping = on_bus_tick();
					break;
				case MW_PGM_SHAPING_1_OCTAVE :
					shaping = properties->osc1_octave/(double)OSC1_OCTAVE_1;
					break;
				case MW_PGM_SHAPING_1_WAVE :
					shaping = properties->osc1_wave_filtered;
					break;
				case MW_PGM_SHAPING_2_FREQ :
					if (properties->osc2_freq_sensitivity) {
						shaping = 2*(properties->osc2_freq_sensitive_filtered- 0.5);
					}
					else {
						shaping = 2*(properties->osc2_freq_normal_filtered- 0.5);
					}
					break;
				case MW_PGM_SHAPING_2_OCTAVE :
					shaping = properties->osc2_octave/(double)OSC2_OCTAVE_1;
					break;
				case MW_PGM_SHAPING_2_WAVE :
					shaping = properties->osc2_wave_filtered;
					break;
				case MW_PGM_SHAPING_3_FREQ :
					if (properties->osc3_freq_sensitivity) {
						shaping = 2*(properties->osc3_freq_sensitive_filtered- 0.5);
					}
					else {
						shaping = 2*(properties->osc3_freq_normal_filtered- 0.5);
					}
					break;
				case MW_PGM_SHAPING_3_OCTAVE :
					shaping = properties->osc3_octave/(double)OSC3_OCTAVE_1;
					break;
				case MW_PGM_SHAPING_3_WAVE :
					shaping = properties->osc3_wave_filtered;
					break;
				case MW_PGM_SHAPING_EXT_AMT :
					shaping = properties->external_mix_filtered;
					break;
				case MW_PGM_SHAPING_OSC_1_AMT :
					shaping = properties->osc1_mix_filtered;
					break;
				case MW_PGM_SHAPING_OSC_2_AMT :
					shaping = properties->osc2_mix_filtered;
					break;
				case MW_PGM_SHAPING_OSC_3_AMT :
					shaping = properties->osc3_mix_filtered;
					break;
				case MW_PGM_SHAPING_NOISE_AMT :
					shaping = properties->noise_mix_filtered;
					break;
				case MW_PGM_SHAPING_CUTOFF :
					shaping = properties->cutoff_filtered;
					break;
				case MW_PGM_SHAPING_SPACING :
					shaping = properties->spacing_filtered;
					break;
				case MW_PGM_SHAPING_RESONANCE :
					shaping = properties->resonance_filtered;
					break;
				case MW_PGM_SHAPING_KB_AMT :
					shaping = properties->kb_cont_amount_filtered;
					break;
				case MW_PGM_SHAPING_FILT_ATT :
					shaping = properties->filter_attack_filtered;
					break;
				case MW_PGM_SHAPING_FILT_DEC :
					shaping = properties->filter_decay_filtered;
					break;
				case MW_PGM_SHAPING_FILT_SUS :
					shaping = properties->filter_sustain_filtered;
					break;
				case MW_PGM_SHAPING_FILT_REL :
					shaping = properties->filter_release_filtered;
					break;
				case MW_PGM_SHAPING_VOL_ATT :
					shaping = properties->volume_attack_filtered;
					break;
				case MW_PGM_SHAPING_VOL_DEC :
					shaping = properties->volume_decay_filtered;
					break;
				case MW_PGM_SHAPING_VOL_SUS :
					shaping = properties->volume_sustain_filtered;
					break;
				case MW_PGM_SHAPING_VOL_REL :
					shaping = properties->volume_release_filtered;
					break;
				case MW_PGM_SHAPING_MASTER_VOL :
					shaping = properties->master_volume_filtered;
					break;
			}
	}
	double output = 0.565*source*(1 + 0.89*shaping);
	output *= properties->mw_amount_filtered;
	output *= properties->mod_wheel_filtered;
	mwBusOutput = my_fmin(1.3, output);
	return mwBusOutput;
}

inline double dsp_t::on_bus_tick(void) {
	if (onBusTicked) {
		return onBusOutput;
	}
	// block recursion
	onBusTicked = true;
	// source
	double source = 0.0;
	switch (properties->on_source) {
		case ON_SOURCE_TRIANGLE :
			source = lfo_tri;
			break;
		case ON_SOURCE_SQUARE :
			source = my_fmax(0.0, lfo_square);
			break;
		case ON_SOURCE_OSC_3 :
			source = -osc3_tick();
			break;
		case ON_SOURCE_S_H : 
			source = lfo_s_h;
			break;
		case ON_SOURCE_MOD_2 :
			if (properties->cv_in_mod2_connected) {
				source = properties->cv_in_mod2_value;
			}
			else {
				source = 0.0;
			}
			break;
		case ON_SOURCE_PGM :
			switch (properties->on_pgm_source) {
				case ON_PGM_SOURCE_OFF :
					source = 0.0;
					break;
				case ON_PGM_SOURCE_CONSTANT :
					source = 1.535;
					break;
				case ON_PGM_SOURCE_MINUSCONSTANT :
					source = -1.535;
					break;
				case ON_PGM_SOURCE_NOISE :
					source = onNoisePole->tick(properties->system_sample_rate, 4.0*noise->tick(), 0.99);
					break;
				case ON_PGM_SOURCE_FILT_ENV :
					source = filt_env_tick();
					break;
				case ON_PGM_SOURCE_MINUSFILT_ENV :
					source = -filt_env_tick();
					break;
				case ON_PGM_SOURCE_S_MINUS_FILT_ENV :
					source = properties->filter_sustain_filtered - filt_env_tick();
					break;
				case ON_PGM_SOURCE_FILT_ENV_MINUS_S :
					source = filt_env_tick() - properties->filter_sustain_filtered;
					break;
				case ON_PGM_SOURCE_VOL_ENV :
					source = vol_env_tick();
					break;
				case ON_PGM_SOURCE_MINUSVOL_ENV :
					source = -vol_env_tick();
					break;
				case ON_PGM_SOURCE_S_MINUS_VOL_ENV :
					source = properties->volume_sustain_filtered - vol_env_tick();
					break;
				case ON_PGM_SOURCE_VOL_ENV_MINUS_S :
					source = vol_env_tick() - properties->volume_sustain_filtered;
					break;
				case ON_PGM_SOURCE_S_H_FILT :
					source = lfo_s_h_filt;
					break;
				case ON_PGM_SOURCE_OSC_1 :
					source = -osc1_tick();
					break;
				case ON_PGM_SOURCE_OSC_2 :
					source = -osc2_tick();
					break;
			}
			break;
	}
	// shaping
	double shaping = 0.0;
	switch (properties->on_shaping) {
		case ON_SHAPING_FILT_ENV :
			shaping = 0.2 + 3.7*filt_env_tick();
			break;
		case ON_SHAPING_VELOCITY :
			shaping = curNote->velocity/127.0;
			break;
		case ON_SHAPING_PRESSURE :
			shaping = properties->pressure_with_cv;
			break;
		case ON_SHAPING_PGM :
			switch (properties->on_pgm_shaping) {
				case ON_PGM_SHAPING_OFF :
					shaping = 0.0;
					break;
				case ON_PGM_SHAPING_CONSTANT :
					shaping = 1.0;
					break;
				case ON_PGM_SHAPING_PW :
					shaping = 2*(properties->pitch_bend_filtered - 0.5);
					break;
				case ON_PGM_SHAPING_MW :
					shaping = properties->mod_wheel_filtered;
					break;
				case ON_PGM_SHAPING_NOTE :
					shaping = curNote->midiNum/127.0;
					break;
				case ON_PGM_SHAPING_MOD_1 :
					if (properties->cv_in_mod1_connected) {
						shaping = properties->cv_in_mod1_value;
					}
					else {
						shaping = 0.0;
					}
					break;
				case ON_PGM_SHAPING_MOD_2 :
					if (properties->cv_in_mod2_connected) {
						shaping = properties->cv_in_mod2_value;
					}
					else {
						shaping = 0.0;
					}
					break;
				case ON_PGM_SHAPING_LFO_RATE :
					if (properties->lfo_sync == LFO_SYNC_SYNC) {
						shaping = properties->lfo_rate_synced/(double)LFO_RATE_SYNCED_1_128;
					}
					else {
						shaping = properties->lfo_rate_normal_filtered;
					}
					break;
				case ON_PGM_SHAPING_GLIDE :
					shaping = properties->glide_rate;
					break;
				case ON_PGM_SHAPING_MW_AMT :
					shaping = properties->mw_amount_filtered;
					break;
				case ON_PGM_SHAPING_ON_AMT :
					shaping = properties->on_amount_filtered;
					break;
				case ON_PGM_SHAPING_MW_BUS :
					shaping = mw_bus_tick();
					break;
				case ON_PGM_SHAPING_1_OCTAVE :
					shaping = properties->osc1_octave/(double)OSC1_OCTAVE_1;
					break;
				case ON_PGM_SHAPING_1_WAVE :
					shaping = properties->osc1_wave_filtered;
					break;
				case ON_PGM_SHAPING_2_FREQ :
					if (properties->osc2_freq_sensitivity) {
						shaping = 2*(properties->osc2_freq_sensitive_filtered- 0.5);
					}
					else {
						shaping = 2*(properties->osc2_freq_normal_filtered- 0.5);
					}
					break;
				case ON_PGM_SHAPING_2_OCTAVE :
					shaping = properties->osc2_octave/(double)OSC2_OCTAVE_1;
					break;
				case ON_PGM_SHAPING_2_WAVE :
					shaping = properties->osc2_wave_filtered;
					break;
				case ON_PGM_SHAPING_3_FREQ :
					if (properties->osc3_freq_sensitivity) {
						shaping = 2*(properties->osc3_freq_sensitive_filtered- 0.5);
					}
					else {
						shaping = 2*(properties->osc3_freq_normal_filtered- 0.5);
					}
					break;
				case ON_PGM_SHAPING_3_OCTAVE :
					shaping = properties->osc3_octave/(double)OSC3_OCTAVE_1;
					break;
				case ON_PGM_SHAPING_3_WAVE :
					shaping = properties->osc3_wave_filtered;
					break;
				case ON_PGM_SHAPING_EXT_AMT :
					shaping = properties->external_mix_filtered;
					break;
				case ON_PGM_SHAPING_OSC_1_AMT :
					shaping = properties->osc1_mix_filtered;
					break;
				case ON_PGM_SHAPING_OSC_2_AMT :
					shaping = properties->osc2_mix_filtered;
					break;
				case ON_PGM_SHAPING_OSC_3_AMT :
					shaping = properties->osc3_mix_filtered;
					break;
				case ON_PGM_SHAPING_NOISE_AMT :
					shaping = properties->noise_mix_filtered;
					break;
				case ON_PGM_SHAPING_CUTOFF :
					shaping = properties->cutoff_filtered;
					break;
				case ON_PGM_SHAPING_SPACING :
					shaping = properties->spacing_filtered;
					break;
				case ON_PGM_SHAPING_RESONANCE :
					shaping = properties->resonance_filtered;
					break;
				case ON_PGM_SHAPING_KB_AMT :
					shaping = properties->kb_cont_amount_filtered;
					break;
				case ON_PGM_SHAPING_FILT_ATT :
					shaping = properties->filter_attack_filtered;
					break;
				case ON_PGM_SHAPING_FILT_DEC :
					shaping = properties->filter_decay_filtered;
					break;
				case ON_PGM_SHAPING_FILT_SUS :
					shaping = properties->filter_sustain_filtered;
					break;
				case ON_PGM_SHAPING_FILT_REL :
					shaping = properties->filter_release_filtered;
					break;
				case ON_PGM_SHAPING_VOL_ATT :
					shaping = properties->volume_attack_filtered;
					break;
				case ON_PGM_SHAPING_VOL_DEC :
					shaping = properties->volume_decay_filtered;
					break;
				case ON_PGM_SHAPING_VOL_SUS :
					shaping = properties->volume_sustain_filtered;
					break;
				case ON_PGM_SHAPING_VOL_REL :
					shaping = properties->volume_release_filtered;
					break;
				case ON_PGM_SHAPING_MASTER_VOL :
					shaping = properties->master_volume_filtered;
					break;
			}
	}
	double output = 0.565*source*(1 + 0.89*shaping);
	output *= properties->on_amount_filtered;
	onBusOutput = my_fmin(1.3, output);
	return onBusOutput;
}

void dsp_t::note_check(int i) {
	bool note_change = false;
	if (newNote->isNew && i == newNote->startIndex) {
		if (properties->lfo_sync == LFO_SYNC_GATE) {
			if (!curNote->isOn || properties->gate == GATE_RETRIGGER) {
				lfo_sync();
			}
		}
		if (properties->lfo_sync == LFO_SYNC_KB) {
			lfo_sync();
		}
		newNote->isNew = false;
		newNote->isOn = true;
		if (properties->kb_mode == KB_MODE_LAST) {
			curNote = newNote;
			note_change = true;
		}
		else if (properties->kb_mode == KB_MODE_LOWEST) {
			if (newNote->midiNum < curNote->midiNum) {
				curNote = newNote;
				note_change = true;
			}
		}
		else if (properties->kb_mode == KB_MODE_HIGHEST) {
			if (newNote->midiNum > curNote->midiNum) {
				curNote = newNote;
				note_change = true;
			}
		}
		else if (properties->kb_mode == KB_MODE_SINGLE) {
			if (!curNote->isOn) {
				curNote = newNote;
				note_change = true;
			}
		}
	}
	else {
		if (!curNote->isOn) {
			// find a note that's on
			note_t *iter = curNote;
			do {
				if (iter->isOn) {
					if (!curNote->isOn) {
						curNote = iter;	
						note_change = true;
					}
					if (properties->kb_mode == KB_MODE_LAST || properties->kb_mode == KB_MODE_SINGLE) {
						break;
					}
					else if (properties->kb_mode == KB_MODE_LOWEST) {
						if (iter->midiNum < curNote->midiNum) {
							curNote = iter;
						}
					}
					else if (properties->kb_mode == KB_MODE_HIGHEST) {
						if (iter->midiNum > curNote->midiNum) {
							curNote = iter;
						}
					}
				}
				iter = iter->prev;
			} while (iter != curNote);
		}
	}
	if (properties->gate == GATE_RETRIGGER && note_change) {
		vol_attack_env = vol_release_env;
		vol_decay_env = 1.0;
		filt_attack_env = filt_release_env;
		filt_decay_env = 1.0;
	}
}

double dsp_t::pan_tick(void) {
	double new_pan = 0.0;
	bool pan_mod = false;
	if (properties->mw_destination == MW_DESTINATION_PGM) {
		if (properties->mw_pgm_dest == MW_PGM_DEST_PAN) {
			new_pan += mw_bus_tick();
			pan_mod = true;
		}
	}
	if (properties->on_destination == ON_DESTINATION_PGM) {
		if (properties->on_pgm_dest == ON_PGM_DEST_PAN) {
			new_pan += on_bus_tick();
			pan_mod = true;
		}
	}
    if (properties->cv_in_pan_connected) {
        if (properties->cv_in_pan_value > 0) {
            new_pan += properties->cv_in_pan_value*(1 - new_pan);
        }
        else {
            new_pan += properties->cv_in_pan_value*(1 + new_pan);
        }
		pan_mod = true;
    }
	if (pan_mod || pan_value != 0.0) {
		pan_value = panPole->tick(properties->system_sample_rate, new_pan, 0.99);
	}
	if (pan_value > 1.0) {
		pan_value = 1.0;
	}
	else if (pan_value < -1.0) {
		pan_value = -1.0;
	}
	return pan_value;
}

void dsp_t::process_mono(int i) {
	note_check(i);
    mwBusTicked = false;
	onBusTicked = false;
	osc1Ticked = false;
	osc2Ticked = false;
	osc3Ticked = false;
	volEnvTicked = false;
	filtEnvTicked = false;
	lfo_tick();
	filt_env[i] = filt_env_tick();
	vol_env[i] = vol_env_tick();
	vol_env_opt = vol_env[i];
    update_freqs();
	mixed[i] = mixer_tick();
	pan[i] = pan_tick();
	master_vol[i] = master_volume_tick();
}

inline static void note_copy(note_t *dest, const note_t *src) {
	dest->isNew = src->isNew;
	dest->isOn = src->isOn;
	dest->midiNum = src->midiNum;
	dest->startIndex = src->startIndex;
	dest->velocity = src->velocity;
}

// --- Public ---

dsp_t::dsp_t(data_t *const properties_init, outputs_t *const outputs_init) : 
	properties(properties_init), outputs(outputs_init),
	mwBusTicked(false), mwBusOutput(0.0), onBusTicked(false), onBusOutput(0.0),
	vol_attack_env(0.0), vol_decay_env(0.0), vol_release_env(0.0), vol_env_opt(0.0),
	filt_attack_env(0.0), filt_decay_env(0.0), filt_release_env(0.0), sustaining(false),
	lp_octave_offset_mult(1.0), lp_octave_offset_prev(0.0),
	volEnvOutput(0.0), filtEnvOutput(0.0),
	filtEnvTicked(false), volEnvTicked(false),
	osc1Output(0.0), osc2Output(0.0), osc3Output(0.0),
	osc1Ticked(false), osc2Ticked(false), osc3Ticked(false),
	cutoff_value_prev(0.0), cutoff_note_prev(0.0), cutoff_processed_prev(0.0), cutoff_note_opt(0.0), filter_circuit_prev(-1),
	lfo(0.0), lfo_tri(0.0), lfo_square(0.0), lfo_s_h(0.0), lfo_s_h_filt(0.0), lfoFreq(50),
	cv_sync(0), s_h_trig(0), prev_cv_midi_num(0), prev_cv_velocity(0),
	prev_cv_in_gate_connected(false), midiNumGlide(60), syncPrev(0.0),
	external_sample(0.0), pan_value(0.0), left_silence_counter(0), right_silence_counter(0) {
	// notes, doubly linked list
	for (int i = 0; i < NUM_NOTES-1; i++) {
		notes[i].isNew = false;
		notes[i].isOn = false;
		notes[i].midiNum = 60;
		notes[i].velocity = 0;
		notes[i].next = notes+i+1;
		notes[i+1].prev = notes+i;
	}
	notes[NUM_NOTES-1].isNew = false;
	notes[NUM_NOTES-1].isOn = false;
	notes[NUM_NOTES-1].midiNum = 60;
	notes[NUM_NOTES-1].velocity = 0;
	notes[NUM_NOTES-1].next = notes;
	notes[0].prev = notes+NUM_NOTES-1;
	curNote = notes;
	newNote = notes;
	// External
	external_leaky = new leaky_t();
	// OSC 1
	osc1Saw = new saw_t();
	osc1Random = new random_walk_t();
	osc1Buffer = new circular_buffer_t;
	osc1TriPole = new pole_t;
	osc1FreqPole = new pole_t(880);
	osc1WavePole = new pole_t;
	osc1Freq = properties->master_tune_value;
	// OSC 2
	osc2Saw = new saw_t();
	osc2Random = new random_walk_t();
	osc2Buffer = new circular_buffer_t;
	osc2TriPole = new pole_t;
	osc2FreqPole = new pole_t(880);
	osc2WavePole = new pole_t;
	osc2Freq = properties->master_tune_value;
	// OSC 3
	osc3Saw = new saw_t();
	osc3Random = new random_walk_t();
	osc3Tri = new tri_t();
	osc3Pwm = new pwm_t();
	osc3Buffer = new circular_buffer_t;
	osc3TriPole = new pole_t;
	osc3FreqPole = new pole_t(880);
	osc3WavePole = new pole_t;
	osc3Freq = properties->master_tune_value;
	osc3DCBlocker = new dcblocker_t();
	// Noise
	noise = new noise_t();
	classicFilter = new tf1s_t();
	noiseDCBlocker = new dcblocker_t();
	pinkFilter = new pink_filter_t();
	// Mod Busses
	mwPitchPole = new pole_t(0.0);
	onPitchPole = new pole_t(0.0);
	mwNoisePole = new pole_t(0.0);
	onNoisePole = new pole_t(0.0);
	// LFO
	lfoSHPole = new pole_t(0.0);
	// Filters
	for (int i = 0; i < number_of_channels; i++) {
		vcf_lp[i] = new vcf_lp_t();
		vcf_hp[i] = new vcf_hp_t();
		resonator[i] = new resonator_t();
	}
	cutoffNotePole = new pole_t(60);
	spacingPole = new pole_t;
	// Pan
	panPole = new pole_t;
	// Master Volume
	volPole = new pole_t;
}

dsp_t::~dsp_t() {
	delete external_leaky;
	// OSC 1
	delete osc1Saw;
	delete osc1Random;
	delete osc1Buffer;
	delete osc1TriPole;
	delete osc1FreqPole;
	delete osc1WavePole;
	// OSC 2
	delete osc2Saw;
	delete osc2Random;
	delete osc2Buffer;
	delete osc2TriPole;
	delete osc2FreqPole;
	delete osc2WavePole;
	// OSC 3
	delete osc3Saw;
	delete osc3Random;
	delete osc3Tri;
	delete osc3Pwm;
	delete osc3Buffer;
	delete osc3TriPole;
	delete osc3FreqPole;
	delete osc3WavePole;
	delete osc3DCBlocker;
	// Noise
	delete noise;
	delete classicFilter;
	delete noiseDCBlocker;
	delete pinkFilter;
	// Mod Busses
	delete mwPitchPole;
	delete onPitchPole;
	delete mwNoisePole;
	delete onNoisePole;
	// LFO
	delete lfoSHPole;
	// Filters
	for (int i = 0; i < number_of_channels; i++) {
		delete vcf_lp[i];
		delete vcf_hp[i];
		delete resonator[i];
	}
	delete cutoffNotePole;
	delete spacingPole;
	// Pan
	delete panPole;
	// Master Volume
	delete volPole;
}

void dsp_t::reset(void) {
	// shut off the notes
	note_t off;
	off.isNew = false;
	off.isOn = false;
	off.midiNum = 60;
	off.startIndex = 0;
	off.velocity = 0;
	for (int i = 0; i < NUM_NOTES; i++) {
		note_copy(notes+i, &off);
	}
	midiNumGlide = 60;
	// shut off the envelopes
	vol_attack_env = 0.0;
	vol_decay_env = 0.0;
	vol_release_env = 0.0;
	filt_attack_env = 0.0;
	filt_decay_env = 0.0;
	filt_release_env = 0.0;
}

void dsp_t::init(const dsp_t *const prev) {
	// danger, never copy a pointer
	// copy the notes
	for (int i = 0; i < NUM_NOTES; i++) {
		note_copy(notes+i, prev->notes+i);
		if (prev->curNote == prev->notes+i) {
			curNote = notes+i;
		}
		if (prev->newNote == prev->notes+i) {
			newNote = notes+i;
		}
	}
	// envelopes
	vol_attack_env = prev->vol_attack_env;
	vol_decay_env = prev->vol_decay_env;
	vol_release_env = prev->vol_release_env;
	filt_attack_env = prev->filt_attack_env;
	filt_decay_env = prev->filt_decay_env;
	filt_release_env = prev->filt_release_env;
	// filters
	for (int i = 0; i < number_of_channels; i++) {
		vcf_lp[i]->reset();
		vcf_hp[i]->reset();
	}
    cutoff_value_prev = -1.0;
    cutoff_processed_prev = -1.0;
    cutoff_note_prev = -1.0;
    lp_octave_offset_prev = -1.0;
	// oscillators
	midiNumGlide = prev->midiNumGlide;
	osc1Random->set(prev->osc1Random->get());
	osc2Random->set(prev->osc2Random->get());
	osc3Random->set(prev->osc3Random->get());
	// lfo
	lfo = prev->lfo;
}

void dsp_t::note(int startIndex, int midiNum, int velocity) {
	//WriteDebug("index: %d, midiNum: %d, velocity: %d\n", startIndex, midiNum, velocity);
	if (startIndex > 63) {
		startIndex = 63;
	}
	if (velocity > 0) {
		// find an off note
		note_t *iter = curNote;
		do {
			if (!iter->isOn) {
				break;
			}
			iter = iter->next;
		} while (iter != curNote);
		newNote = iter;
		newNote->isNew = true;
		newNote->isOn = false;
		newNote->midiNum = midiNum;
		newNote->startIndex = startIndex;
		newNote->velocity = velocity;
	}
	else if (velocity == 0) {
		// turn off the correct notes
		note_t *iter = curNote;
		do {
			if (iter->midiNum == midiNum || midiNum == 0) {
				iter->isNew = false;
				iter->isOn = false;
				//WriteDebug("Turn off %d\n", midiNum);
			}
			iter = iter->prev;
		} while (iter != curNote);
        // new for Viking iOS
        // check if all notes are off
        // retrigger if all off
        bool a_note_on = false;
        iter = curNote;
        do {
            if (iter->isOn) {
                a_note_on = true;
                break;
            }
            iter = iter->prev;
        } while (iter != curNote);
        if (!a_note_on) {
            vol_attack_env = vol_release_env;
            vol_decay_env = 1.0;
            filt_attack_env = filt_release_env;
            filt_decay_env = 1.0;
        }
    }
}

void dsp_t::transport(float play_position) {
	if (properties->lfo_sync == LFO_SYNC_SYNC) {
		double beat = play_position/4/240/16;
		double divider = properties->tempo/60/lfoFreq;
		double sync = fmod(beat, divider);
		if (sync < 0.005 && syncPrev > 0.005) {
			//WriteDebug("LFO sync\n");
			lfo_sync();
		}
		syncPrev = sync;
	}
}	

void dsp_t::process(TJBox_AudioSample **in_samples, TJBox_AudioSample **out_samples, int buf_size) {
	// gate and note cv
	int cv_midi_num = 0;
	if (properties->cv_in_note_connected) {
		cv_midi_num = (int)(properties->cv_in_note_value*127 + 0.5);
		if (cv_midi_num < 0) {
			cv_midi_num = 1;
		}
	}
	int cv_velocity = 0;
	if (properties->cv_in_gate_connected) {
		cv_velocity = (int)(properties->cv_in_gate_value*127 + 0.5);
		prev_cv_in_gate_connected = true;
    }
	else if (prev_cv_in_gate_connected) {
		cv_velocity = 0;
		prev_cv_in_gate_connected = false;
	}
	if ((cv_midi_num != prev_cv_midi_num && cv_midi_num != 0) || cv_velocity != prev_cv_velocity) {
		note(0, prev_cv_midi_num, 0);
		note(0, cv_midi_num, cv_velocity);
		prev_cv_midi_num = cv_midi_num;
		prev_cv_velocity = cv_velocity;
	}
	// lfo sync cv
	if (properties->cv_in_lfo_sync_connected) {
		if (properties->cv_in_lfo_sync_value < 0.4) {
			cv_sync = 0;
		}
		else if (properties->cv_in_lfo_sync_value > 0.6) {
			if (cv_sync < 2) {
				cv_sync++;
			}
		}
		if (cv_sync == 1) {
			//WriteDebug("LFO sync\n");
			lfo_sync();
		}
	}
	// audio processing
	for (int i = 0; i < buf_size; i++) {
		properties->tick(4);
		if (properties->audio_out_left_connected) {
			if (properties->audio_in_external_connected) {
				external_sample = in_samples[left_channel][i];
				double level = external_leaky->tick(properties->system_sample_rate, 0.1, external_sample);
				int external_led = (int)(level*800);
				if (external_led > 9) {
					external_led = 9;
				}
				outputs->external_led = external_led;
			}
			else {
				external_sample = 0.0;
			}
			process_mono(i);
			// Left channel
			if (properties->audio_out_right_connected) {
				if (vol_env[i] > kJBox_SilentThreshold || left_silence_counter < BATCH_SIZE || right_silence_counter < BATCH_SIZE) {
					if (properties->env_mod) {
						out_samples[left_channel][i] = (float)((1.0 - pan[i])*master_vol[i]*filter_tick(vol_env[i]*mixed[i], vol_env[i], filt_env[i], left_channel, false));
					}
					else {
						out_samples[left_channel][i] = (float)((1.0 - pan[i])*vol_env[i]*master_vol[i]*filter_tick(mixed[i], 1.0, filt_env[i], left_channel, false));
					}
				}
				else {
					out_samples[left_channel][i] = 0.0;
				}
			}
			else {
				if (vol_env[i] > kJBox_SilentThreshold || left_silence_counter < BATCH_SIZE || right_silence_counter < BATCH_SIZE) {
					if (properties->env_mod) {
						out_samples[left_channel][i] = (float)(master_vol[i]*filter_tick(vol_env[i]*mixed[i], vol_env[i], filt_env[i], left_channel, true));
					}
					else {
						out_samples[left_channel][i] = (float)(master_vol[i]*vol_env[i]*filter_tick(mixed[i], 1.0, filt_env[i], left_channel, true));
					}
				}
				else {
					out_samples[left_channel][i] = 0.0;
				}
			}
			// Right channel
			if (vol_env[i] > kJBox_SilentThreshold || left_silence_counter < BATCH_SIZE || right_silence_counter < BATCH_SIZE) {
				if (properties->env_mod) {
					out_samples[right_channel][i] = (float)((1.0 + pan[i])*master_vol[i]*filter_tick(vol_env[i]*mixed[i], vol_env[i], filt_env[i], right_channel, false));
				}
				else {
					out_samples[right_channel][i] = (float)((1.0 + pan[i])*master_vol[i]*vol_env[i]*filter_tick(mixed[i], 1.0, filt_env[i], right_channel, false));
				}
			}
			else {
				out_samples[right_channel][i] = 0.0;
			}
		}
		else if (properties->audio_out_right_connected) {
			process_mono(i);
			// Left channel
			out_samples[left_channel][i] = 0.0;
			// Right channel
			if (vol_env[i] > kJBox_SilentThreshold || left_silence_counter < BATCH_SIZE || right_silence_counter < BATCH_SIZE) {
				if (properties->env_mod) {
					out_samples[right_channel][i] = (float)(master_vol[i]*filter_tick(vol_env[i]*mixed[i], vol_env[i], filt_env[i], right_channel, true));
				}
				else {
					out_samples[right_channel][i] = (float)(master_vol[i]*vol_env[i]*filter_tick(mixed[i], 1.0, filt_env[i], right_channel, true));
				}
			}
			else {
				out_samples[right_channel][i] = 0.0;
			}
		}
		else {
			out_samples[left_channel][i] = 0.0;
			out_samples[right_channel][i] = 0.0;
		}
		if (out_samples[left_channel][i] < kJBox_SilentThreshold && out_samples[left_channel][i] > -kJBox_SilentThreshold) {
			if (left_silence_counter < BATCH_SIZE) {
				left_silence_counter++;
			}
		}
		else {
			left_silence_counter = 0;
		}
		if (out_samples[right_channel][i] < kJBox_SilentThreshold && out_samples[right_channel][i] > -kJBox_SilentThreshold) {
			if (right_silence_counter < BATCH_SIZE) {
				right_silence_counter++;
			}
		}
		else {
			right_silence_counter = 0;
		}
		// Left channel error checking
		if (out_samples[left_channel][i] != out_samples[left_channel][i]) {
			//WriteDebug("DSP Process Error: %f\n", out_samples[left_channel][i]);
			out_samples[left_channel][i] = 0.0;
		}
		else if (out_samples[left_channel][i] > 5.0){
			//WriteDebug("DSP Process Clip High: %f\n", out_samples[left_channel][i]);
			out_samples[left_channel][i] = 5.0;
		}
		else if (out_samples[left_channel][i] < -5.0){
			//WriteDebug("DSP Process Clip Low: %f\n", out_samples[left_channel][i]);
			out_samples[left_channel][i] = -5.0;
		}
		// Right channel error checking
		if (out_samples[right_channel][i] != out_samples[right_channel][i]) {
			//WriteDebug("DSP Process Error: %f\n", out_samples[right_channel][i]);
			out_samples[right_channel][i] = 0.0;
		}
		else if (out_samples[right_channel][i] > 5.0){
			//WriteDebug("DSP Process Clip High: %f\n", out_samples[right_channel][i]);
			out_samples[right_channel][i] = 5.0;
		}
		else if (out_samples[right_channel][i] < -5.0){
			//WriteDebug("DSP Process Clip Low: %f\n", out_samples[right_channel][i]);
			out_samples[right_channel][i] = -5.0;
		}
	}
	// gate led
	if (curNote->isOn || properties->gate == GATE_ON) {
		outputs->gate_led = 10;
		outputs->cv_out_gate = (float)(curNote->velocity/127.0);
	}
	else {
		outputs->gate_led = 0;
		outputs->cv_out_gate = (float)0.0;
	}
	// cv outputs
	outputs->cv_out_note = (float)(curNote->midiNum/127.0);
	outputs->cv_out_pitch = (float)(2*properties->pitch_bend_filtered - 1.0);
	outputs->cv_out_mw = (float)(properties->mod_wheel_filtered);
	outputs->cv_out_pressure = (float)(properties->pressure_with_cv);
	outputs->cv_out_sustain = (float)(properties->sustain_with_cv);
	outputs->cv_out_mw_bus = (float)mw_bus_tick();
	outputs->cv_out_on_bus = (float)on_bus_tick();
	outputs->cv_out_tri = (float)lfo_tri;
	outputs->cv_out_square = (float)lfo_square;
	outputs->cv_out_s_h = (float)lfo_s_h;
	outputs->cv_out_s_h_filt = (float)lfo_s_h_filt;
	outputs->cv_out_filt_env = (float)filt_env_tick();
	outputs->cv_out_vol_env = (float)vol_env_tick();
}
