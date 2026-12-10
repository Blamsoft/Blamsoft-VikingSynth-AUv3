# iOS AUv3 DSP fork

`VikingFramework` still has its own engine: 8 voices, BLEP oscillators
inlined in `dsp.cpp`, and

```cpp
void process(TJBox_AudioSample **in_samples, TJBox_AudioSample **out_samples, int buf_size);
```

The shared VK-1 engine is `../dsp` (64-voice wavetable, desktop
`process(out, buf_size, total_frame_count)`). Do not retarget this iOS
project onto `VK1/dsp` without a dedicated, device-tested change — that
would change voice count and oscillator implementation.

The Mac AUv3 to keep is `Blamsoft/VK1AUv3`, which should compile `VK1/dsp`.
See `../dsp/MACOS_AUV3.md`.
