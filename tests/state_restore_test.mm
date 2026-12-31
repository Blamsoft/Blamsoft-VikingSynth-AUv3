// Host-side check that Viking state save and restore keeps parameter values.
// Built against the iOS simulator frameworks by tests/run_state_restore_test.sh.
#import <AudioToolbox/AudioToolbox.h>
#import <Foundation/Foundation.h>
#import "VikingAU.h"

static int fail(NSString *message) {
    fprintf(stderr, "FAIL: %s\n", message.UTF8String);
    return 1;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        AudioComponentDescription description = {0};
        description.componentType = kAudioUnitType_MusicDevice;
        description.componentSubType = 'fltr';
        description.componentManufacturer = 'blaM';

        NSError *error = nil;
        AUv3Viking *unit = [[AUv3Viking alloc] initWithComponentDescription:description options:0 error:&error];
        if (!unit) {
            return fail(error.localizedDescription ?: @"could not create the audio unit");
        }
        if (unit.factoryPresets.count < 229) {
            return fail([NSString stringWithFormat:@"expected 229 factory presets, got %lu", (unsigned long)unit.factoryPresets.count]);
        }
        NSArray *first = unit.factoryPresets;
        NSArray *second = unit.factoryPresets;
        if (first != second) {
            return fail(@"factoryPresets was not cached");
        }

        AUParameter *cutoff = [unit.parameterTree parameterWithAddress:0];
        for (AUParameter *param in unit.parameterTree.allParameters) {
            if ([param.identifier isEqualToString:@"cutoff"]) {
                cutoff = param;
                break;
            }
        }
        cutoff.value = 800.0f;

        NSDictionary *saved = unit.fullStateForDocument;
        if (![saved[@"vk.parameters"] isKindOfClass:[NSDictionary class]]) {
            return fail(@"saved document state is missing the parameter snapshot");
        }

        AUv3Viking *restored = [[AUv3Viking alloc] initWithComponentDescription:description options:0 error:&error];
        restored.fullStateForDocument = saved;
        AUParameter *restoredCutoff = nil;
        for (AUParameter *param in restored.parameterTree.allParameters) {
            if ([param.identifier isEqualToString:@"cutoff"]) {
                restoredCutoff = param;
                break;
            }
        }
        if (fabsf(restoredCutoff.value - 800.0f) > 0.5f) {
            return fail([NSString stringWithFormat:@"restored cutoff was %f", restoredCutoff.value]);
        }

        // A 1.2.0 document has the parameter tree and no vk.parameters snapshot.
        NSMutableDictionary *legacy = [saved mutableCopy];
        [legacy removeObjectForKey:@"vk.parameters"];
        [legacy removeObjectForKey:@"vk.presetNumber"];
        [legacy removeObjectForKey:@"vk.version"];
        AUv3Viking *legacyUnit = [[AUv3Viking alloc] initWithComponentDescription:description options:0 error:&error];
        legacyUnit.fullState = legacy;
        AUParameter *legacyCutoff = nil;
        for (AUParameter *param in legacyUnit.parameterTree.allParameters) {
            if ([param.identifier isEqualToString:@"cutoff"]) {
                legacyCutoff = param;
                break;
            }
        }
        if (fabsf(legacyCutoff.value - 800.0f) > 0.5f) {
            return fail([NSString stringWithFormat:@"1.2.0 restore cutoff was %f", legacyCutoff.value]);
        }

        printf("state save/restore checks passed\n");
        return 0;
    }
}
