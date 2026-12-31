// Host-free checks for the Viking DSP kernel.
#include "VikingDSPKernel.hpp"

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>

static int g_failures = 0;

static void expect(bool condition, const char *message) {
    if (!condition) {
        std::fprintf(stderr, "FAIL: %s\n", message);
        ++g_failures;
    }
}

static bool allFinite(const std::vector<float> &samples) {
    for (float sample : samples) {
        if (!std::isfinite(sample)) {
            return false;
        }
    }
    return true;
}

static float peak(const std::vector<float> &samples) {
    float value = 0.0f;
    for (float sample : samples) {
        float magnitude = std::fabs(sample);
        if (magnitude > value) {
            value = magnitude;
        }
    }
    return value;
}

struct Render {
    std::vector<float> left;
    std::vector<float> right;
};

static Render render(VikingDSPKernel &kernel, AUAudioFrameCount frames, double sampleTime, AURenderEvent *events, bool stereo) {
    Render out;
    out.left.assign(frames, 0.0f);
    out.right.assign(frames, 0.0f);
    AudioBufferList list;
    list.mNumberBuffers = stereo ? 2 : 1;
    list.mBuffers[0].mNumberChannels = 1;
    list.mBuffers[0].mDataByteSize = frames * sizeof(float);
    list.mBuffers[0].mData = out.left.data();
    list.mBuffers[1].mNumberChannels = 1;
    list.mBuffers[1].mDataByteSize = stereo ? frames * sizeof(float) : 0;
    list.mBuffers[1].mData = stereo ? out.right.data() : nullptr;
    kernel.setBuffers(nullptr, &list);
    AudioTimeStamp timestamp = {};
    timestamp.mSampleTime = sampleTime;
    kernel.processWithEvents(&timestamp, frames, events);
    return out;
}

static void noteOn(VikingDSPKernel &kernel) {
    AUMIDIEvent event = {};
    event.head.eventType = AURenderEventMIDI;
    event.head.eventSampleTime = 0;
    event.length = 3;
    event.data[0] = 0x90;
    event.data[1] = 60;
    event.data[2] = 100;
    kernel.handleMIDIEvent(event);
}

int main() {
    const double rates[] = {44100.0, 48000.0, 88200.0, 96000.0};
    const AUAudioFrameCount blocks[] = {1, 7, 13, 37, 63, 64, 65, 100, 137, 511};

    for (double rate : rates) {
        VikingDSPKernel kernel;
        kernel.init(2, rate);
        kernel.reset();
        noteOn(kernel);
        double time = 0.0;
        for (AUAudioFrameCount block : blocks) {
            Render out = render(kernel, block, time, nullptr, true);
            expect(allFinite(out.left) && allFinite(out.right), "render produced a non-finite sample");
            time += block;
        }
        expect(kernel.getParameter(VikingDSPKernel::cutoff_address) > 0.0f, "cutoff was lost across sample rates");
    }

    {
        VikingDSPKernel kernel;
        kernel.init(2, 48000.0);
        kernel.reset();
        kernel.setParameter(VikingDSPKernel::master_volume_address, 8.0f);
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::master_volume_address) - 8.0f) < 0.0001f, "parameter set did not stick");
        kernel.setParameter(VikingDSPKernel::master_volume_address, std::nanf(""));
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::master_volume_address) - 8.0f) < 0.0001f, "NaN replaced a finite parameter");
        kernel.setParameter(VikingDSPKernel::master_volume_address, INFINITY);
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::master_volume_address) - 8.0f) < 0.0001f, "Inf replaced a finite parameter");
        kernel.setParameter(VikingDSPKernel::cutoff_address, 1.0e9f);
        const float cutoffHigh = 20.0f * std::pow(2.0f, 9.2288186904958808771943778029266f);
        expect(kernel.getParameter(VikingDSPKernel::cutoff_address) <= cutoffHigh + 0.01f, "cutoff was not clamped");
    }

    {
        VikingDSPKernel kernel;
        kernel.init(2, 48000.0);
        kernel.reset();
        noteOn(kernel);
        Render first = render(kernel, 64, 0.0, nullptr, true);
        expect(peak(first.left) > 0.0f, "note produced silence");
        kernel.reset();
        Render silent = render(kernel, 64, 64.0, nullptr, true);
        expect(peak(silent.left) < peak(first.left), "reset left the previous note sounding at full level");
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::master_volume_address) - 0.75f) < 0.001f, "reset changed master volume");
    }

    {
        VikingDSPKernel kernel;
        kernel.init(1, 44100.0);
        kernel.reset();
        noteOn(kernel);
        Render mono = render(kernel, 128, 0.0, nullptr, false);
        expect(allFinite(mono.left), "mono render produced a non-finite sample");
        expect(peak(mono.left) > 0.0f, "mono render was silent");
    }

    {
        VikingDSPKernel kernel;
        kernel.init(2, 44100.0);
        kernel.reset();
        noteOn(kernel);
        AUParameterEvent event = {};
        event.head.eventType = AURenderEventParameter;
        event.head.eventSampleTime = -16; // stamped before this buffer
        event.parameterAddress = VikingDSPKernel::master_volume_address;
        event.value = 4.0f;
        event.rampDurationSampleFrames = 0;
        Render out = render(kernel, 64, 100.0, reinterpret_cast<AURenderEvent *>(&event), true);
        expect(allFinite(out.left) && allFinite(out.right), "early event produced a non-finite sample");
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::master_volume_address) - 4.0f) < 0.0001f, "early parameter event was dropped");
    }

    {
        VikingDSPKernel kernel;
        kernel.init(2, 44100.0);
        kernel.reset();
        noteOn(kernel);
        AUParameterEvent event = {};
        event.head.eventType = AURenderEventParameter;
        event.head.eventSampleTime = 20;
        event.parameterAddress = VikingDSPKernel::cutoff_address;
        event.value = 800.0f;
        Render out = render(kernel, 64, 0.0, reinterpret_cast<AURenderEvent *>(&event), true);
        expect(allFinite(out.left), "mid-block automation produced a non-finite sample");
        expect(std::fabs(kernel.getParameter(VikingDSPKernel::cutoff_address) - 800.0f) < 0.01f, "mid-block parameter event was not applied");
    }

    {
        // A render larger than the 4096-sample scratch buffers must stay in bounds.
        VikingDSPKernel kernel;
        kernel.init(2, 44100.0);
        kernel.reset();
        noteOn(kernel);
        Render out = render(kernel, 4097, 0.0, nullptr, true);
        expect(allFinite(out.left) && allFinite(out.right), "oversized render produced a non-finite sample");
    }

    if (g_failures) {
        std::fprintf(stderr, "%d kernel checks failed\n", g_failures);
        return 1;
    }
    std::printf("all kernel block checks passed\n");
    return 0;
}
