#include "UnityCG.cginc"

float _GlowBoost;
float _DepthOffset;

struct appdata
{
    float4 vertex : POSITION;
    float4 color  : COLOR;
    UNITY_VERTEX_INPUT_INSTANCE_ID
};

struct v2f
{
    float4 pos   : SV_POSITION;
    fixed  alpha : TEXCOORD0;
    UNITY_VERTEX_OUTPUT_STEREO
};

v2f vert (appdata v)
{
    v2f o;
    UNITY_SETUP_INSTANCE_ID(v);
    UNITY_INITIALIZE_OUTPUT(v2f, o);
    UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
    o.pos   = UnityObjectToClipPos(v.vertex);
    o.pos.z += _DepthOffset;
    o.alpha = v.color.a;
    return o;
}

fixed4 frag (v2f i) : SV_Target
{
    // Write only alpha (glow), RGB is discarded by ColorMask.
    return fixed4(0, 0, 0, saturate(i.alpha * _GlowBoost));
}
