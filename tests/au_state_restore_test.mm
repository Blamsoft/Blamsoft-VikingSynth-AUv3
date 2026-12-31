// Host-side checks for AUv3Viking state save and restore.
//
// A fresh audio unit still has factory kernel defaults. Restore must apply the
// saved document, including documents written by 1.2.0 that have no
// vk.parameters snapshot. param.value is supplied by the kernel, so the tree's
// stored value is read with the value provider temporarily removed.

#import <AudioToolbox/AudioToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import "VikingAU.h"

#include <cmath>
#include <cstdio>
#include <vector>

static int g_fails = 0;

static void expect(bool ok, const char *msg) {
    if (!ok) {
        std::fprintf(stderr, "FAIL: %s\n", msg);
        g_fails++;
    }
}

static AudioComponentDescription vikingDescription() {
    AudioComponentDescription desc = {0};
    desc.componentType = kAudioUnitType_MusicDevice;
    desc.componentSubType = 'fltr';
    desc.componentManufacturer = 'blaM';
    return desc;
}

static AUv3Viking *makeUnit() {
    NSError *error = nil;
    AUv3Viking *unit = [[AUv3Viking alloc] initWithComponentDescription:vikingDescription()
                                                               options:0
                                                                 error:&error];
    if (unit == nil) {
        std::fprintf(stderr, "FAIL: could not create AUv3Viking (%s)\n",
                     error.localizedDescription.UTF8String);
        g_fails++;
    }
    return unit;
}

static AUParameter *parameterNamed(AUv3Viking *unit, NSString *identifier) {
    for (AUParameter *param in unit.parameterTree.allParameters) {
        if ([param.identifier isEqualToString:identifier]) {
            return param;
        }
    }
    return nil;
}

static void setParam(AUv3Viking *unit, NSString *identifier, float value) {
    AUParameter *param = parameterNamed(unit, identifier);
    expect(param != nil, "parameter exists");
    [param setValue:value];
}

static float kernelParam(AUv3Viking *unit, NSString *identifier) {
    AUParameter *param = parameterNamed(unit, identifier);
    expect(param != nil, "parameter exists");
    return param.value;
}

static float treeParam(AUv3Viking *unit, NSString *identifier) {
    AUParameter *param = parameterNamed(unit, identifier);
    expect(param != nil, "parameter exists");
    AUImplementorValueProvider provider = unit.parameterTree.implementorValueProvider;
    float value = 0;
    @try {
        [unit.parameterTree setValue:nil forKey:@"implementorValueProvider"];
        value = param.value;
    } @finally {
        unit.parameterTree.implementorValueProvider = provider;
    }
    return value;
}

static void expectNear(float actual, float expected, const char *msg) {
    expect(std::fabs(actual - expected) < 0.01f, msg);
    if (std::fabs(actual - expected) >= 0.01f) {
        std::fprintf(stderr, "  got %.4f expected %.4f\n", actual, expected);
    }
}

static void applySavedSettings(AUv3Viking *unit) {
    setParam(unit, @"pitch_range", 7);
    setParam(unit, @"cutoff", 800);
    setParam(unit, @"resonance", 4.5f);
    setParam(unit, @"master_volume", 3.25f);
    setParam(unit, @"osc2_on", 1);
    setParam(unit, @"filter_amount", -2);
}

static void expectSavedSettings(AUv3Viking *unit, const char *prefix) {
    char msg[160];
    struct Check { NSString *name; float value; };
    Check checks[] = {
        {@"pitch_range", 7},
        {@"cutoff", 800},
        {@"resonance", 4.5f},
        {@"master_volume", 3.25f},
        {@"osc2_on", 1},
        {@"filter_amount", -2},
    };
    for (const Check &check : checks) {
        std::snprintf(msg, sizeof(msg), "%s kernel %s", prefix, check.name.UTF8String);
        expectNear(kernelParam(unit, check.name), check.value, msg);
        std::snprintf(msg, sizeof(msg), "%s tree %s", prefix, check.name.UTF8String);
        expectNear(treeParam(unit, check.name), check.value, msg);
    }
}

static void testSnapshotRoundTrip() {
    AUv3Viking *source = makeUnit();
    applySavedSettings(source);
    NSDictionary *state = source.fullState;
    expect([state[@"vk.parameters"] isKindOfClass:[NSDictionary class]],
           "fullState stores a parameter snapshot");

    AUv3Viking *restored = makeUnit();
    expectNear(kernelParam(restored, @"master_volume"), 7.5f, "fresh unit starts at the factory master volume");
    restored.fullState = state;
    expectSavedSettings(restored, "snapshot restore");
}

static void testDocumentRoundTrip() {
    AUv3Viking *source = makeUnit();
    applySavedSettings(source);
    NSDictionary *state = source.fullStateForDocument;
    expect([state[@"vk.parameters"] isKindOfClass:[NSDictionary class]],
           "fullStateForDocument stores a parameter snapshot");

    AUv3Viking *restored = makeUnit();
    restored.fullStateForDocument = state;
    expectSavedSettings(restored, "document restore");
}

static void testLegacyStateWithoutSnapshot() {
    AUv3Viking *source = makeUnit();
    applySavedSettings(source);
    NSMutableDictionary *legacy = [source.fullState mutableCopy];
    [legacy removeObjectForKey:@"vk.parameters"];
    [legacy removeObjectForKey:@"vk.presetNumber"];
    [legacy removeObjectForKey:@"vk.version"];
    expect(legacy[@"vk.parameters"] == nil, "legacy document has no snapshot");

    AUv3Viking *restored = makeUnit();
    restored.fullState = legacy;
    expectSavedSettings(restored, "legacy restore");
}

static void testFactoryPresetStillApplies() {
    AUv3Viking *unit = makeUnit();
    applySavedSettings(unit);
    NSDictionary *state = unit.fullStateForDocument;

    AUv3Viking *restored = makeUnit();
    restored.fullStateForDocument = state;
    expectSavedSettings(restored, "before preset");

    AUAudioUnitPreset *preset = nil;
    for (AUAudioUnitPreset *candidate in restored.factoryPresets) {
        if (candidate.number == 228) {
            preset = candidate;
            break;
        }
    }
    expect(preset != nil, "factory preset 228 exists");
    expect(restored.factoryPresets.count == 229, "factory preset list is complete");
    restored.currentPreset = preset;
    expectNear(kernelParam(restored, @"pitch_range"), 2, "preset 228 sets pitch range on the kernel");
    expectNear(treeParam(restored, @"pitch_range"), 2, "preset 228 sets pitch range on the tree");
    expectNear(kernelParam(restored, @"master_volume"), 6.707f, "preset 228 sets master volume on the kernel");
    expect(restored.currentPreset.number == 228, "current preset is the selected factory preset");
}

static void testHostFrameCounts() {
    AUv3Viking *unit = makeUnit();
    unit.maximumFramesToRender = 4096;
    NSError *error = nil;
    AVAudioFormat *format = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100 channels:2];
    expect([unit.outputBusses[0] setFormat:format error:&error], "output format accepts 4096-frame renders");
    expect([unit allocateRenderResourcesAndReturnError:&error], "allocate succeeds at 4096 frames");

    AUInternalRenderBlock render = unit.internalRenderBlock;
    expect(render != nil, "render block exists");

    const AUAudioFrameCount counts[] = {1024, 4096};
    double sampleTime = 0;
    for (AUAudioFrameCount frames : counts) {
        std::vector<float> left(frames, 12345.0f);
        std::vector<float> right(frames, 12345.0f);
        AudioBufferList list;
        list.mNumberBuffers = 2;
        list.mBuffers[0].mNumberChannels = 1;
        list.mBuffers[0].mDataByteSize = frames * sizeof(float);
        list.mBuffers[0].mData = left.data();
        list.mBuffers[1].mNumberChannels = 1;
        list.mBuffers[1].mDataByteSize = frames * sizeof(float);
        list.mBuffers[1].mData = right.data();
        AudioTimeStamp timestamp = {};
        timestamp.mSampleTime = sampleTime;
        AudioUnitRenderActionFlags flags = 0;
        AUAudioUnitStatus status = render(&flags, &timestamp, frames, 0, &list, nullptr, nullptr);
        char msg[96];
        std::snprintf(msg, sizeof(msg), "render of %u frames succeeds", (unsigned)frames);
        expect(status == noErr, msg);
        bool wrote = true;
        for (AUAudioFrameCount i = 0; i < frames; ++i) {
            if (left[i] == 12345.0f || right[i] == 12345.0f || !std::isfinite(left[i]) || !std::isfinite(right[i])) {
                wrote = false;
                break;
            }
        }
        std::snprintf(msg, sizeof(msg), "render of %u frames writes both channels", (unsigned)frames);
        expect(wrote, msg);
        sampleTime += frames;
    }
    [unit deallocateRenderResources];
}

int main() {
    @autoreleasepool {
        testSnapshotRoundTrip();
        testDocumentRoundTrip();
        testLegacyStateWithoutSnapshot();
        testFactoryPresetStillApplies();
        testHostFrameCounts();
        if (g_fails) {
            std::fprintf(stderr, "%d state restore checks failed\n", g_fails);
            return 1;
        }
        std::printf("all state restore checks passed\n");
        return 0;
    }
}
