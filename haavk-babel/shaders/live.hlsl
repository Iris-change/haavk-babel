// ============================================================================
// Kiseki Terminal — HAAVK // BABEL Living Obsidian Prism Shader (WinTerm)
//
// Silky 22s cyber-cyan/magenta refraction drift + Tower of Babel 3D tilted
// HUD orbital ring, conduits, beacons, red Luna Detection Arrow meteor streak,
// and #2BE4FF cursor-only optical halo (0 text ghosting).
// Applied solely to the wallpaper layer (t1) before Source-Over text (t0).
//
// Constraints enforced by `kiseki theme validate`:
//   * every smoothstep(a, b, x) has a < b (no reversed edges)
//   * loop bounds are compile-time constants
//   * texture samples stay within the per-profile budget
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

// Bottom-right "cover" fit, matching tokens.json#atmosphere.wallpaper.
float2 kiseki_cover_uv(float2 uv, float2 screenSize, float2 imgSize) {
    float screenAspect = screenSize.x / max(screenSize.y, 1.0);
    float imgAspect = imgSize.x / max(imgSize.y, 1.0);
    float2 outUV = uv;
    if (screenAspect > imgAspect) {
        float visH = imgAspect / screenAspect;
        outUV.y = (1.0 - visH) + uv.y * visH;
    } else {
        float visW = screenAspect / imgAspect;
        outUV.x = (1.0 - visW) + uv.x * visW;
    }
    return saturate(outUV);
}

// Detect ONLY the solid #2BE4FF cursor block (never match normal glyphs).
float kiseki_cursor_signal(float4 s) {
    return smoothstep(0.88, 0.98, s.b)
        * smoothstep(0.80, 0.92, s.g)
        * (1.0 - smoothstep(0.22, 0.32, s.r))
        * smoothstep(0.85, 0.99, s.a);
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
    float4 term = shaderTexture.Sample(samplerState, tex);

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 res = max(Resolution, float2(1.0, 1.0));
    float2 imgUV = kiseki_cover_uv(tex, res, float2(max(imgW, 1.0), max(imgH, 1.0)));

    float narrow = kiseki_narrow_factor(res);
    float scaleVal = max(Scale, 1.0);
    float aspect = res.x / res.y;
    float artZone = smoothstep(0.52, 0.68, tex.x) * narrow;

    float3 wall = imageTexture.Sample(samplerState, imgUV).rgb;
    float3 detail = max(wall - KISEKI_BASE_BG, float3(0.0, 0.0, 0.0));
    float detailLuma = saturate(max(detail.r, max(detail.g, detail.b)) * 3.8);

    float3 animBg = lerp(KISEKI_BASE_BG, wall, KISEKI_BG_OPACITY);

    // --- 1. Tower of Babel 3D tilted graduated HUD orbital ring -------------
    float2 focusPos = float2(0.785 * aspect, 0.44);
    float2 p = float2(tex.x * aspect, tex.y) - focusPos;
    // -14 deg tilt
    float2 rot1 = float2(p.x * 0.9703 + p.y * 0.2419, -p.x * 0.2419 + p.y * 0.9703);
    float2 e1 = float2(rot1.x / 0.23, rot1.y / 0.055);
    float rDist1 = abs(length(e1) - 1.0);
    float ang1 = atan2(e1.y, e1.x);
    float ticks1 = 0.28 + 0.72 * smoothstep(0.20, 0.55, abs(sin(ang1 * 18.0)));
    float sectorGap1 = 0.22 + 0.78 * smoothstep(0.06, 0.16, abs(sin(ang1 * 2.0)));
    float ringCore1 = exp(-rDist1 * 26.0) * ticks1 * sectorGap1;
    float ringHalo1 = exp(-rDist1 * 5.0) * sectorGap1;
    float frontCue1 = lerp(0.32, 1.0, smoothstep(-0.015, 0.020, rot1.y));

    // Tower spire tip aviation beacons (HLSL tex.y: 0=top -> 1=bottom)
    float3 beaconCol = float3(KISEKI_PARAM_BEACON_R, KISEKI_PARAM_BEACON_G, KISEKI_PARAM_BEACON_B);
    float dSpireA = length(float2(tex.x * aspect, tex.y) - float2(0.756 * aspect, 0.135));
    float dSpireB = length(float2(tex.x * aspect, tex.y) - float2(0.798 * aspect, 0.175));
    float tipCoreA = exp(-dSpireA * 220.0);
    float tipHaloA = exp(-dSpireA * 38.0);
    float tipCoreB = exp(-dSpireB * 220.0);
    float tipHaloB = exp(-dSpireB * 38.0);

#if KISEKI_QUALITY_LEVEL == 1
    animBg += (KISEKI_ACCENT_PRIMARY * ringCore1 * 0.15 + KISEKI_ACCENT_PRIMARY * ringHalo1 * 0.05)
        * frontCue1 * artZone;
    animBg += (beaconCol * (tipCoreA * 0.30 + tipHaloA * 0.08)
        + KISEKI_ACCENT_PRIMARY * (tipCoreB * 0.26 + tipHaloB * 0.07)) * artZone;
#endif

    // --- 2. 22s drift, Babel orbital comet-arc & breath (balanced+) ---------
#if KISEKI_QUALITY_LEVEL >= 2
    float phase = Time * (6.2831853 / KISEKI_PARAM_DRIFT_PERIOD_SEC);
    float ribbon = 0.5 + 0.5 * sin(tex.x * 3.8 + tex.y * 2.6 + 0.55 * sin(tex.y * 4.2 + phase * 0.5) - phase);
    ribbon = pow(ribbon, 2.2);
    float3 driftTint = lerp(KISEKI_ACCENT_PRIMARY, KISEKI_ACCENT_SECONDARY, ribbon * 0.42);
    animBg += driftTint * detailLuma * ribbon * 0.05 * KISEKI_BG_OPACITY;
    animBg += driftTint * ribbon * 0.006;

    float breath = 0.5 + 0.5 * sin(Time * (6.2831853 / KISEKI_PARAM_TOWER_BREATH_SEC));
    float towerMask = smoothstep(0.14, 0.52, detailLuma) * smoothstep(0.58, 0.68, tex.x) * narrow;
    float spireCore = smoothstep(0.28, 0.68, detailLuma)
        * smoothstep(0.66, 0.74, tex.x) * (1.0 - smoothstep(0.84, 0.94, tex.x)) * narrow;
    animBg += lerp(KISEKI_ACCENT_PRIMARY, KISEKI_ACCENT_SECONDARY, breath * 0.35) * towerMask * (0.05 * breath);

    // Ascending energy conduits flowing upward along the Tower of Babel body (HLSL tex.y: 0=top, 1=bottom)
    float flowY = 1.18 - frac(Time / KISEKI_PARAM_FLOW_PERIOD_SEC) * 1.36;
    float below1 = tex.y - flowY;
    float flowCore1 = exp(-abs(below1) * 24.0);
    float flowTail1 = (1.0 - smoothstep(0.0, 0.24, below1)) * step(0.0, below1) * 0.55;
    float wave1 = flowCore1 * 0.95 + flowTail1 * 0.55;

    float flowY2 = 1.18 - frac(Time / (KISEKI_PARAM_FLOW_PERIOD_SEC * 1.58) + 0.5) * 1.36;
    float below2 = tex.y - flowY2;
    float wave2 = exp(-abs(below2) * 18.0) * 0.65
        + (1.0 - smoothstep(0.0, 0.20, below2)) * step(0.0, below2) * 0.28;

    animBg += (KISEKI_ACCENT_PRIMARY * wave1 * 0.26 + KISEKI_ACCENT_SECONDARY * wave2 * 0.15) * towerMask;
    animBg += KISEKI_ACCENT_PRIMARY * (wave1 * 0.22 + wave2 * 0.12) * spireCore;

    float bAng = Time * (6.2831853 / KISEKI_PARAM_BEACON_PERIOD_SEC);
    float bPulseA = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(bAng), 2.0);
    float bPulseB = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(bAng + 2.2), 2.0);
    animBg += (beaconCol * (tipCoreA * 0.42 + tipHaloA * 0.11) * bPulseA
        + KISEKI_ACCENT_PRIMARY * (tipCoreB * 0.36 + tipHaloB * 0.09) * bPulseB) * artZone;

    float ringPhase = Time * (6.2831853 / KISEKI_PARAM_RING_PERIOD_SEC);
    float comet1 = pow(0.5 + 0.5 * cos(ang1 - ringPhase), 5.0);
    float comet2 = pow(0.5 + 0.5 * cos(ang1 - ringPhase + 3.1415926), 14.0);
    float ringEnergy1 = 0.24 + 0.95 * comet1 + 0.35 * comet2;
    animBg += (KISEKI_ACCENT_PRIMARY * ringCore1 * 0.17 * ringEnergy1
        + KISEKI_ACCENT_PRIMARY * ringHalo1 * 0.055 * ringEnergy1
        + KISEKI_ACCENT_SECONDARY * ringCore1 * comet2 * 0.24)
        * frontCue1 * artZone;

    // --- 2b. Luna Detection Arrow streaking across upper sky (refined meteor) ---
    float3 arrowCol = float3(KISEKI_PARAM_ARROW_R, KISEKI_PARAM_ARROW_G, KISEKI_PARAM_ARROW_B);
    float3 arrowHot = lerp(arrowCol, float3(1.0, 0.86, 0.78), 0.75);
    float skyY = tex.y;
    float aCycle = frac(Time / KISEKI_PARAM_ARROW_PERIOD_SEC);
    float uFlight = saturate(aCycle / 0.172);
    float headX = 0.08 + uFlight * 0.96;
    float headY = 0.088 + 0.42 * (headX - 0.56) * (headX - 0.56);
    float arcY = 0.088 + 0.42 * (tex.x - 0.56) * (tex.x - 0.56);
    float dY = skyY - arcY;
    float aSlope = 0.84 * (tex.x - 0.56) / max(aspect, 0.5);
    float dPerp = abs(dY) / sqrt(1.0 + aSlope * aSlope);

    float2 aDir = normalize(float2(aspect, 0.84 * (headX - 0.56)));
    float2 aNrm = float2(-aDir.y, aDir.x);
    float2 qArrow = float2((tex.x - headX) * aspect, skyY - headY);
    float along = dot(qArrow, aDir);
    float across = abs(dot(qArrow, aNrm));
    float flightVis = smoothstep(0.0, 0.018, aCycle) * (1.0 - smoothstep(0.150, 0.180, aCycle));
    float arrowDist = length(qArrow);
    float arrowTip = exp(-arrowDist * 210.0) * flightVis;
    float arrowHalo = exp(-arrowDist * 30.0) * flightVis;
    float inShaft = step(-0.048, along) * step(along, 0.003);
    float shaftFade = 1.0 - saturate(-along / 0.048) * 0.65;
    float arrowShaft = exp(-across * 520.0) * shaftFade * inShaft * flightVis;
    float arrowFins = exp(-abs(across - max(-along, 0.0) * 0.36) * 440.0)
        * step(-0.018, along) * step(along, 0.0) * flightVis;

    float tVisit = ((tex.x - 0.08) / 0.96) * 0.172;
    float age = aCycle - tVisit;
    float arcBounds = smoothstep(0.06, 0.10, tex.x) * (1.0 - smoothstep(0.96, 1.02, tex.x));
    float passed = step(0.0, age) * arcBounds;
    float agePos = max(age, 0.0);
    float trailCore = exp(-dPerp * 390.0) * exp(-agePos * 11.5) * passed;
    float trailRibbon = exp(-dPerp * 72.0) * exp(-agePos * 4.2) * passed;

    float belowArc = step(0.0, dY);
    float dYPos = max(dY, 0.0);
    float waveY1 = agePos * 2.45;
    float scanLine1 = exp(-abs(dY - waveY1) * 64.0) * belowArc * exp(-dYPos * 2.5) * exp(-agePos * 3.8) * passed;
    float scanVeil1 = (1.0 - smoothstep(0.0, 0.10, waveY1 - dY)) * step(0.0, waveY1 - dY)
        * belowArc * exp(-dYPos * 3.4) * exp(-agePos * 4.2) * passed;

    float ringAge = aCycle - 0.108;
    float ringAgePos = max(ringAge, 0.0);
    float rApex = length(float2((tex.x - 0.68) * aspect, skyY - 0.094));
    float apexPing = exp(-abs(rApex - ringAgePos * 1.35) * 100.0) * exp(-ringAgePos * 5.2) * step(0.0, ringAge);

    float skyZone = lerp(0.40, 1.0, smoothstep(0.42, 0.68, tex.x)) * narrow;
    animBg += (arrowHot * (arrowTip * 0.48 + arrowShaft * 0.32 + trailCore * 0.18)
        + arrowCol * (arrowFins * 0.34 + arrowHalo * 0.11 + trailCore * 0.20 + trailRibbon * 0.085
            + scanLine1 * 0.12 + scanVeil1 * 0.032 + apexPing * 0.12))
        * skyZone;
    animBg += arrowCol * (scanLine1 * 0.12 + apexPing * 0.10) * detailLuma * artZone;

    // --- 3. Enhanced cursor optical halo (strictly #38B6FF cursor only) ----
    float2 r = (KISEKI_PARAM_CURSOR_RADIUS_PX * scaleVal) / res;
    float s0 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2(-r.x, -r.y))));
    float s1 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2( r.x, -r.y))));
    float s2 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2(-r.x,  r.y))));
    float s3 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2( r.x,  r.y))));
    float innerFocus = saturate((s0 + s1 + s2 + s3) * 0.45);
#else
    float innerFocus = 0.0;
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // Ultra: counter-orbiting outer telemetry ring (+10 deg) with amber node glint
    float2 rot2 = float2(p.x * 0.9848 - p.y * 0.1736, p.x * 0.1736 + p.y * 0.9848);
    float2 e2 = float2(rot2.x / 0.29, rot2.y / 0.072);
    float rDist2 = abs(length(e2) - 1.0);
    float ringCore2 = exp(-rDist2 * 30.0);
    float ringHalo2 = exp(-rDist2 * 6.0);
    float frontCue2 = lerp(0.28, 1.0, smoothstep(-0.015, 0.020, rot2.y));
    float ang2 = atan2(e2.y, e2.x);
    float arcOuter = pow(0.5 + 0.5 * cos(ang2 + ringPhase * 0.68), 8.0);

    float flowY3 = 1.18 - frac(Time / (KISEKI_PARAM_FLOW_PERIOD_SEC * 1.50) + 0.25) * 1.36;
    float below3 = tex.y - flowY3;
    float amberConduit = exp(-abs(below3) * 28.0) * 0.70
        + (1.0 - smoothstep(0.0, 0.16, below3)) * step(0.0, below3) * 0.28;
    animBg += beaconCol * amberConduit * spireCore * 0.30;

    animBg += (KISEKI_ACCENT_PRIMARY * ringCore2 * (0.10 + 0.25 * arcOuter)
        + KISEKI_ACCENT_PRIMARY * ringHalo2 * 0.05
        + beaconCol * ringCore2 * arcOuter * 0.25)
        * frontCue2 * artZone;

    float icePhase = 0.5 + 0.5 * sin(tex.x * 2.9 - tex.y * 2.2 + phase * 0.7 + 1.8);
    float iceLobe = pow(icePhase, 2.6);
    animBg += KISEKI_ACCENT_SECONDARY * detailLuma * iceLobe * 0.04 * KISEKI_BG_OPACITY;
    animBg += KISEKI_ACCENT_SECONDARY * iceLobe * 0.008;

    float age2 = age - 0.085;
    float age2Pos = max(age2, 0.0);
    float waveY2 = age2Pos * 2.15;
    float scanLine2 = exp(-abs(dY - waveY2) * 76.0) * belowArc * exp(-dYPos * 2.6)
        * exp(-age2Pos * 4.4) * step(0.0, age2) * arcBounds;
    animBg += arrowCol * scanLine2 * 0.07 * skyZone;
    animBg += arrowCol * scanLine2 * 0.06 * detailLuma * artZone;

    float2 rOuter = r * 1.75;
    float o0 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2( rOuter.x, 0.0))));
    float o1 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2(-rOuter.x, 0.0))));
    float o2 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2(0.0,  rOuter.y))));
    float o3 = kiseki_cursor_signal(shaderTexture.Sample(samplerState, saturate(tex + float2(0.0, -rOuter.y))));
    float outerFocus = saturate((o0 + o1 + o2 + o3) * 0.35);
#else
    float outerFocus = 0.0;
#endif

#if KISEKI_QUALITY_LEVEL >= 2
    float focus = saturate(max(innerFocus, outerFocus * 0.72));
    float3 glowTint = lerp(KISEKI_ACCENT_SECONDARY, KISEKI_ACCENT_PRIMARY, 0.65 + 0.35 * innerFocus);
    animBg += glowTint * detailLuma * focus * KISEKI_PARAM_CURSOR_BOOST * KISEKI_BG_OPACITY;
    animBg += KISEKI_ACCENT_PRIMARY * focus * 0.045;
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    float coreSpot = smoothstep(0.40, 0.92, innerFocus);
    animBg += beaconCol * detailLuma * coreSpot * 0.28 * KISEKI_BG_OPACITY;
#endif

    // Exact Porter-Duff Source-Over (t0 premultiplied, empty = 0)
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}
