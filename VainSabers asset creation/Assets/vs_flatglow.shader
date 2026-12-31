Shader "Unlit/vs_flatglow"
{
    Properties
        {
            _ColorBoost ("RGB Multiplier", Range(0,4)) = 1
            _GlowBoost  ("Glow (Alpha) Multiplier", Range(0,4)) = 1
            _DepthOffset ("Depth Offset", Float) = 0
            _CustomColor ("Custom Color", Color) = (1,1,1,1)
        }
    
        SubShader
        {
            Tags { "Queue"="Transparent+180" "RenderType"="Transparent" "IgnoreProjector"="True" }
            LOD 100
            Cull Off
            ZWrite Off
            // ZTest defaults to LEqual; keep it unless you need different sorting behavior
    
            // -------- Pass 1: RGB only (flat color from vertex colors) --------
            // URP treats the first untagged pass as SRPDefaultUnlit.
            Pass
            {
                Name "RGB"
                // Standard premultiplied? No—this assumes non-premultiplied vertex colors.
                Blend SrcAlpha OneMinusSrcAlpha
                // Only write RGB channels; keep destination alpha untouched.
                ColorMask RGB
    
                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #include "UnityCG.cginc"
    
                float _ColorBoost;
                float _DepthOffset;
                float4 _CustomColor;
                float _CustomBlend;
    
                struct appdata
                {
                    float4 vertex : POSITION;
                    float4 color  : COLOR;
                    UNITY_VERTEX_INPUT_INSTANCE_ID
                };
    
                struct v2f
                {
                    float4 pos   : SV_POSITION;
                    fixed4 color : COLOR0;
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
                    o.color = v.color;
                    return o;
                }

                fixed4 frag (v2f i) : SV_Target
                {
                    // Gradient base color from vertex, then custom blend in shader
                    float3 baseRgb = i.color.rgb;
                    float3 blended = lerp(baseRgb, _CustomColor.rgb, saturate(_CustomBlend));
                    return fixed4(saturate(blended * _ColorBoost), i.color.a);
                }
                ENDCG
            }
    
            // -------- Pass 2: Alpha only (glow mask from vertex alpha) --------
            Pass
            {
                Name "URPGlow"
                Tags { "LightMode" = "UniversalForward" }
                Blend One OneMinusSrcAlpha
                ColorMask A
                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #include "TipGlow.cginc"
                ENDCG
            }

            // The built-in pipeline skips Universal passes. Reuse their programs here.
            Pass
            {
                Name "ALPHA"
                Tags { "LightMode" = "Always" }
                Blend One OneMinusSrcAlpha
                ColorMask A
                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #include "TipGlow.cginc"
                ENDCG
            }
        }
    
        FallBack Off
}
