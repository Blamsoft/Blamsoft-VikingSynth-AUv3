// circular_buffer_t

class circular_buffer_t {
private:
    double *samples;
    int buffer_size;
    int head;
    int tail;
public:
    circular_buffer_t(void);
    ~circular_buffer_t();
    inline void pushSample(double sample);
    inline double popSample();
    inline double readSample(int i);
    inline void moveTail(int i);
    inline bool isEmpty();
    inline int offset();
    inline void clear();
    inline void sync();
    inline double delayed(TJBox_Float32 d);
};

// circular_buffer_t
inline void circular_buffer_t::pushSample(double sample) {
    samples[head++] = sample;
    if (head >= buffer_size) {
        head %= buffer_size;
    }
}

inline double circular_buffer_t::popSample(void) {
    double sample = samples[tail++];
    if (tail >= buffer_size) {
        tail %= buffer_size;
    }
    return sample;
}

inline double circular_buffer_t::readSample(int i) {
    i += tail;
    while (i < 0) {
        i += buffer_size;
    }
    if (i >= buffer_size) {
        i %= buffer_size;
    }
    return samples[i];
}

inline void circular_buffer_t::moveTail(int i) {
    tail += i;
    if (tail >= buffer_size) {
        tail %= buffer_size;
    }
}

inline bool circular_buffer_t::isEmpty(void) {
    return tail == head;
}

inline int circular_buffer_t::offset(void) {
    if (head < tail) {
        return head + buffer_size - tail;
    }
    else {
        return head - tail;
    }
}

inline void circular_buffer_t::clear(void) {
    for (int i = 0; i < buffer_size; i++) {
        samples[i] = 0.0;
    }
    head = tail = 0;
}

inline void circular_buffer_t::sync(void) {
    tail = head;
}

inline double circular_buffer_t::delayed(TJBox_Float32 d) {
    // order 1
    d++;
    int i0 = (int)d;
    int i1 = i0 + 1;
    TJBox_Float32 frac = d - i0;
    return (1.0-frac)*readSample(-i0) + frac*readSample(-i1);
    
    /*
     // order 2
     int i1 = (int)(d+0.5);
     int i0 = i1 - 1;
     int i2 = i1 + 1;
     TJBox_Float32 eta = d - i1;
     TJBox_Float32 delta = 1 + eta;
     return (delta-1)*(delta-2)*0.5f*readSample(-i0) - delta*(delta-2)*readSample(-i1) + delta*(delta-1)*0.5f*readSample(-i2);
     */
}


