#define NUM_SYNC_POINTS 16
#define HALF_NUM_SYNC_POINTS (NUM_SYNC_POINTS/2)
#define OVERSAMPLE_KAISER_BETA 8

#ifndef OVERSAMPLE_HELPERS
#define OVERSAMPLE_HELPERS
// kaiser
static unsigned int factorial(unsigned int x) {
    unsigned int accumulator;
    if (x <= 1) {
        return 1;
    }
    accumulator = x*factorial(x-1);
    return accumulator;
}

static double bessel(double x) {
    double y = 0;
    for (int k = 0; k < 10; k++) {
        y += pow(pow(x/2, k)/factorial((unsigned int)k), 2);
    }
    return y;
}

static double kaiser(double x, double beta) {
    // see sasp/Kaiser_Window.html
    return bessel(beta*sqrt(1 - pow(fabs(x), 2)))/bessel((double)beta);
}

static double window(int i, int M) {
    return kaiser(2.0*(i-M/2+0.5)/(M-1), OVERSAMPLE_KAISER_BETA);
}

// sinc
static double sinc(double x) {
    if (x == 0) {
        return 1;
    }
    else {
        return (double)(sin(PI*x)/(PI*x));
    }
}
#endif

class circular_buffer_t;

class oversample_t {
private:
    double upsample_cache[HALF_NUM_SYNC_POINTS+1][HALF_NUM_SYNC_POINTS+1];
    double downsample_cache[HALF_NUM_SYNC_POINTS+1][HALF_NUM_SYNC_POINTS+1];
    // ************ 2x ************
    double sinc_table_2x_1[NUM_SYNC_POINTS];
    double sinc_table_2x_d[2*NUM_SYNC_POINTS];
    // ************ 4x ************
    double sinc_table_4x_1[NUM_SYNC_POINTS];
    double sinc_table_4x_2[NUM_SYNC_POINTS];
    double sinc_table_4x_3[NUM_SYNC_POINTS];
    double sinc_table_4x_d[4*NUM_SYNC_POINTS];
    // ************ 8x ************
    double sinc_table_8x_1[NUM_SYNC_POINTS];
    double sinc_table_8x_2[NUM_SYNC_POINTS];
    double sinc_table_8x_3[NUM_SYNC_POINTS];
    double sinc_table_8x_4[NUM_SYNC_POINTS];
    double sinc_table_8x_5[NUM_SYNC_POINTS];
    double sinc_table_8x_6[NUM_SYNC_POINTS];
    double sinc_table_8x_7[NUM_SYNC_POINTS];
    double sinc_table_8x_d[8*NUM_SYNC_POINTS];
public:
   
    oversample_t(void) {
        for (int i = 0; i < HALF_NUM_SYNC_POINTS+1; i++) {
            for (int j = 0; j < HALF_NUM_SYNC_POINTS+1; j++) {
                upsample_cache[i][j] = 0.0;
                downsample_cache[i][j] = 0.0;
            }
        }
        for (int i = 0; i < NUM_SYNC_POINTS; i++) {
            double val;
            double x;
            double w = (double)window(i, NUM_SYNC_POINTS);
            // ************ 2x ************
            // 2x - 0.5
            x = -HALF_NUM_SYNC_POINTS+i + 0.50f;
            val = w*sinc(x);
            double val_vec_2x_1 = val;
            sinc_table_2x_1[i] = val_vec_2x_1;
            // ************ 4x ************
            // 4x - 0.25
            x = -HALF_NUM_SYNC_POINTS+i + 0.25f;
            val = w*sinc(x);
            double val_vec_4x_1 = val;
            sinc_table_4x_1[i] = val_vec_4x_1;
            // 4x - 0.50
            x = -HALF_NUM_SYNC_POINTS+i + 0.50f;
            val = w*sinc(x);
            double val_vec_4x_2 = val;
            sinc_table_4x_2[i] = val_vec_4x_2;
            // 4x - 0.75
            x = -HALF_NUM_SYNC_POINTS+i + 0.75f;
            val = w*sinc(x);
            double val_vec_4x_3 = val;
            sinc_table_4x_3[i] = val_vec_4x_3;
            // ************ 8x ************
            // 8x - 0.125
            x = -HALF_NUM_SYNC_POINTS+i + 0.125f;
            val = w*sinc(x);
            double val_vec_8x_1 = val;
            sinc_table_8x_1[i] = val_vec_8x_1;
            // 8x - 0.250
            x = -HALF_NUM_SYNC_POINTS+i + 0.250f;
            val = w*sinc(x);
            double val_vec_8x_2 = val;
            sinc_table_8x_2[i] = val_vec_8x_2;
            // 8x - 0.375
            x = -HALF_NUM_SYNC_POINTS+i + 0.375f;
            val = w*sinc(x);
            double val_vec_8x_3 = val;
            sinc_table_8x_3[i] = val_vec_8x_3;
            // 8x - 0.500
            x = -HALF_NUM_SYNC_POINTS+i + 0.500f;
            val = w*sinc(x);
            double val_vec_8x_4 = val;
            sinc_table_8x_4[i] = val_vec_8x_4;
            // 8x - 0.625
            x = -HALF_NUM_SYNC_POINTS+i + 0.625f;
            val = w*sinc(x);
            double val_vec_8x_5 = val;
            sinc_table_8x_5[i] = val_vec_8x_5;
            // 8x - 0.750
            x = -HALF_NUM_SYNC_POINTS+i + 0.750f;
            val = w*sinc(x);
            double val_vec_8x_6 = val;
            sinc_table_8x_6[i] = val_vec_8x_6;
            // 8x - 0.875
            x = -HALF_NUM_SYNC_POINTS+i + 0.875f;
            val = w*sinc(x);
            double val_vec_8x_7 = val;
            sinc_table_8x_7[i] = val_vec_8x_7;
        }
        for (int i = 0; i < 2*NUM_SYNC_POINTS; i++) {
            double val;
            double x;
            double w = (double)window(i, 2*NUM_SYNC_POINTS);
            // ************ 2x ************
            // 2x - down
            x = -NUM_SYNC_POINTS+i + 0.50f;
            val = w*sinc(x/2);
            double val_vec_2x_d = val;
            sinc_table_2x_d[i] = val_vec_2x_d;
        }
        for (int i = 0; i < 4*NUM_SYNC_POINTS; i++) {
            double val;
            double x;
            double w = (double)window(i, 4*NUM_SYNC_POINTS);
            // ************ 4x ************
            // 4x - down
            x = -2*NUM_SYNC_POINTS+i + 0.50f;
            val = w*sinc(x/4);
            double val_vec_4x_d = val;
            sinc_table_4x_d[i] = val_vec_4x_d;
        }
        for (int i = 0; i < 8*NUM_SYNC_POINTS; i++) {
            double val;
            double x;
            double w = (double)window(i, 8*NUM_SYNC_POINTS);
            // ************ 8x ************
            // 8x - down
            x = -4*NUM_SYNC_POINTS+i + 0.50f;
            val = w*sinc(x/8);
            double val_vec_8x_d = val;
            sinc_table_8x_d[i] = val_vec_8x_d;
        }
    }
    
    void upsample(circular_buffer_t *input,  circular_buffer_t *output, int factor) {
        while (input->offset() > 0) {
            if (factor == 1) {
                output->pushSample(input->readSample(-HALF_NUM_SYNC_POINTS));
            }
            else if (factor == 2) {
                double sample = input->readSample(-HALF_NUM_SYNC_POINTS); // current is 0 and negative
                output->pushSample(sample);
                // 0.50
                double sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_2x_1[i];
                }
                output->pushSample(sum);
                /*
                double sum = input->readSample(-NUM_SYNC_POINTS/2) + input->readSample(-NUM_SYNC_POINTS/2+1);
                const double 0.5 = {0.5f, 0.5f, 0.5f, 0.5f};
                output->pushSample(0.5*sum);
                */
            }
            else if (factor == 2 && (false)) {
                double sample = input->readSample(-HALF_NUM_SYNC_POINTS); // current is 0 and negative
                output->pushSample(sample);
                // 0.50
                double sum = 0.0;
                for (int i = 0; i < HALF_NUM_SYNC_POINTS; i++) {
                    sample = input->readSample(-i);
                    double additional = sample*sinc_table_2x_1[i];
                    upsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i] = upsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i+1];
                    upsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i+1] = additional;
                    sum += additional;
                }
                for (int i = 0; i < HALF_NUM_SYNC_POINTS; i++) {
                    sum += upsample_cache[i][0];
                }
                output->pushSample(sum);
            }
            else if (factor == 4) {
                double sample = input->readSample(-HALF_NUM_SYNC_POINTS); // current is 0 and negative
                output->pushSample(sample);
                /*
                double sum;
                // 0.25
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_4x_1[i];
                }
                output->pushSample(sum);
                // 0.50
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_4x_2[i];
                }
                output->pushSample(sum);
                // 0.75
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_4x_3[i];
                }
                output->pushSample(sum);
                */
                double sum1, sum2, sum3;
                // 0.25
                sum1 = 0.0;
                sum2 = 0.0;
                sum3 = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    double read_sample = input->readSample(-i);
                    // 0.25
                    sum1 += read_sample*sinc_table_4x_1[i];
                    // 0.50
                    sum2 += read_sample*sinc_table_4x_2[i];
                    // 0.75
                    sum3 += read_sample*sinc_table_4x_3[i];
                }
                output->pushSample(sum1);
                output->pushSample(sum2);
                output->pushSample(sum3);
                /*
                const double one_0.25 = {0.25f, 0.25f, 0.25f, 0.25f};
                const double 0.5 = {0.5f, 0.5f, 0.5f, 0.5f};
                const double three_0.25s = {0.75f, 0.75f, 0.75f, 0.75f};
                double sum;
                sum = three_0.25s*input->readSample(-NUM_SYNC_POINTS/2) + one_0.25*input->readSample(-NUM_SYNC_POINTS/2+1);
                output->pushSample(sum);
                sum = 0.5*input->readSample(-NUM_SYNC_POINTS/2) + 0.5*input->readSample(-NUM_SYNC_POINTS/2+1);
                output->pushSample(sum);
                sum = one_0.25*input->readSample(-NUM_SYNC_POINTS/2) + three_0.25s*input->readSample(-NUM_SYNC_POINTS/2+1);
                output->pushSample(sum);
                */
            }
            else if (factor == 8) {
                double sample = input->readSample(-HALF_NUM_SYNC_POINTS); // current is 0 and negative
                output->pushSample(sample);
                double sum;
                // 0.125
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_1[i];
                }
                output->pushSample(sum);
                // 0.250
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_2[i];
                }
                output->pushSample(sum);
                // 0.375
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_3[i];
                }
                output->pushSample(sum);
                // 0.500
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_4[i];
                }
                output->pushSample(sum);
                // 0.625
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_5[i];
                }
                output->pushSample(sum);
                // 0.750
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_6[i];
                }
                output->pushSample(sum);
                // 0.875
                sum = 0.0;
                for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                    sum += input->readSample(-i)*sinc_table_8x_7[i];
                }
                output->pushSample(sum);
            }
            input->popSample();
        }
    }

    void downsample(circular_buffer_t *input,  circular_buffer_t *output, int factor) {
        //output->pushSample(input->readSample(0));
        //input->moveTail(factor);
        //return;
        if (factor == 1) {
            output->pushSample(input->readSample(-HALF_NUM_SYNC_POINTS));
			input->moveTail(factor);
        }
        else {
            while (input->offset() >= factor) {
                double sum = 0.0;
                if (factor == 2) {
                    /*
                    for (int i = 0; i < 2*NUM_SYNC_POINTS; i++) {
                        if (sinc_table_2x_d[i][0] != 0.0) {
                            sum += input->readSample(-i)*sinc_table_2x_d[i];
                        }
                    }
                    */
                    for (int i = 0; i < NUM_SYNC_POINTS; i++) {
                        sum += input->readSample(-2*i)*sinc_table_2x_1[i];
                    }
                    sum += input->readSample(-NUM_SYNC_POINTS+1);
                    sum *= 0.5;
                }
                else if (factor == 2 && (false)) {
                    for (int i = 0; i < HALF_NUM_SYNC_POINTS; i++) {
                        double sample = input->readSample(-2*i);
                        double additional = sample*sinc_table_2x_1[i];
                        downsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i] = downsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i+1];
                        downsample_cache[HALF_NUM_SYNC_POINTS-1-i][HALF_NUM_SYNC_POINTS-1-i+1] = additional;
                        sum += additional;
                    }
                    for (int i = 0; i < HALF_NUM_SYNC_POINTS; i++) {
                        sum += downsample_cache[i][0];
                    }
                    sum += input->readSample(-NUM_SYNC_POINTS+1);
                    sum *= 0.5;
                }
                else if (factor == 4) {
                    for (int i = 0; i < 4*NUM_SYNC_POINTS; i++) {
                        //if (sinc_table_4x_d[i][0] != 0.0) {
                            sum += input->readSample(-i)*sinc_table_4x_d[i];
                        //}
                    }
                    sum *= 0.25;
                }
                else if (factor == 8) {
                    for (int i = 0; i < 8*NUM_SYNC_POINTS; i++) {
                        //if (sinc_table_8x_d[i][0] != 0.0) {
                            sum += input->readSample(-i)*sinc_table_8x_d[i];
                        //}
                    }
                    sum *= 0.125;
                }
                output->pushSample(sum);
                input->moveTail(factor);
            }
        }
    }
    
    void test(circular_buffer_t *input,  circular_buffer_t *output) {
        while (input->offset() > 0) {
            double sample = input->readSample(-NUM_SYNC_POINTS); // current is 0 and negative
            output->pushSample(sample);
            input->popSample();
        }
    }
};
