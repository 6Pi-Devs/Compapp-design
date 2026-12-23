import 'package:compapp_design/src/tokens/app_spring.dart';
import 'package:compapp_design/src/tokens/reduced_motion.dart';
import 'package:flutter/animation.dart';

/// The motion spec of Glasshouse: springs for anything a finger moves, short
/// eases for colour and opacity, slow loops for ambient life.
///
/// Every token has its reduced equivalent (`<name>Reduced`, or
/// [AppSpring.reduced]), so a component never invents one.
abstract final class AppMotion {
  /// The fade most tokens become when the system asks to reduce motion.
  static const Duration reducedFade = Duration(milliseconds: 150);

  /// Presence switch: the light pool fades in.
  static const Duration presence = Duration(milliseconds: 600);
  static const Curve presenceCurve = Curves.easeOut;
  static const ReducedMotion presenceReduced = ReducedMotion.fade(reducedFade);

  /// Presence switch: your orb scales into your room.
  static const Duration presenceOrb = Duration(milliseconds: 500);
  static const Curve presenceOrbCurve = Curves.easeOut;
  static const ReducedMotion presenceOrbReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// Period of the repeating "in use" breathing animation.
  static const Duration inUse = Duration(milliseconds: 4000);
  static const Curve inUseCurve = Curves.easeInOut;
  static const ReducedMotion inUseReduced = ReducedMotion.none;

  /// Period of one turn of a loading spinner.
  static const Duration spin = Duration(milliseconds: 1000);
  static const Curve spinCurve = Curves.linear;
  static const ReducedMotion spinReduced = ReducedMotion.none;

  /// Enter and exit of a snackbar.
  static const Duration snackbar = Duration(milliseconds: 200);
  static const Curve snackbarCurve = Curves.easeOut;
  static const ReducedMotion snackbarReduced = ReducedMotion.none;

  /// Tab change: the old content fades out, then the new one fades in.
  /// Reduced, the old content goes at once and the new one fades in over
  /// [reducedFade], while the pill jumps ([glideSpring]).
  static const Duration navContentOut = Duration(milliseconds: 90);
  static const Curve navContentOutCurve = Curves.decelerate;
  static const ReducedMotion navContentOutReduced = ReducedMotion.none;
  static const Duration navContentIn = Duration(milliseconds: 210);
  static const Curve navContentInCurve = Curves.decelerate;
  static const ReducedMotion navContentInReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// A list changes: a new row fades and grows in, a removed one fades and
  /// shrinks out, the others move to their place. Reduced, rows only fade.
  static const Duration rowChange = Duration(milliseconds: 220);
  static const Curve rowChangeCurve = Curves.easeOut;
  static const ReducedMotion rowChangeReduced = ReducedMotion.fade(reducedFade);

  /// One content replaces another: the old one fades out while the new one
  /// fades in.
  static const Duration contentSwap = Duration(milliseconds: 200);
  static const Curve contentSwapCurve = Curves.easeOut;
  static const ReducedMotion contentSwapReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// A block appears inside a page or leaves it: it fades and its height opens
  /// or closes. Reduced, it only fades.
  static const Duration reveal = Duration(milliseconds: 200);
  static const Curve revealCurve = Curves.easeOut;
  static const ReducedMotion revealReduced = ReducedMotion.fade(reducedFade);

  /// Select a room: the floor outline fades in.
  static const Duration roomOutline = Duration(milliseconds: 250);
  static const Curve roomOutlineCurve = Curves.ease;
  static const ReducedMotion roomOutlineReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// Start an item: the liquid rises from empty to its level. Reduced, the
  /// level is set at once.
  static const Duration liquidRise = Duration(milliseconds: 700);
  static const Curve liquidRiseCurve = Curves.easeOutCubic;
  static const ReducedMotion liquidRiseReduced = ReducedMotion.none;

  /// One loop of the idle wave on a liquid, between [liquidWave] and
  /// [liquidWaveMax] so two liquids do not move in step. Reduced, the surface
  /// is flat.
  static const Duration liquidWave = Duration(milliseconds: 6000);
  static const Duration liquidWaveMax = Duration(milliseconds: 7000);
  static const Curve liquidWaveCurve = Curves.linear;
  static const ReducedMotion liquidWaveReduced = ReducedMotion.none;

  /// Finish an item: the liquid drains.
  static const Duration liquidDrain = Duration(milliseconds: 500);
  static const Curve liquidDrainCurve = Curves.easeInCubic;
  static const ReducedMotion liquidDrainReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// Finish an item: the tile cools from iris to clay.
  static const Duration liquidCool = Duration(milliseconds: 300);
  static const Curve liquidCoolCurve = Curves.ease;
  static const ReducedMotion liquidCoolReduced = ReducedMotion.fade(
    reducedFade,
  );

  /// An overdue item wiggles by [wiggleAngle] degrees, once every
  /// [wiggleEvery], and stops after [wiggleTimes]. Reduced, it does not
  /// wiggle: the ember colour and the text stay.
  static const Duration wiggle = Duration(milliseconds: 600);
  static const Curve wiggleCurve = Curves.easeInOut;
  static const ReducedMotion wiggleReduced = ReducedMotion.none;
  static const Duration wiggleEvery = Duration(milliseconds: 6000);
  static const int wiggleTimes = 3;
  static const double wiggleAngle = 2.5;

  /// Log a task: the bubble swells, pops and fades.
  static const Duration bubblePop = Duration(milliseconds: 420);
  static const Curve bubblePopCurve = Cubic(0.3, 0, 0.8, 0.15);
  static const ReducedMotion bubblePopReduced = ReducedMotion.fade(reducedFade);

  /// Idle life: orbs float by [floatDistance], one loop between [float] and
  /// [floatMax].
  static const Duration float = Duration(milliseconds: 4000);
  static const Duration floatMax = Duration(milliseconds: 5000);
  static const Curve floatCurve = Curves.easeInOut;
  static const ReducedMotion floatReduced = ReducedMotion.none;
  static const double floatDistance = 3;

  /// Idle life: the Air mesh drifts, one loop between [airDrift] and
  /// [airDriftMax]. Its time advances at most once per [airDriftFrame]
  /// (about 15 fps).
  static const Duration airDrift = Duration(milliseconds: 16000);
  static const Duration airDriftMax = Duration(milliseconds: 24000);
  static const Duration airDriftFrame = Duration(milliseconds: 66);
  static const Curve airDriftCurve = Curves.easeInOut;
  static const ReducedMotion airDriftReduced = ReducedMotion.none;

  /// Idle life: the sheen sweeps the code card once in the first
  /// [sheenSweep] of each loop, eased by [sheenCurve], then rests off the
  /// card until the loop ends.
  static const Duration sheen = Duration(milliseconds: 5000);
  static const Curve sheenCurve = Curves.easeInOut;
  static const ReducedMotion sheenReduced = ReducedMotion.none;
  static const double sheenSweep = 0.55;

  /// Loading: the dashes of the house outline march. Reduced, the outline is
  /// static.
  static const Duration loadingDash = Duration(milliseconds: 1200);
  static const Curve loadingDashCurve = Curves.linear;
  static const ReducedMotion loadingDashReduced = ReducedMotion.none;

  /// Loading: the scan band sweeps one way per loop, alternating.
  static const Duration loadingScan = Duration(milliseconds: 2400);
  static const Curve loadingScanCurve = Curves.easeInOut;
  static const ReducedMotion loadingScanReduced = ReducedMotion.none;

  /// Loading: the skeleton shimmer sweeps. Reduced, skeletons stay at a fixed
  /// opacity.
  static const Duration shimmer = Duration(milliseconds: 1600);
  static const Curve shimmerCurve = Curves.linear;
  static const ReducedMotion shimmerReduced = ReducedMotion.none;

  /// A pressed control scales to [pressScale] and springs back. Reduced, its
  /// opacity dips to [pressReducedOpacity] for 100 ms.
  static final AppSpring pressSpring = AppSpring(
    stiffness: 380,
    dampingRatio: 0.6,
    reduced: const ReducedMotion.fade(Duration(milliseconds: 100)),
  );
  static const double pressScale = 0.94;
  static const double pressReducedOpacity = 0.7;

  /// Something pops in from [popFromScale], such as the callout of a selected
  /// room. Reduced, it fades in without a scale.
  static final AppSpring popSpring = AppSpring(
    stiffness: 380,
    dampingRatio: 0.6,
    reduced: const ReducedMotion.fade(reducedFade),
  );
  static const double popFromScale = 0.86;

  /// Something settles in place as it appears, such as the "Free" chip of a
  /// finished item.
  static final AppSpring appearSpring = AppSpring(
    stiffness: 380,
    dampingRatio: 0.7,
    reduced: const ReducedMotion.fade(reducedFade),
  );

  /// A selection indicator glides to its new place, such as the nav pill.
  /// Reduced, it jumps.
  static final AppSpring glideSpring = AppSpring(
    stiffness: 380,
    dampingRatio: 0.8,
    reduced: ReducedMotion.none,
  );

  /// A thumb slides between two states with a small overshoot.
  static final AppSpring toggleSpring = AppSpring(
    stiffness: 300,
    dampingRatio: 0.7,
    reduced: const ReducedMotion.fade(reducedFade),
  );

  /// The others re-pack after one leaves. Reduced, they jump.
  static final AppSpring reflowSpring = AppSpring(
    stiffness: 200,
    dampingRatio: 0.8,
    reduced: ReducedMotion.none,
  );

  /// Durations by JSON name, compared against the JSON by the parity test.
  static const Map<String, Duration> values = {
    'presence': presence,
    'presence-orb': presenceOrb,
    'in-use': inUse,
    'spin': spin,
    'snackbar': snackbar,
    'nav-content-out': navContentOut,
    'nav-content-in': navContentIn,
    'row-change': rowChange,
    'content-swap': contentSwap,
    'reveal': reveal,
    'room-outline': roomOutline,
    'liquid-rise': liquidRise,
    'liquid-wave': liquidWave,
    'liquid-drain': liquidDrain,
    'liquid-cool': liquidCool,
    'wiggle': wiggle,
    'bubble-pop': bubblePop,
    'float': float,
    'air-drift': airDrift,
    'sheen': sheen,
    'loading-dash': loadingDash,
    'loading-scan': loadingScan,
    'shimmer': shimmer,
  };

  /// Curves by JSON name, compared against the JSON by the parity test.
  static const Map<String, Curve> curves = {
    'presence': presenceCurve,
    'presence-orb': presenceOrbCurve,
    'in-use': inUseCurve,
    'spin': spinCurve,
    'snackbar': snackbarCurve,
    'nav-content-out': navContentOutCurve,
    'nav-content-in': navContentInCurve,
    'row-change': rowChangeCurve,
    'content-swap': contentSwapCurve,
    'reveal': revealCurve,
    'room-outline': roomOutlineCurve,
    'liquid-rise': liquidRiseCurve,
    'liquid-wave': liquidWaveCurve,
    'liquid-drain': liquidDrainCurve,
    'liquid-cool': liquidCoolCurve,
    'wiggle': wiggleCurve,
    'bubble-pop': bubblePopCurve,
    'float': floatCurve,
    'air-drift': airDriftCurve,
    'sheen': sheenCurve,
    'loading-dash': loadingDashCurve,
    'loading-scan': loadingScanCurve,
    'shimmer': shimmerCurve,
  };

  /// Reduced equivalents of the durations by JSON name, compared against the
  /// JSON by the parity test.
  static const Map<String, ReducedMotion> reduced = {
    'presence': presenceReduced,
    'presence-orb': presenceOrbReduced,
    'in-use': inUseReduced,
    'spin': spinReduced,
    'snackbar': snackbarReduced,
    'nav-content-out': navContentOutReduced,
    'nav-content-in': navContentInReduced,
    'row-change': rowChangeReduced,
    'content-swap': contentSwapReduced,
    'reveal': revealReduced,
    'room-outline': roomOutlineReduced,
    'liquid-rise': liquidRiseReduced,
    'liquid-wave': liquidWaveReduced,
    'liquid-drain': liquidDrainReduced,
    'liquid-cool': liquidCoolReduced,
    'wiggle': wiggleReduced,
    'bubble-pop': bubblePopReduced,
    'float': floatReduced,
    'air-drift': airDriftReduced,
    'sheen': sheenReduced,
    'loading-dash': loadingDashReduced,
    'loading-scan': loadingScanReduced,
    'shimmer': shimmerReduced,
  };

  /// Springs by JSON name, compared against the JSON by the parity test.
  static final Map<String, AppSpring> springs = {
    'press': pressSpring,
    'pop': popSpring,
    'appear': appearSpring,
    'glide': glideSpring,
    'toggle': toggleSpring,
    'reflow': reflowSpring,
  };
}
