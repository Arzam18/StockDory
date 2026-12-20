# StockDory Android ARM64 port — adapted to the new source

## Source baseline

This overlay targets the newer StockDory source archive supplied by the user.
It preserves the new version (`0.6`, codename `Orca`), its current engine files,
and its embedded `Parhelion-95f6ed4ee3.nnue` network.

The old Android fork is used only as a reference for Android-specific build and
MantaRay integration changes. Its older chess-engine source, Eclipse network,
and retired engine changes are not copied.

## Android build targets

- ABI: `arm64-v8a`
- Android API: 24
- NDK: r27c (`27.2.12479018`)
- C++ standard: C++23
- C++ runtime: static (`c++_static`)
- Baseline: `-march=armv8-a`, MantaRay NEON
- Optional optimized build: `-march=armv8.2-a+dotprod`, MantaRay NEON_DOTPROD

The DotProd binary is separate because it requires ARMv8.2-A FEAT_DOTPROD.
Use the baseline NEON artifact on devices without DotProd support.

## MantaRay integration

The new source and old Android fork both pin MantaRay commit
`7d240a33868e751f4d97619d6903c1c0e8bdbad6`. The adapted `FetchDependencies.cmake`
patches the current `Lowering::Target` and `Backend::ISAOf` API. It does not
replace MantaRay with the old fork's retired API.

The Android patch:
- adds an exact unsigned-byte × signed-byte DotProd implementation;
- applies signed-centering correction before returning the vector result;
- selects NEON_DOTPROD only when the compiler defines `__ARM_FEATURE_DOTPROD`;
- keeps baseline ARM64 on MantaRay NEON;
- applies narrowly-scoped Android Clang compatibility fixes in the pinned
  MantaRay source and fails if expected anchors change.

## Engine source adaptations

Only two engine headers receive Android-specific changes:
- `Common.h`: 64-byte fallback for `DestructiveAlignment` on Android libc++;
- `Evaluation.h`: compile-time assertions that the new Parhelion network build
  selected the intended MantaRay ARM backend.

The new source's `Parhelion` network and model are retained. The older Android
fork's Eclipse model and search/evaluation changes are not transplanted.

## Build verification

The workflow builds and uploads two independent engine artifacts:
1. baseline ARM64 NEON (Android API 24);
2. ARM64 NEON + DotProd (Android API 24).

It checks the AArch64 ELF header, Android `linker64`, absence of
`libc++_shared.so`, backend selection, and emitted SIMD instructions.

## Validation limitations

The workflow is the authoritative full-build check. A successful CMake
configuration or standalone SIMD probe does not prove the complete engine
translation unit compiles, that the embedded network loads on-device, or that
the binary runs correctly in Chess For All. Those still require successful
GitHub Actions results and a device UCI test.
