#include "UnityCG.cginc"
#include "BlurPart.cginc"

fixed4 frag(v2f i) : SV_Target
{
#if defined(_DISABLE_GLOW_PASS)
    discard;
    return fixed4(0.0, 0.0, 0.0, 0.0);
#else
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    SaberFragVariables vars = GetCommonSaberVars(i);
    float glow = vars.glowStrength * vars.alpha;
    return fixed4(0.0, 0.0, 0.0, glow);
#endif
}
