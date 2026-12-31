#include "UnityCG.cginc"
#include "BlurPart.cginc"
fixed4 frag (v2f i) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    SaberFragVariables vars = GetCommonSaberVars(i);
    fixed4 col;
    col.rgb = vars.color * max(0.0, vars.rimFactor);
    col.a = vars.alpha;
    return col;
}
