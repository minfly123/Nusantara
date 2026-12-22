# NUSANTARA 🇮🇩

**NUSANTARA** is an Android-first, third-person 3D open-world game project inspired by Indonesian cities and everyday street life.

## Development status

This repository starts with the first technical prototype. The initial milestone is a small, explorable Jakarta-inspired neighborhood with:
- Third-person player movement and camera
- Procedurally assembled streets and city blocks
- Mobile-friendly touch controls
- A foundation for pedestrians, traffic, vehicles, and detailed landmarks

The first prototype uses procedural placeholder geometry. Realistic art assets, detailed buildings, animation, audio, and expanded city areas will be added and tested in later milestones. A full Indonesia-sized open world is a long-term goal, not a feature of the first APK.

## Engine

- Godot 4.4.1
- GDScript
- Android export through GitHub Actions

## Build

Pushes to `main` and manual workflow dispatch trigger the Android build workflow. A successful workflow uploads a debug APK as a downloadable GitHub Actions artifact.

## Performance target

The project is being developed with mobile performance in mind. Visual quality and scene complexity will be increased gradually and profiled on real Android devices.

## Disclaimer

This is an independent game project. It is not affiliated with or endorsed by Rockstar Games or any other game publisher.
