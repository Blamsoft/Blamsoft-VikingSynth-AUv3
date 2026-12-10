#include <string.h>
#include "JukeboxTypes.h"
#include "circular.h"

circular_buffer_t::circular_buffer_t(void) :
	head(0),
	tail(0) {
	buffer_size = 1024;
	samples = new double[1024];
	for (int i = 0; i < buffer_size; i++) {
		samples[i] = 0.0;
	}
}

circular_buffer_t::~circular_buffer_t() {
    delete[] samples;
}
